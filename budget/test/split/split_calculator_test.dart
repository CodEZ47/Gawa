import 'package:budget/services/money.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const a = 'aaaaaaaa-0000-0000-0000-000000000001';
const b = 'bbbbbbbb-0000-0000-0000-000000000002';
const c = 'cccccccc-0000-0000-0000-000000000003';

void main() {
  group('whole bill', () {
    test('equal: 1,000 RWF by 3 is 334 / 333 / 333', () {
      expect(
          computeWholeBillShares(SplitMethod.equal, 1000,
              [SplitParticipant(c), SplitParticipant(a), SplitParticipant(b)]),
          {a: 334, b: 333, c: 333});
    });

    test('exact must add up', () {
      expect(
          () => computeWholeBillShares(SplitMethod.exact, 1000, [
                SplitParticipant(a, exactMinor: 600),
                SplitParticipant(b, exactMinor: 300),
              ]),
          throwsA(isA<SplitException>().having(
              (e) => e.message, 'message', '100 left to assign')));
    });

    test('percent must add up to 100', () {
      expect(
          () => computeWholeBillShares(SplitMethod.percent, 1000, [
                SplitParticipant(a, shareInput: 50),
                SplitParticipant(b, shareInput: 40),
              ]),
          throwsA(isA<SplitException>()));
      expect(
          computeWholeBillShares(SplitMethod.percent, 1000, [
            SplitParticipant(a, shareInput: 33.3333),
            SplitParticipant(b, shareInput: 66.6667),
          ]),
          {a: 333, b: 667});
    });
  });

  group('itemized (design §9.8 examples)', () {
    // Example 2's shared part: 24,000 of items shared by three, tax 2,400 by
    // subtotal; I (a) paid. Server expense 26,400; my share 8,800.
    test('items then tax by subtotal', () {
      final result = computeItemizedShares([
        SplitLine(
            id: 'i1',
            kind: LineKind.item,
            split: LineSplit.equal,
            name: 'Brochettes',
            amountMinor: 24000,
            shares: [LineShare(a), LineShare(b), LineShare(c)]),
        SplitLine(
            id: 't1',
            kind: LineKind.tax,
            split: LineSplit.proportional,
            name: 'Tax',
            amountMinor: 2400,
            position: 1,
            shares: [LineShare(a), LineShare(b), LineShare(c)]),
      ], onlyPayerId: a);
      expect(result.totals, {a: 8800, b: 8800, c: 8800});
      expect(result.amountMinor, 26400);
    });

    test('a line only for the only payer is refused (D24)', () {
      expect(
          () => computeItemizedShares([
                SplitLine(
                    id: 'i1',
                    kind: LineKind.item,
                    split: LineSplit.equal,
                    name: 'Salad',
                    amountMinor: 3000,
                    shares: [LineShare(a)]),
              ], onlyPayerId: a),
          throwsA(isA<SplitException>()));
    });

    test('the same line is fine when someone else paid (it is on my tab)', () {
      final result = computeItemizedShares([
        SplitLine(
            id: 'i1',
            kind: LineKind.item,
            split: LineSplit.equal,
            name: 'Salad',
            amountMinor: 3000,
            shares: [LineShare(a)]),
      ], onlyPayerId: b);
      expect(result.totals, {a: 3000});
    });

    test('discounts are subtracted; portions and exact lines', () {
      final result = computeItemizedShares([
        SplitLine(
            id: 'i1',
            kind: LineKind.item,
            split: LineSplit.shares,
            name: 'Pizza',
            amountMinor: 1000,
            shares: [
              LineShare(a, weight: 1.5),
              LineShare(b, weight: 1),
              LineShare(c, weight: 0.5)
            ]),
        SplitLine(
            id: 's1',
            kind: LineKind.service,
            split: LineSplit.exact,
            name: 'Service',
            amountMinor: 300,
            position: 1,
            shares: [
              LineShare(a, exactMinor: 100),
              LineShare(b, exactMinor: 100),
              LineShare(c, exactMinor: 100)
            ]),
        SplitLine(
            id: 'd1',
            kind: LineKind.discount,
            split: LineSplit.proportional,
            name: 'Discount',
            amountMinor: 100,
            position: 2,
            shares: [LineShare(a), LineShare(b), LineShare(c)]),
      ]);
      // items 500/333/167; service +100 each; discount 100 by 500/333/167
      expect(result.totals, {a: 550, b: 400, c: 250});
      expect(result.amountMinor, 1200);
    });
  });

  test('adjustments split between personal and shared parts (§9.8 example 2)',
      () {
    expect(splitAdjustmentPersonalShared(3000, 6000, 24000), (600, 2400));
    // a tie gives the extra unit to the shared part
    expect(splitAdjustmentPersonalShared(1, 100, 100), (0, 1));
    expect(splitAdjustmentPersonalShared(500, 0, 100), (0, 500));
  });

  group('money', () {
    test('RWF has no minor units; half away from zero', () {
      expect(toMinor(1500.40, 'RWF'), 1500);
      expect(toMinor(1500.5, 'RWF'), 1501);
      expect(toMinor(-1500.5, 'RWF'), -1501);
      expect(toMinor(15.5, 'USD'), 1550);
      expect(toMinor(2.675, 'USD'), 268);
    });

    test('formatting', () {
      expect(formatMinor(30000, 'RWF'), '30,000 RWF');
      expect(formatMinor(1550, 'USD'), '15.50 USD');
      expect(fromMinor(1550, 'USD'), 15.5);
    });
  });
}
