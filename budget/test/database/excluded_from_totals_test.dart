// Balance correction ("0") and Settlement are left out of spending and income
// totals but still count in the net (docs/supabase-design.md, §10.4 P2-a).
import 'package:budget/database/tables.dart';
import 'package:budget/struct/excludedFromTotals.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_sqlite.dart';

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('isExcludedFromTotals covers balance correction and Settlement only',
      () {
    expect(isExcludedFromTotals('0'), isTrue);
    expect(isExcludedFromTotals(SettlementCategory.categoryPk), isTrue);
    expect(isExcludedFromTotals('food'), isFalse);
    expect(isExcludedFromTotals(null), isFalse);
  });

  group('totals', () {
    late FinanceDatabase db;
    const walletPk = 'w1';

    setUp(() async {
      db = FinanceDatabase(NativeDatabase.memory());
      await db.into(db.wallets).insert(WalletsCompanion.insert(
          walletPk: Value(walletPk), name: 'Cash', order: 0));
      for (final (pk, income) in [
        ('food', false),
        ('salary', true),
        ('0', false),
        (SettlementCategory.categoryPk, false),
      ]) {
        await db.into(db.categories).insert(CategoriesCompanion.insert(
            categoryPk: Value(pk), name: pk, order: 0, income: Value(income)));
      }
      Future<void> add(String pk, String category, double amount) =>
          db.into(db.transactions).insert(TransactionsCompanion.insert(
                transactionPk: Value(pk),
                name: pk,
                amount: amount,
                note: '',
                categoryFk: category,
                walletFk: Value(walletPk),
                income: Value(amount > 0),
                paid: Value(true),
              ));
      await add('lunch', 'food', -5000);
      await add('pay', 'salary', 100000);
      await add('correction', '0', -1000);
      await add(
          'paid-back', SettlementCategory.categoryPk, -3000); // I paid a friend
      await add(
          'got-back', SettlementCategory.categoryPk, 2000); // a friend paid me
    });

    tearDown(() => db.close());

    Future<double?> total({bool? isIncome}) =>
        db.watchTotalOfWalletNoConversion(walletPk, isIncome: isIncome).first;

    test('spending leaves out balance correction and Settlement', () async {
      expect(await total(isIncome: false), -5000);
    });

    test('income leaves out Settlement', () async {
      expect(await total(isIncome: true), 100000);
    });

    test('the net balance includes them', () async {
      expect(await total(), -5000 + 100000 - 1000 - 3000 + 2000);
    });

    test('onlyShowIfOnlyExpenseAndIncome drops both', () async {
      final count = db.transactions.transactionPk.count();
      final query = db.selectOnly(db.transactions)
        ..addColumns([count])
        ..where(db.onlyShowIfOnlyExpenseAndIncome(db.transactions, true));
      expect(await query.map((r) => r.read(count)).getSingle(), 2);
    });

    Future<Set<String>> keptBy(List<BudgetTransactionFilters>? filters) async {
      final query = db.select(db.transactions)
        ..where((t) => db.onlyShowIfFollowsFilters(t,
            budget: null,
            budgetTransactionFilters: filters,
            memberTransactionFilters: null));
      return (await query.get()).map((t) => t.transactionPk).toSet();
    }

    test('budgets never count Settlement, even with balance correction on',
        () async {
      expect(
          await keptBy([
            BudgetTransactionFilters.includeIncome,
            BudgetTransactionFilters.includeBalanceCorrection,
          ]),
          {'lunch', 'pay', 'correction'});
    });

    test('default budget filters leave out both', () async {
      expect(
          await keptBy(
              [BudgetTransactionFilters.defaultBudgetTransactionFilters]),
          {'lunch'});
    });

    test('plain transaction lists (no budget, no filters) keep settlements',
        () async {
      expect(await keptBy(null),
          {'lunch', 'pay', 'correction', 'paid-back', 'got-back'});
    });
  });
}
