// Drift schema 51 (docs/supabase-design.md §8.6, §9.8): the cache of server group
// data, the outbox, sync state, and the device-local links between shared
// expenses and personal transactions.
//
// SYNC-SENSITIVE: the Cloud* tables, SyncOutbox and SyncState hold another
// person's view of shared data. They are cleared on sign-out and when a
// different account signs in (SyncState.ownerUserId). They are never uploaded:
// the server is the source of truth and only the outbox payloads (built field by
// field, allowlisted) are sent.
//
// Money is always integer minor units of the group's currency (§4.1).

import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart';

@DataClassName('CloudGroup')
class CloudGroups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get currency => text()();
  BoolColumn get simplifyDebts => boolean().withDefault(const Constant(true))();
  BoolColumn get membersCanInvite =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Server version; 0 = created on this device and not yet synced.
  IntColumn get version => integer()();
  TextColumn get myMemberId => text().nullable()();

  /// active | left | removed
  TextColumn get myStatus => text()();

  /// owner | admin | member
  TextColumn get myRole => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CloudGroupMember')
@TableIndex(name: 'cloud_group_members_group', columns: {#groupId})
class CloudGroupMembers extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();

  /// null = placeholder (not on Gawa yet) or a deleted account.
  TextColumn get userId => text().nullable()();
  TextColumn get displayName => text()();
  TextColumn get role => text()();
  TextColumn get status => text()();
  IntColumn get version => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CloudExpense')
@TableIndex(name: 'cloud_expenses_group_spent', columns: {#groupId, #spentAt})
class CloudExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get title => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();

  /// food | transport | rent | utilities | entertainment | other (§4.2)
  TextColumn get categoryKey => text()();
  DateTimeColumn get spentAt => dateTime()();

  /// equal | exact | percent | shares | itemized
  TextColumn get splitMethod => text()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Server version; 0 = created on this device and not yet synced.
  IntColumn get version => integer()();

  /// Revision metadata from the server, for History: [{id, version, replacedBy,
  /// replacedAt}].
  TextColumn get revisionsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CloudExpensePayer')
class CloudExpensePayers extends Table {
  TextColumn get expenseId => text()();
  TextColumn get memberId => text()();
  IntColumn get paidMinor => integer()();

  @override
  Set<Column> get primaryKey => {expenseId, memberId};
}

@DataClassName('CloudExpenseShare')
@TableIndex(name: 'cloud_expense_shares_member', columns: {#memberId})
class CloudExpenseShares extends Table {
  TextColumn get expenseId => text()();
  TextColumn get memberId => text()();
  IntColumn get owedMinor => integer()();

  /// percent (0–100) or portions weight; null for equal/exact/itemized.
  RealColumn get shareInput => real().nullable()();

  @override
  Set<Column> get primaryKey => {expenseId, memberId};
}

@DataClassName('CloudExpenseItem')
@TableIndex(name: 'cloud_expense_items_expense', columns: {#expenseId})
class CloudExpenseItems extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId => text()();
  IntColumn get position => integer()();

  /// item | tax | tip | service | discount
  TextColumn get kind => text().withDefault(const Constant('item'))();

  /// equal | shares | exact | proportional
  TextColumn get split => text().withDefault(const Constant('equal'))();
  TextColumn get name => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get categoryKey => text().nullable()();

  /// [{memberId, weight, exactMinor, owedMinor}] (owedMinor from the server).
  TextColumn get sharesJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CloudSettlement')
@TableIndex(name: 'cloud_settlements_group', columns: {#groupId})
class CloudSettlements extends Table {
  TextColumn get id => text()();
  TextColumn get groupId => text()();

  /// payment | forgiveness
  TextColumn get kind => text()();
  TextColumn get fromMemberId => text()();
  TextColumn get toMemberId => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  DateTimeColumn get settledAt => dateTime()();
  TextColumn get method => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CloudActivityEntry')
@TableIndex(name: 'cloud_activity_group', columns: {#groupId, #id})
class CloudActivity extends Table {
  IntColumn get id => integer()();
  TextColumn get groupId => text()();
  TextColumn get actorId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get entityId => text().nullable()();
  TextColumn get summaryJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Changes waiting to be sent, in order (§8.3). payloadJson is exactly the RPC
/// payload, built from an allowlist; never a serialised local row.
@DataClassName('OutboxEntry')
@TableIndex(name: 'sync_outbox_status_next', columns: {#status, #nextAttemptAt})
class SyncOutbox extends Table {
  /// = the RPC's mutation_id, so a retry is idempotent.
  TextColumn get id => text()();
  TextColumn get op => text()();
  TextColumn get entityId => text()();
  TextColumn get groupId => text().nullable()();
  TextColumn get payloadJson => text()();
  IntColumn get baseVersion => integer().nullable()();

  /// pending | inflight | failed | conflict
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A single row (id 1).
@DataClassName('SyncStateRow')
class SyncState extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// The account the cache belongs to; a different account wipes it.
  TextColumn get ownerUserId => text().nullable()();
  DateTimeColumn get pullCursor => dateTime().nullable()();
  IntColumn get lastActivityId => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Device-local: which local category each shared key maps to (§4.2).
@DataClassName('SharedCategoryMapping')
class SharedCategoryMap extends Table {
  TextColumn get categoryKey => text()();
  TextColumn get localCategoryPk =>
      text().references(Categories, #categoryPk)();

  @override
  Set<Column> get primaryKey => {categoryKey};
}

/// Personal ↔ shared link (§9). The personal Transactions table is unchanged.
@DataClassName('SharedLedgerLink')
@TableIndex(name: 'shared_ledger_links_source', columns: {#sourceType, #sourceId})
class SharedLedgerLinks extends Table {
  TextColumn get transactionPk =>
      text().references(Transactions, #transactionPk)();

  /// expense | settlement
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();

  /// share | clearing | settlement | forgiveness_offset | personal_part
  TextColumn get role => text()();
  IntColumn get appliedVersion => integer()();
  BoolColumn get hiddenByUser => boolean().withDefault(const Constant(false))();

  /// A transaction I already had ("Split with group", an SMS draft, §9.6):
  /// its amount before it was linked. It is mine, so it is never deleted:
  /// when the expense is deleted it goes back to this amount (v53).
  RealColumn get originalAmount => real().nullable()();

  @override
  Set<Column> get primaryKey => {transactionPk};
}

/// Personal-only items of a shared bill (D24, §9.8): never synced, never in a
/// payload.
@DataClassName('LocalExpenseItem')
@TableIndex(name: 'local_expense_items_expense', columns: {#expenseId})
class LocalExpenseItems extends Table {
  TextColumn get id => text()();
  TextColumn get expenseId => text()();
  TextColumn get name => text()();

  /// An item: its amount including its share of tax, tip and discount.
  /// An adjustment row: the personal part of that adjustment (signed: a
  /// discount is negative).
  IntColumn get amountMinor => integer()();
  TextColumn get categoryFk => text().nullable()();
  IntColumn get position => integer()();

  /// v52. 'item', or the adjustment kind (tax, tip, service, discount) for
  /// the personal part of an adjustment line; [id] is then that line's id.
  /// Kept so editing the bill rebuilds exactly what was saved.
  TextColumn get kind => text().withDefault(const Constant('item'))();

  /// v52. An item's amount as entered, before tax, tip and discount.
  IntColumn get baseAmountMinor => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Default local category for each shared key (§4.2): Cashew's default
/// categories. `other` maps to "Group expenses", created on demand.
const Map<String, String> kDefaultSharedCategoryPks = {
  'food': '2', // Groceries
  'transport': '4', // Transit
  'rent': '6', // Bills & Fees
  'utilities': '6', // Bills & Fees
  'entertainment': '5', // Entertainment
};

/// Seeds [SharedCategoryMap] with the defaults whose local category exists.
/// Existing mappings are kept.
Future<void> seedSharedCategoryMap(GeneratedDatabase db) async {
  for (final MapEntry<String, String> entry
      in kDefaultSharedCategoryPks.entries) {
    await db.customStatement(
      'INSERT OR IGNORE INTO shared_category_map (category_key, local_category_pk) '
      'SELECT ?, category_pk FROM categories WHERE category_pk = ?',
      [entry.key, entry.value],
    );
  }
}
