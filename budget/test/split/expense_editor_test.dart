// The Add expense screens' state (docs/supabase-design.md §9.9).
import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_gateway.dart';
import '../helpers/host_sqlite.dart';

const me = 'm-me', alice = 'm-alice', bob = 'm-bob';
const people = [
  EditorMember(me, 'You', isMe: true),
  EditorMember(alice, 'Alice'),
  EditorMember(bob, 'Bob'),
];

ExpenseEditor editor({int amount = 30000, String title = 'Dinner'}) =>
    ExpenseEditor(
        groupId: 'g1',
        currency: 'RWF',
        members: people,
        myId: me,
        amountMinor: amount,
        title: title);

Map<String, int> sharesOf(ExpenseEditor e) =>
    {for (final s in e.built!.payload.shares) s.memberId: s.owedMinor};

void main() {
  group('the fast path', () {
    test('paid by me, everyone, equally: Save needs nothing else', () {
      final e = editor();
      expect(e.issue, isNull);
      expect(e.needsReview, isFalse);
      expect(sharesOf(e), {me: 10000, alice: 10000, bob: 10000});
      expect(e.myNet, 20000, reason: 'You get back 20,000');
    });

    test('the button explains what is missing', () {
      expect(editor(amount: 0).issue!.kind, IssueKind.noAmount);
      expect(editor(title: '  ').issue!.kind, IssueKind.noTitle);
      final e = editor()..update(() => editor().participants.clear());
      e.update(() => e.participants.clear());
      expect(e.issue!.kind, IssueKind.nobodyIn);
    });

    test('an SMS title guard: never the note or the raw text', () {
      final e = ExpenseEditor(
          groupId: 'g1',
          currency: 'RWF',
          members: people,
          myId: me,
          amountMinor: 5000,
          title: 'Paid 5,000 to SHOP',
          localNote: 'Paid 5,000 to SHOP');
      expect(e.issue!.kind, IssueKind.titleNotAllowed);
      e.update(() => e.title = '[sms_draft] x');
      expect(e.issue!.kind, IssueKind.titleNotAllowed);
      e.update(() => e.title = 'Shop');
      expect(e.issue, isNull);
      final sms = ExpenseEditor(
          groupId: 'g1',
          currency: 'RWF',
          members: people,
          myId: me,
          amountMinor: 5000,
          title: 'You paid 5,000 RWF to SHOP',
          localNote: '[sms_draft]\nYou paid 5,000 RWF to SHOP');
      expect(sms.issue!.kind, IssueKind.titleNotAllowed,
          reason: 'the SMS body alone is still the SMS');
    });

    test('someone else paid: I owe them my share', () {
      final e = editor()..update(() {});
      e.update(() => e.payerId = alice);
      expect(e.myNet, -10000);
      expect(e.built!.payload.payers.single.memberId, alice);
    });
  });

  group('split options', () {
    test('some people', () {
      final e = editor(amount: 10000);
      e.update(() => e.participants.remove(bob));
      expect(sharesOf(e), {me: 5000, alice: 5000});
    });

    test('exact amounts: left to assign, then over', () {
      final e = editor();
      e.update(() {
        e.method = SplitMethod.exact;
        e.exact.addAll({me: 10000, alice: 5000, bob: 5000});
      });
      expect(e.issue!.kind, IssueKind.leftToAssign);
      expect(e.issue!.amountMinor, 10000);
      e.update(() => e.exact[bob] = 25000);
      expect(e.issue!.kind, IssueKind.overAssigned);
      expect(e.issue!.amountMinor, 10000);
      e.update(() => e.exact[bob] = 15000);
      expect(sharesOf(e), {me: 10000, alice: 5000, bob: 15000});
    });

    test('portions default to 1 each', () {
      final e = editor(amount: 40000);
      e.update(() {
        e.method = SplitMethod.shares;
        e.portions[me] = 2;
      });
      expect(sharesOf(e), {me: 20000, alice: 10000, bob: 10000});
      expect(e.built!.payload.shares.first.shareInput, isNotNull);
    });

    test('percent must reach 100', () {
      final e = editor(amount: 10000);
      e.update(() {
        e.method = SplitMethod.percent;
        e.percent.addAll({me: 50, alice: 25, bob: 20});
      });
      expect(e.issue!.kind, IssueKind.percentNot100);
      e.update(() => e.percent[bob] = 25);
      expect(sharesOf(e), {me: 5000, alice: 2500, bob: 2500});
    });

    test('several payers must add up to the bill', () {
      final e = editor();
      e.update(() {
        e.severalPayers = true;
        e.paid.addAll({me: 20000, alice: 5000});
      });
      expect(e.needsReview, isTrue);
      expect(e.issue!.kind, IssueKind.payersLeft);
      expect(e.issue!.amountMinor, 5000);
      e.update(() => e.paid[alice] = 10000);
      expect(e.issue, isNull);
      expect(e.myNet, 10000);
    });
  });

  group('itemized (§9.8)', () {
    ExpenseEditor bill({String payer = me, int tax = 0}) {
      final e = editor(amount: 30000 + tax);
      e.update(() => e.payerId = payer);
      e.startItemizing();
      e.putLine(DraftLine(
          id: 'i-shared',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Brochettes',
          amountMinor: 24000,
          shares: const [LineShare(me), LineShare(alice), LineShare(bob)]));
      e.putLine(DraftLine(
          id: 'i-mine',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Salad',
          amountMinor: 6000,
          shares: const [LineShare(me)],
          localCategoryFk: '2'));
      if (tax > 0) e.putLine(e.newAdjustment(LineKind.tax, tax, 'Tax'));
      return e;
    }

    test('left to assign until the items reach the total', () {
      final e = editor(amount: 32000)..startItemizing();
      expect(e.issue!.kind, IssueKind.noItems);
      e.putLine(e.newItem('Wine', 30000));
      expect(e.issue!.kind, IssueKind.itemsLeft);
      expect(e.issue!.amountMinor, 2000);
      e.putLine(e.newItem('Cake', 4000));
      expect(e.issue!.kind, IssueKind.itemsOver);
      expect(e.issue!.amountMinor, 2000);
    });

    test('a new item takes the previous item\'s people', () {
      final e = editor()..startItemizing();
      expect(e.newItem('a', 1).shares.length, 3);
      e.putLine(DraftLine(
          id: 'x',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Wine',
          amountMinor: 100,
          shares: const [LineShare(me), LineShare(alice)]));
      expect(e.newItem('b', 1).shares.map((s) => s.memberId), [me, alice]);
    });

    test('example 1: my salad stays on the phone', () {
      final e = bill();
      expect(e.issue, isNull);
      expect(e.needsReview, isTrue);
      expect(e.built!.payload.amountMinor, 24000);
      expect(e.built!.personalTotal, 6000);
      expect(e.myShare, 8000);
      expect(e.myNet, 16000);
    });

    test('example 2: tax is split between personal and shared', () {
      final e = bill(tax: 3000);
      expect(e.issue, isNull);
      expect(e.built!.payload.amountMinor, 26400);
      expect(e.built!.personalTotal, 6600);
      expect(e.built!.personalAdjustments.values.single.$2, 600);
      expect(e.myShare, 8800);
    });

    test('example 3: Alice paid, so "just me" is shared (and flagged)', () {
      final e = bill(payer: alice);
      expect(e.justMeItemsShared.map((l) => l.name), ['Salad']);
      expect(e.built!.payload.amountMinor, 30000);
      expect(e.built!.personalItems, isEmpty);
      expect(e.myShare, 14000);
      expect(e.myNet, -14000);
    });

    test('every item just mine: record it as personal instead', () {
      final e = editor(amount: 500)..startItemizing();
      e.putLine(DraftLine(
          id: 'x',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Gum',
          amountMinor: 500,
          shares: const [LineShare(me)]));
      expect(e.issue!.kind, IssueKind.allPersonal);
    });

    test('removing and putting back a line (swipe + Undo)', () {
      final e = bill();
      final removed = e.removeLine('i-mine')!;
      expect(e.issue!.kind, IssueKind.itemsLeft);
      e.insertLine(1, removed);
      expect(e.issue, isNull);
    });
  });

  group('edit: save, reopen, get the same bill back', () {
    useHostSqlite();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late FinanceDatabase db;
    late GroupsRepository repo;

    setUp(() async {
      db = FinanceDatabase(NativeDatabase.memory());
      // Signed out: the outbox just waits, the cache is left alone.
      final gateway = FakeGateway(
          userId: null,
          handler: (_, __) =>
              throw const GatewayException('offline', network: true));
      repo = GroupsRepository(db, CloudSyncService(db, gateway));
      await db.into(db.cloudGroups).insert(CloudGroupsCompanion.insert(
          id: 'g1',
          name: 'Flat',
          currency: 'RWF',
          updatedAt: DateTime(2027),
          version: 1,
          myMemberId: const Value(me),
          myStatus: 'active',
          myRole: 'owner'));
    });
    tearDown(() => db.close());

    Future<ExpenseEditor> reopen(String id) async {
      final view = (await repo.loadGroup('g1'))!;
      final saved = view.expenses.firstWhere((x) => x.expense.id == id);
      final shares = await (db.select(db.cloudExpenseShares)
            ..where((t) => t.expenseId.equals(id)))
          .get();
      return ExpenseEditor.fromSaved(
        expense: saved.expense,
        payers: saved.payers,
        shares: shares,
        items: saved.items,
        personal: await repo.personalItemsOf(id),
        members: people,
        myId: me,
      );
    }

    void expectSame(BuiltExpense a, BuiltExpense b) {
      expect(b.payload.toJson(), a.payload.toJson());
      expect(b.personalTotal, a.personalTotal);
      expect([for (final p in b.personalItems) (p.id, p.amountMinor)],
          [for (final p in a.personalItems) (p.id, p.amountMinor)]);
    }

    test('whole bill with portions', () async {
      final e = editor(amount: 40000);
      e.update(() {
        e.method = SplitMethod.shares;
        e.portions.addAll({me: 2, alice: 1, bob: 1.5});
      });
      await repo.saveExpense(e.built!);
      final again = await reopen(e.id);
      expect(again.editing, isTrue);
      expect(again.issue, isNull);
      expectSame(e.built!, again.built!);
    });

    test('itemized with a personal item, tax, tip and a discount', () async {
      final e = editor(amount: 0);
      e.startItemizing();
      e.putLine(DraftLine(
          id: 'i1',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Brochettes',
          amountMinor: 24000,
          shares: const [LineShare(me), LineShare(alice), LineShare(bob)]));
      e.putLine(DraftLine(
          id: 'i2',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Salad',
          amountMinor: 6100,
          shares: const [LineShare(me)]));
      e.putLine(e.newAdjustment(LineKind.tax, 3010, 'Tax'));
      e.putLine(e.newAdjustment(LineKind.tip, 1000, 'Tip'));
      e.putLine(e.newAdjustment(LineKind.discount, 700, 'Discount'));
      e.update(() => e.amountMinor = e.linesTotal);
      expect(e.issue, isNull);
      await repo.saveExpense(e.built!);

      final again = await reopen(e.id);
      expect(again.amountMinor, e.amountMinor);
      expect(again.issue, isNull);
      expectSame(e.built!, again.built!);
      expect(again.items.map((l) => l.amountMinor), [24000, 6100]);
    });

    test('a personal item that becomes shared is reported before saving',
        () async {
      final e = editor(amount: 30000);
      e.startItemizing();
      e.putLine(DraftLine(
          id: 'i1',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Brochettes',
          amountMinor: 24000,
          shares: const [LineShare(me), LineShare(alice), LineShare(bob)]));
      e.putLine(DraftLine(
          id: 'i2',
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Salad',
          amountMinor: 6000,
          shares: const [LineShare(me)]));
      await repo.saveExpense(e.built!);
      final again = await reopen(e.id);
      expect(again.becomingShared, isEmpty);
      again.update(() => again.payerId = alice);
      expect(again.becomingShared.map((l) => l.name), ['Salad']);
    });
  });
}
