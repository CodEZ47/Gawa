// Share + clearing in the personal ledger (docs/supabase-design.md §9).
import 'package:budget/database/tables.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_sqlite.dart';

const g = 'g1', me = 'm-me', alice = 'm-alice';

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FinanceDatabase db;
  late SharedLedgerService ledger;

  Future<List<Transaction>> txs() => db.select(db.transactions).get();
  Future<double> wallet() async =>
      (await txs()).fold<double>(0, (a, t) => a + t.amount);
  Future<double> spending() async => (await txs())
      .where(
          (t) => t.categoryFk != SettlementCategory.categoryPk && t.amount < 0)
      .fold<double>(0, (a, t) => a + t.amount);

  Future<void> expense(String id,
      {required int paidByMe,
      required int myShare,
      int version = 1,
      DateTime? deletedAt}) async {
    await db.into(db.cloudExpenses).insertOnConflictUpdate(
        CloudExpensesCompanion.insert(
            id: id,
            groupId: g,
            title: 'Dinner',
            amountMinor: 30000,
            currency: 'RWF',
            categoryKey: 'food',
            spentAt: DateTime(2027),
            splitMethod: 'equal',
            updatedAt: DateTime(2027),
            version: version,
            deletedAt: Value(deletedAt)));
    await (db.delete(db.cloudExpensePayers)
          ..where((t) => t.expenseId.equals(id)))
        .go();
    await (db.delete(db.cloudExpenseShares)
          ..where((t) => t.expenseId.equals(id)))
        .go();
    if (paidByMe > 0) {
      await db.into(db.cloudExpensePayers).insert(
          CloudExpensePayersCompanion.insert(
              expenseId: id, memberId: me, paidMinor: paidByMe));
    }
    await db.into(db.cloudExpenseShares).insert(
        CloudExpenseSharesCompanion.insert(
            expenseId: id, memberId: me, owedMinor: myShare));
  }

  setUp(() async {
    db = FinanceDatabase(NativeDatabase.memory());
    ledger = SharedLedgerService(db);
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: const Value('w'),
        name: 'Cash',
        order: 0,
        currency: const Value('rwf')));
    await db.into(db.categories).insert(CategoriesCompanion.insert(
        categoryPk: const Value('2'), name: 'Groceries', order: 0));
    await db.into(db.cloudGroups).insert(CloudGroupsCompanion.insert(
        id: g,
        name: 'Flat',
        currency: 'RWF',
        updatedAt: DateTime(2027),
        version: 1,
        myMemberId: const Value(me),
        myStatus: 'active',
        myRole: 'owner'));
    await db.into(db.cloudGroupMembers).insert(
        CloudGroupMembersCompanion.insert(
            id: alice,
            groupId: g,
            displayName: 'Alice',
            role: 'member',
            status: 'active',
            version: 1,
            updatedAt: DateTime(2027)));
  });
  tearDown(() => db.close());

  test('I paid 30,000, my share 10,000: wallet −30,000, spending −10,000',
      () async {
    await expense('e1', paidByMe: 30000, myShare: 10000);
    await ledger.reconcile();
    expect(await wallet(), -30000);
    expect(await spending(), -10000);
    final share = (await txs()).firstWhere((t) => t.amount == -10000);
    expect(share.categoryFk, '2', reason: 'food maps to Groceries');
  });

  test('someone else paid: wallet 0 until I pay them back', () async {
    await expense('e1', paidByMe: 0, myShare: 14000);
    await ledger.reconcile();
    expect(await wallet(), 0);
    expect(await spending(), -14000);
  });

  test(
      'an edit updates amounts but keeps my note and wallet; a delete removes them',
      () async {
    await expense('e1', paidByMe: 30000, myShare: 10000);
    await ledger.reconcile();
    final share = (await txs()).firstWhere((t) => t.amount == -10000);
    await (db.update(db.transactions)
          ..where((t) => t.transactionPk.equals(share.transactionPk)))
        .write(const TransactionsCompanion(note: Value('my note')));
    await expense('e1', paidByMe: 30000, myShare: 15000, version: 2);
    await ledger.reconcile();
    final updated =
        (await txs()).firstWhere((t) => t.transactionPk == share.transactionPk);
    expect(updated.amount, -15000);
    expect(updated.note, 'my note');

    await expense('e1',
        paidByMe: 30000, myShare: 15000, version: 3, deletedAt: DateTime(2027));
    await ledger.reconcile();
    expect(await txs(), isEmpty);
    expect(await db.select(db.sharedLedgerLinks).get(), isEmpty);
  });

  test('forgiveness moves no cash (§9.4)', () async {
    await db.into(db.cloudSettlements).insert(CloudSettlementsCompanion.insert(
        id: 's1',
        groupId: g,
        kind: 'forgiveness',
        fromMemberId: alice,
        toMemberId: me,
        amountMinor: 5000,
        currency: 'RWF',
        settledAt: DateTime(2027),
        updatedAt: DateTime(2027),
        version: 1));
    await ledger.reconcile();
    final list = await txs();
    expect(list, hasLength(2));
    expect(await wallet(), 0);
    expect(list.map((t) => t.name).toSet(), {'Forgave Alice (Flat)'});
  });

  test('"Hide from my ledger" is not recreated', () async {
    await expense('e1', paidByMe: 0, myShare: 14000);
    await ledger.reconcile();
    final share = (await txs()).firstWhere((t) => t.amount == -14000);
    await ledger.hide(share.transactionPk);
    await ledger.reconcile();
    expect((await txs()).where((t) => t.amount == -14000), isEmpty);
  });
}
