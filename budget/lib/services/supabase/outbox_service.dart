// The outbox (docs/supabase-design.md §8.3, §8.4): every offline-capable write
// goes to Drift and here first, then is pushed in order, one entry at a time.

import 'dart:convert';
import 'dart:math';

import 'package:budget/database/tables.dart';
import 'package:budget/services/supabase/group_cache.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Outbox operations and the RPC (or table write) each one becomes.
abstract final class OutboxOp {
  static const String saveExpense = 'save_expense';
  static const String deleteExpense = 'delete_expense';
  static const String restoreExpense = 'restore_expense';
  static const String revertExpense = 'revert_expense';
  static const String saveSettlement = 'save_settlement';
  static const String deleteSettlement = 'delete_settlement';
  static const String addPlaceholder = 'add_placeholder';
  static const String renameMember = 'rename_member';
}

enum FlushResult { done, offline, sessionExpired, busy }

class OutboxService {
  OutboxService(this.db, this.gateway,
      {DateTime Function()? clock, Random? random})
      : _clock = clock ?? DateTime.now,
        _random = random ?? Random();

  final FinanceDatabase db;
  final SupabaseGateway gateway;
  final DateTime Function() _clock;
  final Random _random;
  late final GroupCache _cache = GroupCache(db);
  bool _flushing = false;

  static const Uuid _uuid = Uuid();

  /// Queues a change. A pending (unsent) save of the same entity is replaced,
  /// keeping its base version; deleting something that was never sent just
  /// drops it.
  Future<void> enqueue({
    required String op,
    required String entityId,
    String? groupId,
    required Map<String, dynamic> payload,
    int? baseVersion,
  }) async {
    await db.transaction(() async {
      final List<OutboxEntry> pendingForEntity = await (db.select(db.syncOutbox)
            ..where(
                (t) => t.entityId.equals(entityId) & t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();
      int? base = baseVersion;
      final bool isSave =
          op == OutboxOp.saveExpense || op == OutboxOp.saveSettlement;
      final bool isDelete =
          op == OutboxOp.deleteExpense || op == OutboxOp.deleteSettlement;
      for (final OutboxEntry old in pendingForEntity) {
        final bool oldIsSave =
            old.op == OutboxOp.saveExpense || old.op == OutboxOp.saveSettlement;
        if (isSave && oldIsSave) {
          base = old.baseVersion; // null stays null: still a create
          await (db.delete(db.syncOutbox)..where((t) => t.id.equals(old.id)))
              .go();
        } else if (isDelete && oldIsSave && old.baseVersion == null) {
          // Created and deleted before it was ever sent: nothing to send.
          await (db.delete(db.syncOutbox)..where((t) => t.id.equals(old.id)))
              .go();
          return;
        }
      }
      await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
            id: _uuid.v4(),
            op: op,
            entityId: entityId,
            groupId: Value(groupId),
            payloadJson: jsonEncode(payload),
            baseVersion: Value(base),
            createdAt: _clock(),
          ));
    });
  }

  Future<int> pendingCount() async {
    final Expression<int> count = db.syncOutbox.id.count();
    final query = db.selectOnly(db.syncOutbox)
      ..addColumns([count])
      ..where(db.syncOutbox.status.isIn(['pending', 'inflight']));
    return await query.map((r) => r.read(count)!).getSingle();
  }

  Stream<List<OutboxEntry>> watchProblems() => (db.select(db.syncOutbox)
        ..where((t) => t.status.isIn(['failed', 'conflict']))
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
      .watch();

  /// Entries waiting out a backoff become due now (the user is here).
  Future<void> retryWaitingNow() => (db.update(db.syncOutbox)
        ..where(
            (t) => t.status.equals('pending') & t.nextAttemptAt.isNotNull()))
      .write(const SyncOutboxCompanion(nextAttemptAt: Value(null)));

  /// Sends every due entry in order. One entity's retry doesn't block others;
  /// a later entry for the same entity waits behind it.
  Future<FlushResult> flush() async {
    if (_flushing) return FlushResult.busy;
    _flushing = true;
    try {
      // An entry left in flight by a crash is sent again (mutation ids make
      // that safe).
      await (db.update(db.syncOutbox)
            ..where((t) => t.status.equals('inflight')))
          .write(const SyncOutboxCompanion(status: Value('pending')));
      final Set<String> blocked = {};
      bool offline = false;
      final List<OutboxEntry> entries = await (db.select(db.syncOutbox)
            ..where((t) => t.status.isIn(['pending', 'failed', 'conflict']))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();
      for (final OutboxEntry entry in entries) {
        if (entry.status != 'pending') {
          blocked.add(entry.entityId); // waits for the user to review it
          continue;
        }
        if (blocked.contains(entry.entityId)) continue;
        if (offline ||
            (entry.nextAttemptAt != null &&
                entry.nextAttemptAt!.isAfter(_clock()))) {
          blocked.add(entry.entityId);
          continue;
        }
        final _Outcome outcome = await _send(entry);
        switch (outcome) {
          case _Outcome.ok:
            break;
          case _Outcome.retry:
            blocked.add(entry.entityId);
          case _Outcome.offline:
            blocked.add(entry.entityId);
            offline = true;
          case _Outcome.sessionExpired:
            return FlushResult.sessionExpired;
          case _Outcome.stopped:
            blocked.add(entry.entityId);
        }
      }
      return offline ? FlushResult.offline : FlushResult.done;
    } finally {
      _flushing = false;
    }
  }

  Future<_Outcome> _send(OutboxEntry entry) async {
    await (db.update(db.syncOutbox)..where((t) => t.id.equals(entry.id)))
        .write(const SyncOutboxCompanion(status: Value('inflight')));
    final Map<String, dynamic> payload = jsonDecode(entry.payloadJson);
    try {
      final Map<String, dynamic> answer = await _call(entry, payload);
      final String status = answer['status'] as String? ?? 'ok';
      if (status == 'conflict') {
        await _onConflict(entry, answer['server']);
        return _Outcome.stopped;
      }
      await _onOk(entry, answer);
      return _Outcome.ok;
    } on GatewayException catch (e) {
      if (e.sessionExpired) {
        await _setStatus(entry, 'pending');
        return _Outcome.sessionExpired;
      }
      if (e.permanent) {
        debugPrint('[GawaSync] ${entry.op} refused: ${e.code}');
        await (db.update(db.syncOutbox)..where((t) => t.id.equals(entry.id)))
            .write(SyncOutboxCompanion(
          status: const Value('failed'),
          attempts: Value(entry.attempts + 1),
          lastError: Value(friendlyError(e)),
        ));
        return _Outcome.stopped;
      }
      final int attempts = entry.attempts + 1;
      await (db.update(db.syncOutbox)..where((t) => t.id.equals(entry.id)))
          .write(SyncOutboxCompanion(
        status: const Value('pending'),
        attempts: Value(attempts),
        nextAttemptAt: Value(_clock().add(backoff(attempts))),
        lastError: Value(e.network ? 'offline' : e.message),
      ));
      return e.network ? _Outcome.offline : _Outcome.retry;
    }
  }

  Future<Map<String, dynamic>> _call(
      OutboxEntry entry, Map<String, dynamic> payload) async {
    switch (entry.op) {
      case OutboxOp.saveExpense:
        return gateway.rpc('save_expense', {
          'p_expense': payload,
          'p_base_version': entry.baseVersion,
          'p_mutation_id': entry.id,
        });
      case OutboxOp.deleteExpense:
      case OutboxOp.restoreExpense:
        return gateway.rpc(entry.op, {
          'p_expense_id': entry.entityId,
          'p_base_version': entry.baseVersion,
          'p_mutation_id': entry.id,
        });
      case OutboxOp.revertExpense:
        return gateway.rpc('revert_expense', {
          'p_expense_id': entry.entityId,
          'p_revision_id': payload['revision_id'],
          'p_base_version': entry.baseVersion,
          'p_mutation_id': entry.id,
        });
      case OutboxOp.saveSettlement:
        return gateway.rpc('save_settlement', {
          'p_settlement': payload,
          'p_base_version': entry.baseVersion,
          'p_mutation_id': entry.id,
        });
      case OutboxOp.deleteSettlement:
        return gateway.rpc('delete_settlement', {
          'p_settlement_id': entry.entityId,
          'p_base_version': entry.baseVersion,
          'p_mutation_id': entry.id,
        });
      case OutboxOp.addPlaceholder:
        await gateway.insertPlaceholderMember(
          id: entry.entityId,
          groupId: payload['group_id'] as String,
          displayName: payload['display_name'] as String,
        );
        return const {'status': 'ok'};
      case OutboxOp.renameMember:
        await gateway.renameMember(
            id: entry.entityId, displayName: payload['display_name'] as String);
        return const {'status': 'ok'};
    }
    throw StateError('unknown outbox op ${entry.op}');
  }

  Future<void> _onOk(OutboxEntry entry, Map<String, dynamic> answer) async {
    final int? version = (answer['version'] as num?)?.toInt();
    await db.transaction(() async {
      await (db.delete(db.syncOutbox)..where((t) => t.id.equals(entry.id)))
          .go();
      if (version == null) return;
      if (entry.op == OutboxOp.saveSettlement ||
          entry.op == OutboxOp.deleteSettlement) {
        await (db.update(db.cloudSettlements)
              ..where((t) => t.id.equals(entry.entityId)))
            .write(CloudSettlementsCompanion(version: Value(version)));
      } else {
        await (db.update(db.cloudExpenses)
              ..where((t) => t.id.equals(entry.entityId)))
            .write(CloudExpensesCompanion(version: Value(version)));
      }
      // Later edits of the same entity were queued against the old version.
      await (db.update(db.syncOutbox)
            ..where((t) => t.entityId.equals(entry.entityId)))
          .write(SyncOutboxCompanion(baseVersion: Value(version)));
    });
  }

  Future<void> _onConflict(OutboxEntry entry, Object? server) async {
    // The server wins: the cache shows its copy; the user chooses "Re-apply
    // mine" or "Keep theirs" (§8.4).
    if (server is Map<String, dynamic>) {
      if (entry.op.contains('settlement')) {
        await _cache.upsertSettlement(server, force: true);
      } else {
        await _cache.upsertExpense(server, force: true);
      }
    }
    await _setStatus(entry, 'conflict');
  }

  Future<void> _setStatus(OutboxEntry entry, String status) =>
      (db.update(db.syncOutbox)..where((t) => t.id.equals(entry.id)))
          .write(SyncOutboxCompanion(status: Value(status)));

  /// "Re-apply mine": send my change again against the server's version.
  Future<void> reapply(String entryId) async {
    final OutboxEntry entry = await (db.select(db.syncOutbox)
          ..where((t) => t.id.equals(entryId)))
        .getSingle();
    int? base;
    if (entry.op.contains('settlement')) {
      base = (await (db.select(db.cloudSettlements)
                ..where((t) => t.id.equals(entry.entityId)))
              .getSingleOrNull())
          ?.version;
    } else {
      base = (await (db.select(db.cloudExpenses)
                ..where((t) => t.id.equals(entry.entityId)))
              .getSingleOrNull())
          ?.version;
    }
    await (db.update(db.syncOutbox)..where((t) => t.id.equals(entryId))).write(
        SyncOutboxCompanion(
            id: Value(_uuid.v4()),
            status: const Value('pending'),
            baseVersion: Value(base),
            attempts: const Value(0),
            nextAttemptAt: const Value(null),
            lastError: const Value(null)));
  }

  /// "Keep theirs" / dismiss a failed change: drop it. The next pull restores
  /// the server's copy in the cache.
  Future<void> discard(String entryId) =>
      (db.delete(db.syncOutbox)..where((t) => t.id.equals(entryId))).go();

  /// 2 s, 4 s, 8 s … capped at 15 min, with ±25% jitter.
  Duration backoff(int attempts) {
    final int base = min(2 * pow(2, attempts - 1).toInt(), 15 * 60);
    final double jitter = 0.75 + _random.nextDouble() * 0.5;
    return Duration(milliseconds: (base * 1000 * jitter).round());
  }
}

enum _Outcome { ok, retry, offline, sessionExpired, stopped }

/// A plain-words message for a refused change (shown as "Couldn't sync").
String friendlyError(GatewayException e) {
  final String message = e.message.toLowerCase();
  if (e.code == '54000') return 'Limit reached (${e.hint ?? 'too many'}).';
  if (e.code == '42501') {
    if (message.contains('archived') || message.contains('active member')) {
      return "You can't change this group any more.";
    }
    return "You're not allowed to do that.";
  }
  if (e.code == '23514') {
    if (message.contains('owes')) return 'That is more than is owed.';
    return "The amounts don't add up.";
  }
  if (e.code == '22023' || e.code == '23503') {
    return "The server couldn't accept this change: ${e.message}";
  }
  return e.message;
}
