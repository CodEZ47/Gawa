// The old device-only groups: read-only, exported as CSV (Phase 4).
import 'package:budget/database/tables.dart';
import 'package:budget/services/legacy_groups_export.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_sqlite.dart';

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('one CSV row per person per expense, quoted where needed', () async {
    final db = FinanceDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: const Value('w'), name: 'Cash', order: 0));
    await db.into(db.categories).insert(CategoriesCompanion.insert(
        categoryPk: const Value('2'), name: 'Groceries', order: 0));
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        transactionPk: const Value('t1'),
        name: 'Dinner, "the good one"',
        amount: -9000,
        note: '',
        categoryFk: '2',
        walletFk: const Value('w')));
    await db.into(db.groups).insert(GroupsCompanion.insert(
        id: const Value('g1'), name: 'Flat', colorHex: '#ff0000'));
    for (final (id, name) in [('a', 'Alice'), ('b', 'Bob')]) {
      await db.into(db.groupMembers).insert(GroupMembersCompanion.insert(
          id: Value(id), groupId: 'g1', name: name, deviceIdHash: 'h-$id'));
    }
    await db.into(db.sharedExpenses).insert(SharedExpensesCompanion.insert(
        groupId: 'g1',
        transactionId: 't1',
        payerId: 'a',
        splitsJson:
            '[{"memberId":"a","amount":4500},{"memberId":"b","amount":4500,"settled":true}]',
        totalAmount: 9000,
        dateCreated: Value(DateTime(2026, 11, 3))));

    final groups = await loadLegacyGroups(db);
    expect(groups.single.members.map((m) => m.name), ['Alice', 'Bob']);
    expect(groups.single.expenses, hasLength(1));

    final csv = await legacyGroupsCsv(db);
    expect(csv.trim().split('\n'), [
      'group,date,expense,total,paid_by,person,part,settled',
      'Flat,2026-11-03,"Dinner, ""the good one""",9000.0,Alice,Alice,4500.0,no',
      'Flat,2026-11-03,"Dinner, ""the good one""",9000.0,Alice,Bob,4500.0,yes',
    ]);
  });

  test('a broken split is skipped, not an error', () async {
    final db = FinanceDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.groups).insert(GroupsCompanion.insert(
        id: const Value('g1'), name: 'Flat', colorHex: '#ff0000'));
    await db.into(db.groupMembers).insert(GroupMembersCompanion.insert(
        id: const Value('a'), groupId: 'g1', name: 'A', deviceIdHash: 'h'));
    await db.into(db.sharedExpenses).insert(SharedExpensesCompanion.insert(
        groupId: 'g1',
        transactionId: 'gone',
        payerId: 'a',
        splitsJson: 'not json',
        totalAmount: 1));
    expect((await legacyGroupsCsv(db)).trim().split('\n'), hasLength(1));
  });
}
