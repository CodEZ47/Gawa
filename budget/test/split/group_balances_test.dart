import 'package:budget/services/group_balances.dart';
import 'package:flutter_test/flutter_test.dart';

const a = 'aaaaaaaa-0000-0000-0000-000000000001';
const b = 'bbbbbbbb-0000-0000-0000-000000000002';
const c = 'cccccccc-0000-0000-0000-000000000003';

void main() {
  // I (a) paid 30,000 shared equally; c paid 6,000 for a and b.
  final expenses = [
    BalanceExpense(paid: {a: 30000}, owed: {a: 10000, b: 10000, c: 10000}),
    BalanceExpense(paid: {c: 6000}, owed: {a: 3000, b: 3000}),
  ];

  test('member nets add up to zero', () {
    final nets = memberNets(expenses, []);
    expect(nets, {a: 17000, b: -13000, c: -4000});
    expect(nets.values.reduce((x, y) => x + y), 0);
  });

  test('a settlement moves both nets', () {
    final nets = memberNets(
        expenses, [BalanceSettlement(from: b, to: a, amountMinor: 13000)]);
    expect(nets, {a: 4000, b: 0, c: -4000});
  });

  test('pair debts are the direct debts', () {
    expect(pairDebts(expenses, []), [
      Debt(b, a, 10000),
      Debt(b, c, 3000),
      Debt(c, a, 7000), // 10,000 − 3,000 the other way
    ]);
  });

  test('simplified: at most n − 1 transfers, ties by member id', () {
    final transfers = simplifyDebts(memberNets(expenses, []));
    expect(transfers, [Debt(b, a, 13000), Debt(c, a, 4000)]);
    expect(simplifyDebts({a: 100, b: -50, c: -50}),
        [Debt(b, a, 50), Debt(c, a, 50)]);
    expect(simplifyDebts({a: 0, b: 0}), isEmpty);
  });
}
