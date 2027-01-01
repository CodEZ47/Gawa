// Shared groups for the screens (docs/supabase-design.md §8.1, §8.5):
// every screen reads from the Drift cache; writes go to the cache and the
// outbox first, then sync. Actions that need the server to decide (creating a
// group, invites, leaving, roles, archiving) are online RPCs.

import 'dart:async';
import 'dart:convert';

import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/group_balances.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/outbox_service.dart';
import 'package:budget/services/supabase/payloads.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// An online action failed; [message] is plain words for a snackbar.
class GroupActionException implements Exception {
  const GroupActionException(this.message, {this.offline = false});
  final String message;
  final bool offline;
  @override
  String toString() => 'GroupActionException($message)';
}

/// An expense with its payers and shares, read from the cache.
class ExpenseWithSplit {
  const ExpenseWithSplit(this.expense, this.payers, this.shares, this.items,
      {this.pending = false});
  final CloudExpense expense;
  final Map<String, int> payers;
  final Map<String, int> shares;
  final List<CloudExpenseItem> items;

  /// Has an unsent change (shown as "Pending", §8.5).
  final bool pending;
}

class GroupView {
  const GroupView({
    required this.group,
    required this.members,
    required this.expenses,
    required this.settlements,
    required this.pendingIds,
  });
  final CloudGroup group;
  final List<CloudGroupMember> members;
  final List<ExpenseWithSplit> expenses;
  final List<CloudSettlement> settlements;
  final Set<String> pendingIds;

  CloudGroupMember? member(String? id) {
    for (final m in members) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<CloudGroupMember> get activeMembers =>
      members.where((m) => m.status == 'active').toList();

  String? get myId => group.myMemberId;

  bool get canWrite => group.archivedAt == null && group.myStatus == 'active';

  bool get isAdmin => group.myRole == 'owner' || group.myRole == 'admin';

  Iterable<BalanceExpense> get _balanceExpenses => expenses
      .where((e) => e.expense.deletedAt == null)
      .map((e) => BalanceExpense(paid: e.payers, owed: e.shares));

  Iterable<BalanceSettlement> get _balanceSettlements => settlements
      .where((s) => s.deletedAt == null)
      .map((s) => BalanceSettlement(
          from: s.fromMemberId, to: s.toMemberId, amountMinor: s.amountMinor));

  /// §6.1: every member's net (positive = the group owes them).
  Map<String, int> get nets =>
      memberNets(_balanceExpenses, _balanceSettlements);

  int get myNet => nets[myId] ?? 0;

  /// §6.3: who pays whom to settle up.
  List<Debt> get suggestions => settleUpSuggestions(
        simplify: group.simplifyDebts,
        expenses: _balanceExpenses,
        settlements: _balanceSettlements,
      );

  /// §6.2: what each other person and I owe each other directly (for
  /// forgiveness, which only clears a direct debt).
  List<Debt> get directDebts =>
      pairDebts(_balanceExpenses, _balanceSettlements);
}

class GroupsRepository {
  GroupsRepository(this.db, this.sync, {SharedLedgerService? ledger})
      : ledger = ledger ?? SharedLedgerService(db);

  final FinanceDatabase db;
  final CloudSyncService sync;
  final SharedLedgerService ledger;
  static const Uuid _uuid = Uuid();

  SupabaseGateway get _gateway => sync.gateway;
  OutboxService get _outbox => sync.outbox;

  /// Run after every local change (e.g. the personal-ledger update, §9.3).
  final List<Future<void> Function()> afterLocalChange = [];

  // ---------------------------------------------------------------- reads

  Stream<List<CloudGroup>> watchGroups() => (db.select(db.cloudGroups)
        ..orderBy([
          (t) => OrderingTerm(expression: t.archivedAt.isNotNull()),
          (t) => OrderingTerm(expression: t.name.collate(Collate.noCase)),
        ]))
      .watch();

  /// Everything one group screen needs, updated whenever the cache changes.
  Stream<GroupView?> watchGroup(String groupId) {
    final Stream<void> changes = db
        .customSelect('SELECT 1', readsFrom: {
          db.cloudGroups,
          db.cloudGroupMembers,
          db.cloudExpenses,
          db.cloudExpensePayers,
          db.cloudExpenseShares,
          db.cloudExpenseItems,
          db.cloudSettlements,
          db.syncOutbox,
        })
        .watch()
        .map((_) {});
    return changes.asyncMap((_) => loadGroup(groupId));
  }

  /// Every group I'm in, for summaries (the home screen).
  Stream<List<GroupView>> watchAllGroups() {
    final Stream<void> changes = db
        .customSelect('SELECT 1', readsFrom: {
          db.cloudGroups,
          db.cloudGroupMembers,
          db.cloudExpenses,
          db.cloudExpensePayers,
          db.cloudExpenseShares,
          db.cloudSettlements,
          db.syncOutbox,
        })
        .watch()
        .map((_) {});
    return changes.asyncMap((_) async {
      final List<GroupView> out = [];
      for (final CloudGroup g in await db.select(db.cloudGroups).get()) {
        final GroupView? v = await loadGroup(g.id);
        if (v != null) out.add(v);
      }
      return out;
    });
  }

  Future<GroupView?> loadGroup(String groupId) async {
    final CloudGroup? group = await (db.select(db.cloudGroups)
          ..where((t) => t.id.equals(groupId)))
        .getSingleOrNull();
    if (group == null) return null;
    final members = await (db.select(db.cloudGroupMembers)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm(expression: t.displayName)]))
        .get();
    final expenses = await (db.select(db.cloudExpenses)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.spentAt, mode: OrderingMode.desc)
          ]))
        .get();
    final Set<String> ids = {for (final e in expenses) e.id};
    final payers = await (db.select(db.cloudExpensePayers)
          ..where((t) => t.expenseId.isIn(ids)))
        .get();
    final shares = await (db.select(db.cloudExpenseShares)
          ..where((t) => t.expenseId.isIn(ids)))
        .get();
    final items = await (db.select(db.cloudExpenseItems)
          ..where((t) => t.expenseId.isIn(ids))
          ..orderBy([(t) => OrderingTerm(expression: t.position)]))
        .get();
    final settlements = await (db.select(db.cloudSettlements)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.settledAt, mode: OrderingMode.desc)
          ]))
        .get();
    final Set<String> pending = {
      for (final o in await (db.select(db.syncOutbox)
            ..where((t) =>
                t.status.isIn(['pending', 'inflight', 'failed', 'conflict'])))
          .get())
        o.entityId
    };
    return GroupView(
      group: group,
      members: members,
      expenses: [
        for (final e in expenses)
          ExpenseWithSplit(
            e,
            {
              for (final p in payers.where((p) => p.expenseId == e.id))
                p.memberId: p.paidMinor
            },
            {
              for (final s in shares.where((s) => s.expenseId == e.id))
                s.memberId: s.owedMinor
            },
            items.where((i) => i.expenseId == e.id).toList(),
            pending: pending.contains(e.id),
          ),
      ],
      settlements: settlements,
      pendingIds: pending,
    );
  }

  Stream<List<CloudActivityEntry>> watchActivity(String groupId) =>
      (db.select(db.cloudActivity)
            ..where((t) => t.groupId.equals(groupId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc)
            ])
            ..limit(200))
          .watch();

  /// My personal-only items and the personal parts of adjustments (§9.8).
  Future<List<LocalExpenseItem>> personalItemsOf(String expenseId) =>
      (db.select(db.localExpenseItems)
            ..where((t) => t.expenseId.equals(expenseId))
            ..orderBy([(t) => OrderingTerm(expression: t.position)]))
          .get();

  // ---------------------------------------------------- local-first writes

  /// Saves an expense: cache + personal items + outbox, then syncs.
  /// [linkTransactionPk]: the personal transaction it was split from (an SMS
  /// draft, §9.6), which becomes my share or the personal part.
  Future<void> saveExpense(BuiltExpense built,
      {String? linkTransactionPk}) async {
    final SharedExpensePayload p = built.payload;
    final CloudExpense? existing = await (db.select(db.cloudExpenses)
          ..where((t) => t.id.equals(p.id)))
        .getSingleOrNull();
    await db.transaction(() async {
      await db.into(db.cloudExpenses).insertOnConflictUpdate(
            CloudExpensesCompanion.insert(
              id: p.id,
              groupId: p.groupId,
              title: p.title,
              amountMinor: p.amountMinor,
              currency: p.currency,
              categoryKey: p.categoryKey,
              spentAt: p.spentAt,
              splitMethod: p.splitMethod.name,
              createdBy: Value(existing?.createdBy ?? _gateway.currentUserId),
              deletedAt: const Value(null),
              updatedAt: DateTime.now(),
              version: existing?.version ?? 0,
              revisionsJson: Value(existing?.revisionsJson ?? '[]'),
            ),
          );
      await sync.cache.replaceExpenseChildren(
        p.id,
        payers: {for (final x in p.payers) x.memberId: x.paidMinor},
        shares: [
          for (final s in p.shares)
            CloudExpenseSharesCompanion.insert(
                expenseId: p.id,
                memberId: s.memberId,
                owedMinor: s.owedMinor,
                shareInput: Value(s.shareInput)),
        ],
        items: [
          for (final SplitLine l in p.items)
            CloudExpenseItemsCompanion.insert(
              id: l.id,
              expenseId: p.id,
              position: l.position,
              kind: Value(l.kind.name),
              split: Value(l.split.name),
              name: l.name,
              amountMinor: l.amountMinor,
              categoryKey:
                  Value(l.kind == LineKind.item ? l.categoryKey : null),
              sharesJson: jsonEncode([
                for (final s in l.shares)
                  {
                    'memberId': s.memberId,
                    'weight': s.weight,
                    'exactMinor': s.exactMinor,
                    'owedMinor': built.lineOwed[l.id]?[s.memberId] ?? 0,
                  }
              ]),
            ),
        ],
      );
      await (db.delete(db.localExpenseItems)
            ..where((t) => t.expenseId.equals(p.id)))
          .go();
      for (final PersonalItem item in built.personalItems) {
        await db
            .into(db.localExpenseItems)
            .insert(LocalExpenseItemsCompanion.insert(
              id: item.id,
              expenseId: p.id,
              name: item.name,
              amountMinor: item.amountMinor,
              categoryFk: Value(item.categoryFk),
              position: item.position,
              baseAmountMinor: Value(item.baseAmountMinor),
            ));
      }
      for (final MapEntry<String, (LineKind, int)> adj
          in built.personalAdjustments.entries) {
        await db
            .into(db.localExpenseItems)
            .insert(LocalExpenseItemsCompanion.insert(
              id: adj.key,
              expenseId: p.id,
              name: adj.value.$1.name,
              amountMinor: adj.value.$2,
              position: 1000 +
                  built.personalAdjustments.keys.toList().indexOf(adj.key),
              kind: Value(adj.value.$1.name),
            ));
      }
      await _outbox.enqueue(
        op: OutboxOp.saveExpense,
        entityId: p.id,
        groupId: p.groupId,
        payload: p.toJson(),
        baseVersion: existing?.version == 0 ? null : existing?.version,
      );
      if (linkTransactionPk != null) {
        await ledger.linkExisting(
          transactionPk: linkTransactionPk,
          expenseId: p.id,
          asPersonalPart: built.personalItems.isNotEmpty,
          personalTotalMinor: built.personalTotal,
          currency: p.currency,
        );
      } else {
        await ledger.setPersonalPart(p.id, built.personalTotal, p.currency,
            title: p.title,
            date: p.spentAt,
            // The personal part follows the expense's category unless the
            // item has its own.
            categoryFk: built.personalItems.isEmpty
                ? null
                : built.personalItems.first.categoryFk ??
                    await ledger.localCategoryFor(p.categoryKey));
      }
    });
    await _changed();
  }

  /// Deletes for everyone (Undo: [restoreExpense]). My personal part of the
  /// bill stays a personal expense unless [keepPersonalPart] is false (§9.8).
  Future<void> deleteExpense(String expenseId,
      {bool keepPersonalPart = true}) async {
    if (!keepPersonalPart) {
      final List<SharedLedgerLink> parts =
          await (db.select(db.sharedLedgerLinks)
                ..where((t) =>
                    t.sourceId.equals(expenseId) &
                    t.role.equals(LedgerRole.personalPart)))
              .get();
      await db.transaction(() async {
        for (final SharedLedgerLink l in parts) {
          // A transaction I already had (an SMS) is never deleted: it goes
          // back to its original amount while the expense is deleted.
          if (l.originalAmount != null) continue;
          await (db.delete(db.sharedLedgerLinks)
                ..where((t) => t.transactionPk.equals(l.transactionPk)))
              .go();
          await (db.delete(db.transactions)
                ..where((t) => t.transactionPk.equals(l.transactionPk)))
              .go();
        }
        await (db.delete(db.localExpenseItems)
              ..where((t) => t.expenseId.equals(expenseId)))
            .go();
      });
    }
    await _setDeleted(expenseId, deleted: true);
  }

  /// The personal part of a bill (its transaction), if I have one.
  Future<bool> hasPersonalPart(String expenseId) async =>
      (await (db.select(db.sharedLedgerLinks)
                ..where((t) =>
                    t.sourceId.equals(expenseId) &
                    t.role.equals(LedgerRole.personalPart)))
              .get())
          .isNotEmpty;

  /// Undo a delete.
  Future<void> restoreExpense(String expenseId) =>
      _setDeleted(expenseId, deleted: false);

  Future<void> _setDeleted(String expenseId, {required bool deleted}) async {
    final CloudExpense e = await (db.select(db.cloudExpenses)
          ..where((t) => t.id.equals(expenseId)))
        .getSingle();
    await db.transaction(() async {
      await (db.update(db.cloudExpenses)..where((t) => t.id.equals(expenseId)))
          .write(CloudExpensesCompanion(
              deletedAt: Value(deleted ? DateTime.now() : null)));
      await _outbox.enqueue(
        op: deleted ? OutboxOp.deleteExpense : OutboxOp.restoreExpense,
        entityId: expenseId,
        groupId: e.groupId,
        payload: const {},
        baseVersion: e.version,
      );
    });
    await _changed();
  }

  /// History → "Restore this version" (and Undo after an edit).
  Future<void> revertExpense(String expenseId, int revisionId) async {
    final CloudExpense e = await (db.select(db.cloudExpenses)
          ..where((t) => t.id.equals(expenseId)))
        .getSingle();
    await _outbox.enqueue(
      op: OutboxOp.revertExpense,
      entityId: expenseId,
      groupId: e.groupId,
      payload: {'revision_id': revisionId},
      baseVersion: e.version,
    );
    await _changed();
  }

  /// Records a payment (from → to, [method]) or a forgiveness (the creditor
  /// [to] forgives the debtor [from]).
  Future<String> recordSettlement({
    required String groupId,
    required String kind,
    required String fromMemberId,
    required String toMemberId,
    required int amountMinor,
    required String currency,
    DateTime? settledAt,
    String? method,
  }) async {
    final SettlementPayload p = SettlementPayload(
      id: _uuid.v4(),
      groupId: groupId,
      kind: kind,
      fromMemberId: fromMemberId,
      toMemberId: toMemberId,
      amountMinor: amountMinor,
      currency: currency,
      settledAt: settledAt ?? DateTime.now(),
      method: kind == 'payment' ? (method ?? 'cash') : null,
    );
    await db.transaction(() async {
      await db
          .into(db.cloudSettlements)
          .insert(CloudSettlementsCompanion.insert(
            id: p.id,
            groupId: groupId,
            kind: kind,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            amountMinor: amountMinor,
            currency: currency,
            settledAt: p.settledAt,
            method: Value(p.method),
            createdBy: Value(_gateway.currentUserId),
            updatedAt: DateTime.now(),
            version: 0,
          ));
      await _outbox.enqueue(
          op: OutboxOp.saveSettlement,
          entityId: p.id,
          groupId: groupId,
          payload: p.toJson());
    });
    await _changed();
    return p.id;
  }

  Future<void> deleteSettlement(String settlementId) async {
    final CloudSettlement s = await (db.select(db.cloudSettlements)
          ..where((t) => t.id.equals(settlementId)))
        .getSingle();
    await db.transaction(() async {
      await (db.update(db.cloudSettlements)
            ..where((t) => t.id.equals(settlementId)))
          .write(CloudSettlementsCompanion(deletedAt: Value(DateTime.now())));
      await _outbox.enqueue(
          op: OutboxOp.deleteSettlement,
          entityId: settlementId,
          groupId: s.groupId,
          payload: const {},
          baseVersion: s.version);
    });
    await _changed();
  }

  /// Someone who isn't on Gawa yet (§4.4). Works offline.
  Future<String> addPlaceholder(String groupId, String displayName) async {
    final String name = displayName.trim();
    if (name.isEmpty || name.length > 60) {
      throw const GroupActionException('Names are 1 to 60 characters.');
    }
    final String id = _uuid.v4();
    await db.transaction(() async {
      await db
          .into(db.cloudGroupMembers)
          .insert(CloudGroupMembersCompanion.insert(
            id: id,
            groupId: groupId,
            displayName: name,
            role: 'member',
            status: 'active',
            version: 0,
            updatedAt: DateTime.now(),
          ));
      await _outbox.enqueue(
          op: OutboxOp.addPlaceholder,
          entityId: id,
          groupId: groupId,
          payload: {'group_id': groupId, 'display_name': name});
    });
    await _changed();
    return id;
  }

  /// Renames me or a placeholder.
  Future<void> renameMember(String memberId, String displayName) async {
    final String name = displayName.trim();
    if (name.isEmpty || name.length > 60) {
      throw const GroupActionException('Names are 1 to 60 characters.');
    }
    final CloudGroupMember m = await (db.select(db.cloudGroupMembers)
          ..where((t) => t.id.equals(memberId)))
        .getSingle();
    await db.transaction(() async {
      await (db.update(db.cloudGroupMembers)
            ..where((t) => t.id.equals(memberId)))
          .write(CloudGroupMembersCompanion(displayName: Value(name)));
      await _outbox.enqueue(
          op: OutboxOp.renameMember,
          entityId: memberId,
          groupId: m.groupId,
          payload: {'display_name': name});
    });
    await _changed();
  }

  Future<void> _changed() async {
    await ledger.reconcile();
    for (final Future<void> Function() hook in afterLocalChange) {
      await hook();
    }
    unawaited(sync.sync());
  }

  // --------------------------------------------------------- online only

  Future<Map<String, dynamic>> _online(
      String rpc, Map<String, dynamic> params) async {
    try {
      return await _gateway.rpc(rpc, params);
    } on GatewayException catch (e) {
      if (e.network) {
        throw const GroupActionException(
            'No connection. This needs the internet.',
            offline: true);
      }
      if (e.sessionExpired) {
        throw const GroupActionException('Sign in again to continue.');
      }
      throw GroupActionException(friendlyError(e));
    }
  }

  Future<void> _refresh(String groupId) async {
    try {
      await sync.pullGroup(groupId);
      await sync.sync();
    } on GatewayException {
      // The next sync catches up.
    }
  }

  /// Creates a group (online: the server creates my membership).
  Future<String> createGroup({
    required String name,
    required String currency,
    required String myDisplayName,
    String? colorHex,
  }) async {
    final String id = _uuid.v4();
    await _online('create_group', {
      'p_id': id,
      'p_name': name.trim(),
      'p_color_hex': colorHex,
      'p_currency': currency,
      'p_my_display_name': myDisplayName.trim(),
    });
    await _refresh(id);
    return id;
  }

  /// Returns {code, expires_at, max_uses}. The code is shown once (§7).
  Future<Map<String, dynamic>> createInvite(String groupId,
      {String? placeholderMemberId, int? maxUses}) async {
    final Map<String, dynamic> answer = await _online('create_invite', {
      'p_group_id': groupId,
      'p_placeholder_member_id': placeholderMemberId,
      'p_max_uses': placeholderMemberId != null ? 1 : maxUses,
    });
    return answer;
  }

  /// {status: ok|invalid|rate_limited, group_name, member_count,
  /// inviter_display_name, placeholder_name}
  Future<Map<String, dynamic>> previewInvite(String code) =>
      _online('preview_invite', {'p_code': code});

  /// {status: joined|already_member|invalid|rate_limited, group_id}
  Future<Map<String, dynamic>> acceptInvite(
      String code, String displayName) async {
    final Map<String, dynamic> answer = await _online('accept_invite',
        {'p_code': code, 'p_display_name': displayName.trim()});
    final String? groupId = answer['group_id'] as String?;
    if (groupId != null) await _refresh(groupId);
    return answer;
  }

  Future<void> revokeInvite(String inviteId) =>
      _online('revoke_invite', {'p_invite_id': inviteId});

  Future<void> leaveGroup(String groupId) async {
    await _online('leave_group', {'p_group_id': groupId});
    await _refresh(groupId);
  }

  Future<void> removeMember(String groupId, String memberId) async {
    await _online('remove_member', {'p_member_id': memberId});
    await _refresh(groupId);
  }

  Future<void> setRole(String groupId, String memberId, String role) async {
    await _online('set_member_role', {'p_member_id': memberId, 'p_role': role});
    await _refresh(groupId);
  }

  /// Group settings (admins, online): the name and "simplify debts".
  Future<void> updateGroupSettings(String groupId,
      {String? name, bool? simplifyDebts}) async {
    final String? trimmed = name?.trim();
    if (trimmed != null && (trimmed.isEmpty || trimmed.length > 60)) {
      throw const GroupActionException('Use a name of 1 to 60 characters.');
    }
    try {
      await _gateway.updateGroup(
          id: groupId, name: trimmed, simplifyDebts: simplifyDebts);
    } on GatewayException catch (e) {
      if (e.network) {
        throw const GroupActionException(
            'No connection. This needs the internet.',
            offline: true);
      }
      throw GroupActionException(friendlyError(e));
    }
    await _refresh(groupId);
  }

  Future<void> setArchived(String groupId, bool archived) async {
    await _online(archived ? 'archive_group' : 'unarchive_group',
        {'p_group_id': groupId});
    await _refresh(groupId);
  }
}
