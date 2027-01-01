// docs/supabase-design.md §9.8, examples 1–3.
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const me = 'aaaaaaaa-0000-0000-0000-000000000001';
const alice = 'bbbbbbbb-0000-0000-0000-000000000002';
const bob = 'cccccccc-0000-0000-0000-000000000003';

ExpenseDraft bill({required String payer, int tax = 0}) => ExpenseDraft(
      id: 'e1',
      groupId: 'g1',
      title: 'Dinner at Heaven',
      currency: 'RWF',
      categoryKey: 'food',
      spentAt: DateTime(2027, 1, 1),
      payers: {payer: 30000 + tax},
      method: SplitMethod.itemized,
      lines: [
        DraftLine(
            id: 'i1',
            kind: LineKind.item,
            split: LineSplit.equal,
            name: 'Brochettes',
            amountMinor: 24000,
            shares: [LineShare(me), LineShare(alice), LineShare(bob)]),
        DraftLine(
            id: 'i2',
            kind: LineKind.item,
            split: LineSplit.equal,
            name: 'Salad',
            amountMinor: 6000,
            shares: [LineShare(me)],
            localCategoryFk: '2'),
        if (tax > 0)
          DraftLine(
              id: 't1',
              kind: LineKind.tax,
              split: LineSplit.proportional,
              name: 'Tax',
              amountMinor: tax,
              shares: [LineShare(me), LineShare(alice), LineShare(bob)]),
      ],
    );

void main() {
  test('example 1: I paid; my salad stays on my phone', () {
    final built = buildExpense(bill(payer: me), myMemberId: me);
    final json = built.payload.toJson();
    expect(json['amount_minor'], 24000);
    expect(json['payers'], [{'member_id': me, 'paid_minor': 24000}]);
    expect({for (final s in json['shares']) s['member_id']: s['owed_minor']},
        {me: 8000, alice: 8000, bob: 8000});
    expect((json['items'] as List).map((i) => i['name']), ['Brochettes']);
    expect(built.personalItems.single.name, 'Salad');
    expect(built.personalItems.single.amountMinor, 6000);
    expect(built.billTotal, 30000);
  });

  test('example 2: 10% tax split 600 personal / 2,400 shared', () {
    final built = buildExpense(bill(payer: me, tax: 3000), myMemberId: me);
    final json = built.payload.toJson();
    expect(json['amount_minor'], 26400);
    expect((json['items'] as List).last['amount_minor'], 2400);
    expect({for (final s in json['shares']) s['member_id']: s['owed_minor']},
        {me: 8800, alice: 8800, bob: 8800});
    expect(built.personalItems.single.amountMinor, 6600);
    expect(built.billTotal, 33000);
  });

  test('example 3: Alice paid, so my salad is shared (on my tab)', () {
    final built = buildExpense(bill(payer: alice), myMemberId: me);
    final json = built.payload.toJson();
    expect(json['amount_minor'], 30000);
    expect({for (final s in json['shares']) s['member_id']: s['owed_minor']},
        {me: 14000, alice: 8000, bob: 8000});
    expect(built.personalItems, isEmpty);
  });

  test('the fast path: paid by me, equally with everyone', () {
    final built = buildExpense(
        ExpenseDraft(
          id: 'e2',
          groupId: 'g1',
          title: 'Water',
          currency: 'RWF',
          categoryKey: 'utilities',
          spentAt: DateTime(2027),
          payers: {me: 1000},
          method: SplitMethod.equal,
          totalMinor: 1000,
          participants: [SplitParticipant(me), SplitParticipant(alice), SplitParticipant(bob)],
        ),
        myMemberId: me);
    expect(built.payload.toJson()['shares'], [
      {'member_id': me, 'owed_minor': 334, 'share_input': null},
      {'member_id': alice, 'owed_minor': 333, 'share_input': null},
      {'member_id': bob, 'owed_minor': 333, 'share_input': null},
    ]);
  });

  test('payers must cover the bill', () {
    expect(
        () => buildExpense(
            ExpenseDraft(
                id: 'e3',
                groupId: 'g1',
                title: 'X',
                currency: 'RWF',
                categoryKey: 'other',
                spentAt: DateTime(2027),
                payers: {me: 500},
                method: SplitMethod.equal,
                totalMinor: 1000,
                participants: [SplitParticipant(me), SplitParticipant(alice)]),
            myMemberId: me),
        throwsA(isA<SplitException>()));
  });
}
