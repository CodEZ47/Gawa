// Device sync (docs/supabase-design.md §8): push the outbox, pull in pages,
// Realtime as a ping only.

import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/supabase/group_cache.dart';
import 'package:budget/services/supabase/outbox_service.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

enum SyncStatus { idle, syncing, offline, sessionExpired, error }

class CloudSyncService {
  CloudSyncService(this.db, this.gateway, {this.pageSize = 200})
      : outbox = OutboxService(db, gateway);

  final FinanceDatabase db;
  final SupabaseGateway gateway;
  final OutboxService outbox;
  final int pageSize;
  late final GroupCache cache = GroupCache(db);

  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.idle);
  final ValueNotifier<DateTime?> lastSynced = ValueNotifier(null);

  /// Run after every successful pull or local save, e.g. the personal-ledger
  /// reconciliation (§9.3).
  final List<Future<void> Function()> afterSync = [];

  GatewaySubscription? _realtime;
  List<String> _realtimeGroups = const [];
  Timer? _pingDebounce;
  Timer? _retryTimer;
  Future<void>? _running;
  bool _again = false;
  bool _retryNow = false;

  /// Makes sure the cache belongs to the signed-in user: a different account
  /// wipes it (§8.6). Returns false when nobody is signed in.
  Future<bool> ensureOwner() async {
    final String? uid = gateway.currentUserId;
    if (uid == null) return false;
    final SyncStateRow state = await cache.syncState();
    if (state.ownerUserId != uid) {
      if (state.ownerUserId != null) {
        debugPrint('[GawaSync] different account: clearing the group cache');
      }
      await cache.wipe(newOwner: uid);
    }
    return true;
  }

  /// Push then pull. Concurrent calls are merged into one more round.
  ///
  /// [retryNow] (the default, for anything the user does: opening the app,
  /// signing in, a new change, "Try again") sends entries that are waiting
  /// out a network backoff straight away, so coming back online doesn't
  /// leave changes "Pending" for up to 15 minutes. The retry timer and the
  /// Realtime ping keep the backoff.
  Future<void> sync({bool retryNow = true}) {
    if (retryNow) _retryNow = true;
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _syncLoop().whenComplete(() => _running = null);
  }

  Future<void> _syncLoop() async {
    do {
      _again = false;
      await _syncOnce();
    } while (_again);
  }

  Future<void> _syncOnce() async {
    if (!await ensureOwner()) return;
    status.value = SyncStatus.syncing;
    try {
      if (_retryNow) {
        _retryNow = false;
        await outbox.retryWaitingNow();
      }
      final FlushResult pushed = await outbox.flush();
      if (pushed == FlushResult.sessionExpired) {
        status.value = SyncStatus.sessionExpired;
        return;
      }
      await pull();
      status.value =
          pushed == FlushResult.offline ? SyncStatus.offline : SyncStatus.idle;
      lastSynced.value = DateTime.now();
      _scheduleRetry();
    } on GatewayException catch (e) {
      status.value = e.sessionExpired
          ? SyncStatus.sessionExpired
          : e.network
              ? SyncStatus.offline
              : SyncStatus.error;
      debugPrint(
          '[GawaSync] sync failed: ${e.code ?? ''} ${e.network ? 'offline' : ''}');
    }
    for (final Future<void> Function() hook in afterSync) {
      try {
        await hook();
      } catch (e, st) {
        debugPrint('[GawaSync] after-sync hook failed: $e\n$st');
      }
    }
    await _refreshRealtime();
  }

  /// §8.2 pull: pages until has_more is false; the first page's server_time
  /// becomes the next cursor. Newly visible groups are then fetched whole.
  Future<void> pull() async {
    final SyncStateRow state = await cache.syncState();
    final Set<String> cachedGroups = {
      for (final g in await db.select(db.cloudGroups).get()) g.id
    };
    DateTime? serverTime;
    Map<String, dynamic>? after;
    Set<String> memberships = {};
    int lastActivity = state.lastActivityId;
    for (int pageNo = 0; pageNo < 10000; pageNo++) {
      final Map<String, dynamic> page = await gateway.rpc('sync_pull', {
        'p_since': state.pullCursor?.toUtc().toIso8601String(),
        'p_last_activity_id': lastActivity,
        'p_group_id': null,
        'p_after': after,
        'p_limit': pageSize,
      });
      serverTime ??= DateTime.parse(page['server_time'] as String);
      memberships = await cache.applyPage(page);
      lastActivity = (await cache.syncState()).lastActivityId;
      if (page['has_more'] != true) break;
      after = Map<String, dynamic>.from(page['next'] as Map);
    }

    // Groups that became visible (joined, or the first pull after this
    // device's cursor was set): their older rows are older than the cursor.
    if (state.pullCursor != null) {
      for (final String groupId in memberships.difference(cachedGroups)) {
        await pullGroup(groupId);
      }
    }
    if (serverTime != null) {
      await (db.update(db.syncState)..where((t) => t.id.equals(1)))
          .write(SyncStateCompanion(pullCursor: Value(serverTime)));
    }
  }

  /// The whole of one group, paged the same way.
  Future<void> pullGroup(String groupId) async {
    Map<String, dynamic>? after;
    for (int pageNo = 0; pageNo < 10000; pageNo++) {
      final Map<String, dynamic> page = await gateway.rpc('sync_pull_group', {
        'p_group_id': groupId,
        'p_after': after,
        'p_limit': pageSize,
      });
      await cache.applyPage(page);
      if (page['has_more'] != true) break;
      after = Map<String, dynamic>.from(page['next'] as Map);
    }
  }

  /// Subscribes to activity pings for my active groups (§8.2). A missed ping
  /// is harmless: the next sync catches up.
  Future<void> _refreshRealtime() async {
    if (gateway.currentUserId == null) return;
    final List<String> groups = [
      for (final g in await (db.select(db.cloudGroups)
            ..where((t) => t.myStatus.equals('active'))
            ..orderBy([(t) => OrderingTerm(expression: t.id)]))
          .get())
        g.id
    ];
    if (listEquals(groups, _realtimeGroups) && _realtime != null) return;
    await _realtime?.cancel();
    _realtimeGroups = groups;
    _realtime = groups.isEmpty
        ? null
        : gateway.subscribeToActivity(groups, () {
            _pingDebounce?.cancel();
            _pingDebounce = Timer(
                const Duration(milliseconds: 800), () => sync(retryNow: false));
          });
  }

  /// Retries outbox entries that are waiting for their backoff.
  void _scheduleRetry() {
    _retryTimer?.cancel();
    () async {
      final OutboxEntry? next = await (db.select(db.syncOutbox)
            ..where((t) => t.status.equals('pending'))
            ..orderBy([(t) => OrderingTerm(expression: t.nextAttemptAt)])
            ..limit(1))
          .getSingleOrNull();
      if (next == null) return;
      final Duration wait = next.nextAttemptAt == null
          ? const Duration(seconds: 2)
          : next.nextAttemptAt!.difference(DateTime.now());
      _retryTimer = Timer(wait.isNegative ? const Duration(seconds: 1) : wait,
          () => sync(retryNow: false));
    }();
  }

  /// "Keep theirs" or dismiss a refused change (§8.4).
  ///
  /// A conflict already put the server's copy in the cache: only my entry
  /// goes. A refused change needs the server's copy first: the group is
  /// fetched again (the pull cursor has moved past it); offline, nothing
  /// changes and a network GatewayException is thrown. Only rows the server
  /// never had (version 0) are then deleted.
  Future<void> discard(String entryId) async {
    final OutboxEntry? entry = await (db.select(db.syncOutbox)
          ..where((t) => t.id.equals(entryId)))
        .getSingleOrNull();
    if (entry == null) return;
    if (entry.status == 'conflict' || entry.groupId == null) {
      await outbox.discard(entryId);
      await _afterSyncHooks();
      return;
    }
    // Out of the outbox first, so the pull doesn't skip it as pending.
    await outbox.discard(entryId);
    try {
      await pullGroup(entry.groupId!);
    } on GatewayException {
      await db.into(db.syncOutbox).insertOnConflictUpdate(entry);
      rethrow;
    }
    await db.transaction(() async {
      final bool neverSent = await (db.select(db.cloudExpenses)
                ..where(
                    (t) => t.id.equals(entry.entityId) & t.version.equals(0)))
              .getSingleOrNull() !=
          null;
      if (neverSent) {
        await (db.delete(db.cloudExpenses)
              ..where((t) => t.id.equals(entry.entityId)))
            .go();
        await (db.delete(db.cloudExpensePayers)
              ..where((t) => t.expenseId.equals(entry.entityId)))
            .go();
        await (db.delete(db.cloudExpenseShares)
              ..where((t) => t.expenseId.equals(entry.entityId)))
            .go();
        await (db.delete(db.cloudExpenseItems)
              ..where((t) => t.expenseId.equals(entry.entityId)))
            .go();
      }
      await (db.delete(db.cloudSettlements)
            ..where((t) => t.id.equals(entry.entityId) & t.version.equals(0)))
          .go();
      await (db.delete(db.cloudGroupMembers)
            ..where((t) => t.id.equals(entry.entityId) & t.version.equals(0)))
          .go();
    });
    await _afterSyncHooks();
  }

  Future<void> _afterSyncHooks() async {
    for (final Future<void> Function() hook in afterSync) {
      await hook();
    }
  }

  /// Signed out: stop listening. The cache is wiped by [signOutCleanup].
  Future<void> stop() async {
    _pingDebounce?.cancel();
    _retryTimer?.cancel();
    await _realtime?.cancel();
    _realtime = null;
    _realtimeGroups = const [];
    status.value = SyncStatus.idle;
  }

  /// §3.5: on sign-out, clear the cache, the outbox and the links.
  Future<void> signOutCleanup() async {
    await stop();
    await cache.wipe();
  }
}
