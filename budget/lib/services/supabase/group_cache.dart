// Applies server data (sync_pull pages, conflict snapshots) to the Drift cache
// (docs/supabase-design.md §8.2, §8.4). Upserts are idempotent: a row is
// skipped when the cache already has that version or newer, and when the
// outbox still holds an unsent change to it (the local change is shown on top
// until it's pushed, §8.5).

import 'dart:convert';

import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart';

class GroupCache {
  GroupCache(this.db);
  final FinanceDatabase db;

  static DateTime _time(Object? value) =>
      DateTime.parse(value as String).toLocal();
  static DateTime? _timeOrNull(Object? value) =>
      value == null ? null : _time(value);
  static int _int(Object? value) => (value as num).toInt();

  /// Entity ids with a pending, in-flight or conflicting outbox entry.
  Future<Set<String>> _pendingEntityIds() async {
    final rows = await (db.select(db.syncOutbox)
          ..where((t) =>
              t.status.isIn(['pending', 'inflight', 'conflict', 'failed'])))
        .get();
    return {for (final r in rows) r.entityId};
  }

  /// Applies one sync_pull (or sync_pull_group) page. Returns the ids of the
  /// groups in `memberships`.
  Future<Set<String>> applyPage(Map<String, dynamic> page) async {
    final Set<String> pending = await _pendingEntityIds();
    final Set<String> membershipGroups = {};
    await db.transaction(() async {
      for (final Map<String, dynamic> g
          in (page['groups'] as List? ?? const []).cast()) {
        await _upsertGroup(g, pending);
      }
      for (final Map<String, dynamic> m
          in (page['memberships'] as List? ?? const []).cast()) {
        membershipGroups.add(m['group_id'] as String);
        await (db.update(db.cloudGroups)
              ..where((t) => t.id.equals(m['group_id'] as String)))
            .write(CloudGroupsCompanion(
          myMemberId: Value(m['id'] as String),
          myStatus: Value(m['status'] as String),
          myRole: Value(m['role'] as String),
        ));
      }
      for (final Map<String, dynamic> m
          in (page['members'] as List? ?? const []).cast()) {
        await _upsertMember(m, pending);
      }
      for (final Map<String, dynamic> e
          in (page['expenses'] as List? ?? const []).cast()) {
        await upsertExpense(e, pending: pending);
      }
      for (final Map<String, dynamic> s
          in (page['settlements'] as List? ?? const []).cast()) {
        await upsertSettlement(s, pending: pending);
      }
      int lastActivity = 0;
      for (final Map<String, dynamic> a
          in (page['activity'] as List? ?? const []).cast()) {
        final int id = _int(a['id']);
        if (id > lastActivity) lastActivity = id;
        await db.into(db.cloudActivity).insertOnConflictUpdate(
              CloudActivityCompanion.insert(
                id: Value(id),
                groupId: a['group_id'] as String,
                actorId: Value(a['actor_id'] as String?),
                kind: a['kind'] as String,
                entityId: Value(a['entity_id'] as String?),
                summaryJson: jsonEncode(a['summary'] ?? const {}),
                createdAt: _time(a['created_at']),
              ),
            );
      }
      if (lastActivity > 0) {
        final SyncStateRow state = await syncState();
        if (lastActivity > state.lastActivityId) {
          await (db.update(db.syncState)..where((t) => t.id.equals(1)))
              .write(SyncStateCompanion(lastActivityId: Value(lastActivity)));
        }
      }
    });
    return membershipGroups;
  }

// A server copy at the SAME version as the cache is applied too: after my own
// push the outbox stamps the new version on my local copy, and only the pull
// brings what the server added (revisions, a reverted expense's content).
// Rows with a pending local change are still skipped.

  Future<void> _upsertGroup(Map<String, dynamic> g, Set<String> pending) async {
    final String id = g['id'] as String;
    if (pending.contains(id)) return;
    final CloudGroup? cached = await (db.select(db.cloudGroups)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final int version = _int(g['version']);
    if (cached != null && cached.version > version) return;
    await db.into(db.cloudGroups).insertOnConflictUpdate(CloudGroupsCompanion(
          id: Value(id),
          name: Value(g['name'] as String),
          colorHex: Value(g['color_hex'] as String?),
          currency: Value((g['currency'] as String).trim()),
          simplifyDebts: Value(g['simplify_debts'] as bool? ?? true),
          membersCanInvite: Value(g['members_can_invite'] as bool? ?? true),
          archivedAt: Value(_timeOrNull(g['archived_at'])),
          updatedAt: Value(_time(g['updated_at'])),
          version: Value(version),
          myMemberId: Value(cached?.myMemberId),
          myStatus: Value(cached?.myStatus ?? 'active'),
          myRole: Value(cached?.myRole ?? 'member'),
        ));
  }

  Future<void> _upsertMember(
      Map<String, dynamic> m, Set<String> pending) async {
    final String id = m['id'] as String;
    if (pending.contains(id)) return;
    final CloudGroupMember? cached = await (db.select(db.cloudGroupMembers)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final int version = _int(m['version']);
    if (cached != null && cached.version > version) return;
    await db
        .into(db.cloudGroupMembers)
        .insertOnConflictUpdate(CloudGroupMembersCompanion.insert(
          id: id,
          groupId: m['group_id'] as String,
          userId: Value(m['user_id'] as String?),
          displayName: m['display_name'] as String,
          role: m['role'] as String,
          status: m['status'] as String,
          version: version,
          updatedAt: _time(m['updated_at']),
        ));
  }

  /// Writes an expense with its payers, shares and items. With [force], the
  /// version check and the pending check are skipped (a conflict snapshot
  /// replaces the cache, §8.4).
  Future<void> upsertExpense(Map<String, dynamic> e,
      {Set<String> pending = const {}, bool force = false}) async {
    final String id = e['id'] as String;
    if (!force && pending.contains(id)) return;
    final CloudExpense? cached = await (db.select(db.cloudExpenses)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final int version = _int(e['version']);
    if (!force && cached != null && cached.version > version) return;
    await db.transaction(() async {
      await db.into(db.cloudExpenses).insertOnConflictUpdate(
            CloudExpensesCompanion.insert(
              id: id,
              groupId: e['group_id'] as String,
              title: e['title'] as String,
              amountMinor: _int(e['amount_minor']),
              currency: (e['currency'] as String).trim(),
              categoryKey: e['category_key'] as String? ?? 'other',
              spentAt: _time(e['spent_at']),
              splitMethod: e['split_method'] as String,
              createdBy: Value(e['created_by'] as String? ?? cached?.createdBy),
              deletedAt: Value(_timeOrNull(e['deleted_at'])),
              updatedAt: e['updated_at'] == null
                  ? DateTime.now()
                  : _time(e['updated_at']),
              version: version,
              revisionsJson: Value(e.containsKey('revisions')
                  ? jsonEncode([
                      for (final Map r in (e['revisions'] as List).cast<Map>())
                        {
                          'id': r['id'],
                          'version': r['version'],
                          'replacedBy': r['replaced_by'],
                          'replacedAt': r['replaced_at'],
                        }
                    ])
                  : (cached?.revisionsJson ?? '[]')),
            ),
          );
      await replaceExpenseChildren(
        id,
        payers: {
          for (final Map p in (e['payers'] as List? ?? const []).cast<Map>())
            p['member_id'] as String: _int(p['paid_minor'])
        },
        shares: [
          for (final Map s in (e['shares'] as List? ?? const []).cast<Map>())
            CloudExpenseSharesCompanion.insert(
              expenseId: id,
              memberId: s['member_id'] as String,
              owedMinor: _int(s['owed_minor']),
              shareInput: Value((s['share_input'] as num?)?.toDouble()),
            )
        ],
        items: [
          for (final Map i in (e['items'] as List? ?? const []).cast<Map>())
            CloudExpenseItemsCompanion.insert(
              id: i['id'] as String,
              expenseId: id,
              position: _int(i['position'] ?? 0),
              kind: Value(i['kind'] as String? ?? 'item'),
              split: Value(i['split'] as String? ?? 'equal'),
              name: i['name'] as String,
              amountMinor: _int(i['amount_minor']),
              categoryKey: Value(i['category_key'] as String?),
              sharesJson: jsonEncode([
                for (final Map s
                    in (i['shares'] as List? ?? const []).cast<Map>())
                  {
                    'memberId': s['member_id'],
                    'weight': s['weight'],
                    'exactMinor': s['exact_minor'],
                    'owedMinor': s['owed_minor'],
                  }
              ]),
            )
        ],
      );
    });
  }

  Future<void> replaceExpenseChildren(
    String expenseId, {
    required Map<String, int> payers,
    required List<CloudExpenseSharesCompanion> shares,
    required List<CloudExpenseItemsCompanion> items,
  }) async {
    await (db.delete(db.cloudExpensePayers)
          ..where((t) => t.expenseId.equals(expenseId)))
        .go();
    await (db.delete(db.cloudExpenseShares)
          ..where((t) => t.expenseId.equals(expenseId)))
        .go();
    await (db.delete(db.cloudExpenseItems)
          ..where((t) => t.expenseId.equals(expenseId)))
        .go();
    for (final MapEntry<String, int> p in payers.entries) {
      await db.into(db.cloudExpensePayers).insert(
          CloudExpensePayersCompanion.insert(
              expenseId: expenseId, memberId: p.key, paidMinor: p.value));
    }
    for (final CloudExpenseSharesCompanion s in shares) {
      await db.into(db.cloudExpenseShares).insert(s);
    }
    for (final CloudExpenseItemsCompanion i in items) {
      await db.into(db.cloudExpenseItems).insert(i);
    }
  }

  Future<void> upsertSettlement(Map<String, dynamic> s,
      {Set<String> pending = const {}, bool force = false}) async {
    final String id = s['id'] as String;
    if (!force && pending.contains(id)) return;
    final CloudSettlement? cached = await (db.select(db.cloudSettlements)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final int version = _int(s['version']);
    if (!force && cached != null && cached.version > version) return;
    await db.into(db.cloudSettlements).insertOnConflictUpdate(
          CloudSettlementsCompanion.insert(
            id: id,
            groupId: s['group_id'] as String,
            kind: s['kind'] as String,
            fromMemberId: s['from_member_id'] as String,
            toMemberId: s['to_member_id'] as String,
            amountMinor: _int(s['amount_minor']),
            currency: (s['currency'] as String).trim(),
            settledAt: _time(s['settled_at']),
            method: Value(s['method'] as String?),
            createdBy: Value(s['created_by'] as String? ?? cached?.createdBy),
            deletedAt: Value(_timeOrNull(s['deleted_at'])),
            updatedAt: s['updated_at'] == null
                ? DateTime.now()
                : _time(s['updated_at']),
            version: version,
          ),
        );
  }

  Future<SyncStateRow> syncState() async {
    final SyncStateRow? row = await (db.select(db.syncState)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row != null) return row;
    await db.into(db.syncState).insert(const SyncStateCompanion(id: Value(1)));
    return (db.select(db.syncState)..where((t) => t.id.equals(1))).getSingle();
  }

  /// Clears everything tied to the signed-in account (§3.5 sign-out, §8.6
  /// account switch): the cache, the outbox, the sync state, and the links
  /// (linked transactions stay as ordinary personal transactions, §9.7).
  Future<void> wipe({String? newOwner}) async {
    await db.transaction(() async {
      for (final TableInfo table in [
        db.cloudGroups,
        db.cloudGroupMembers,
        db.cloudExpenses,
        db.cloudExpensePayers,
        db.cloudExpenseShares,
        db.cloudExpenseItems,
        db.cloudSettlements,
        db.cloudActivity,
        db.syncOutbox,
        db.syncState,
        db.sharedLedgerLinks,
        db.localExpenseItems,
      ]) {
        await db.delete(table).go();
      }
      await db.into(db.syncState).insert(
          SyncStateCompanion(id: const Value(1), ownerUserId: Value(newOwner)));
    });
  }
}
