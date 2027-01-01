// Who may settle or forgive, and the limits (§4.6, §5.4, D19).
import 'package:budget/database/tables.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/settle_rules.dart';
import 'package:flutter_test/flutter_test.dart';

const me = 'me', alice = 'alice', bob = 'bob', gran = 'gran';

CloudGroupMember m(String id, {String? userId}) => CloudGroupMember(
    id: id,
    groupId: 'g',
    userId: userId,
    displayName: id,
    role: 'member',
    status: 'active',
    version: 1,
    updatedAt: DateTime(2027));

ExpenseWithSplit paid(String payer, Map<String, int> owed) {
  final int total = owed.values.fold(0, (a, b) => a + b);
  return ExpenseWithSplit(
      CloudExpense(
          id: 'e$payer${owed.length}',
          groupId: 'g',
          title: 't',
          amountMinor: total,
          currency: 'RWF',
          categoryKey: 'other',
          spentAt: DateTime(2027),
          splitMethod: 'exact',
          updatedAt: DateTime(2027),
          version: 1,
          revisionsJson: '[]'),
      {payer: total},
      owed,
      const []);
}

GroupView view(List<ExpenseWithSplit> expenses,
        {String role = 'member', bool simplify = true}) =>
    GroupView(
      group: CloudGroup(
          id: 'g',
          name: 'Flat',
          currency: 'RWF',
          simplifyDebts: simplify,
          membersCanInvite: true,
          updatedAt: DateTime(2027),
          version: 1,
          myMemberId: me,
          myStatus: 'active',
          myRole: role),
      members: [
        m(me, userId: 'u-me'),
        m(alice, userId: 'u-a'),
        m(bob, userId: 'u-b'),
        m(gran),
      ],
      expenses: expenses,
      settlements: const [],
      pendingIds: const {},
    );

void main() {
  test('a member records payments they make or receive; an admin any', () {
    final v = view([
      paid(alice, {bob: 1000})
    ]);
    expect(canRecordPayment(v, bob, alice), isFalse);
    expect(canRecordPayment(v, me, alice), isTrue);
    expect(payableDebts(v), isEmpty);
    final admin = view([
      paid(alice, {bob: 1000})
    ], role: 'admin');
    expect(payableDebts(admin).single.from, bob);
  });

  test(
      'only the creditor forgives; an admin for a placeholder, not for themselves',
      () {
    final v = view([
      paid(me, {alice: 1000}),
      paid(gran, {bob: 500, me: 700}),
    ]);
    expect(canForgive(v, debtor: alice, creditor: me), isTrue);
    expect(canForgive(v, debtor: bob, creditor: gran), isFalse);
    final admin = view([
      paid(me, {alice: 1000}),
      paid(gran, {bob: 500, me: 700}),
    ], role: 'owner');
    expect(canForgive(admin, debtor: bob, creditor: gran), isTrue);
    expect(canForgive(admin, debtor: me, creditor: gran), isFalse);
    expect(forgivableDebts(admin).map((d) => (d.from, d.to)).toSet(),
        {(alice, me), (bob, gran)});
  });

  test(
      'limits: forgiveness = the direct debt; a payment may follow simplified debts',
      () {
    // alice owes me 1000; bob owes alice 1000 → simplified: bob pays me.
    final v = view([
      paid(me, {alice: 1000}),
      paid(alice, {bob: 1000}),
    ]);
    expect(maxForgiveness(v, alice, me), 1000);
    expect(maxForgiveness(v, bob, me), 0);
    expect(maxPayment(v, bob, me), 1000);
    final plain = view([
      paid(me, {alice: 1000}),
      paid(alice, {bob: 1000}),
    ], simplify: false);
    expect(maxPayment(plain, bob, me), 0);
    expect(maxPayment(plain, alice, me), 1000);
  });

  test('leaving needs a zero balance', () {
    final v = view([
      paid(me, {alice: 1000})
    ]);
    expect(canLeaveWithBalance(v, me), isFalse);
    expect(canLeaveWithBalance(v, bob), isTrue);
  });
}
