// My ledger for group money (docs/supabase-design.md §9): whatever happens in
// a group, my linked transactions add up, per wallet, to the cash I actually
// paid or received, and my spending totals show only my share plus my
// personal-only items. Forgiveness moves no cash (§9.4).
//
// The expenses go through the real save path (ExpenseEditor → repository →
// cache → SharedLedgerService.reconcile), signed out so nothing syncs.
import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/money.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:budget/struct/excludedFromTotals.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_gateway.dart';
import '../helpers/host_sqlite.dart';

const g = 'g1', me = 'm-me', bob = 'm-bob', gran = 'm-gran';
const people = [
  EditorMember(me, 'You', isMe: true),
  EditorMember(bob, 'Bob'),
  EditorMember(gran, 'Gran'),
];

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FinanceDatabase db;
  late GroupsRepository repo;

  setUp(() async {
    db = FinanceDatabase(NativeDatabase.memory());
    final gateway = FakeGateway(
        userId: null,
        handler: (_, __) =>
            throw const GatewayException('offline', network: true));
    repo = GroupsRepository(db, CloudSyncService(db, gateway));
    for (final (pk, name, order) in [
      ('cash', 'Cash', 0),
      ('bank', 'Bank', 1)
    ]) {
      await db.into(db.wallets).insert(WalletsCompanion.insert(
          walletPk: Value(pk),
          name: name,
          order: order,
          currency: const Value('rwf')));
    }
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
    for (final p in people) {
      await db.into(db.cloudGroupMembers).insert(
          CloudGroupMembersCompanion.insert(
              id: p.id,
              groupId: g,
              displayName: p.name,
              role: 'member',
              status: 'active',
              updatedAt: DateTime(2027),
              version: 1));
    }
  });
  tearDown(() => db.close());

  Future<List<Transaction>> txs() => db.select(db.transactions).get();
  int minor(double a) => toMinor(a, 'RWF');

  /// Net cash per wallet (negative: it left the wallet).
  Future<Map<String, int>> cash() async {
    final Map<String, int> out = {};
    for (final t in await txs()) {
      out[t.walletFk] = (out[t.walletFk] ?? 0) + minor(t.amount);
    }
    out.removeWhere((_, v) => v == 0);
    return out;
  }

  /// What the spending totals count: everything outside Settlement (and
  /// balance corrections), as net spending.
  Future<int> spending() async => -(await txs())
      .where((t) => !isExcludedFromTotals(t.categoryFk))
      .fold<int>(0, (a, t) => a + minor(t.amount));

  Future<List<SharedLedgerLink>> links([String? role]) async =>
      (await db.select(db.sharedLedgerLinks).get())
          .where((l) => role == null || l.role == role)
          .toList();

  Future<int> lineOf(String role) async {
    final l = (await links(role)).single;
    final t = await (db.select(db.transactions)
          ..where((x) => x.transactionPk.equals(l.transactionPk)))
        .getSingle();
    return minor(t.amount);
  }

  ExpenseEditor bill(int amount, {String title = 'Dinner'}) => ExpenseEditor(
      groupId: g,
      currency: 'RWF',
      members: people,
      myId: me,
      amountMinor: amount,
      title: title);

  int myShare(BuiltExpense b) => b.payload.shares
      .where((s) => s.memberId == me)
      .fold(0, (a, s) => a + s.owedMinor);

  /// Groceries 12,000 paid by me: milk (everyone) 3,000, beer (me + Bob)
  /// 3,000, shampoo (just me) 6,000, then 10% tax, proportional.
  ExpenseEditor itemized() {
    final e = bill(0, title: 'Groceries');
    e.startItemizing();
    e.putLine(const DraftLine(
        id: 'milk',
        kind: LineKind.item,
        split: LineSplit.equal,
        name: 'Milk',
        amountMinor: 3000,
        shares: [LineShare(me), LineShare(bob), LineShare(gran)]));
    e.putLine(const DraftLine(
        id: 'beer',
        kind: LineKind.item,
        split: LineSplit.equal,
        name: 'Beer',
        amountMinor: 3000,
        shares: [LineShare(me), LineShare(bob)]));
    e.putLine(const DraftLine(
        id: 'shampoo',
        kind: LineKind.item,
        split: LineSplit.equal,
        name: 'Shampoo',
        amountMinor: 6000,
        shares: [LineShare(me)]));
    e.putLine(e.newAdjustment(LineKind.tax, 1200, 'Tax'));
    e.update(() => e.amountMinor = e.linesTotal);
    expect(e.issue, isNull);
    return e;
  }

  Future<String> bankSms(int amountMinor) async {
    const pk = 'sms-1';
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        transactionPk: const Value(pk),
        name: 'Shop',
        amount: -amountMinor.toDouble(),
        note: '[sms_draft]\nYou paid 13,200 RWF to SHOP',
        categoryFk: '2',
        walletFk: const Value('bank'),
        dateCreated: Value(DateTime(2027, 1, 2))));
    return pk;
  }

  group('expenses', () {
    test('a dinner I paid: share -3,000 + clearing -6,000 = the 9,000 I paid',
        () async {
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      expect(await lineOf(LedgerRole.share), -3000);
      expect(await lineOf(LedgerRole.clearing), -6000);
      expect(await cash(), {'cash': -9000});
      expect(await spending(), 3000);
    });

    test('someone else paid: no cash moves, my share is spending', () async {
      final e = bill(9000)..update(() {});
      e.update(() => e.payerId = bob);
      await repo.saveExpense(e.built!);
      expect(await lineOf(LedgerRole.share), -3000);
      expect(await lineOf(LedgerRole.clearing), 3000);
      expect(await cash(), isEmpty);
      expect(await spending(), 3000);
    });

    test('I paid but am not in the split: all of it is clearing', () async {
      final e = bill(9000)..update(() {});
      e.update(() => e.participants.remove(me));
      await repo.saveExpense(e.built!);
      expect(await links(LedgerRole.share), isEmpty);
      expect(await cash(), {'cash': -9000});
      expect(await spending(), 0);
    });

    test('several payers: only what I paid leaves my wallet', () async {
      final e = bill(9000)..update(() {});
      e.update(() {
        e.severalPayers = true;
        e.paid
          ..clear()
          ..addAll({me: 4000, bob: 5000});
      });
      expect(e.issue, isNull);
      await repo.saveExpense(e.built!);
      expect(await cash(), {'cash': -4000});
      expect(await spending(), 3000);
    });

    test('itemized with a personal item and tax: cash = the whole bill',
        () async {
      final e = itemized();
      final built = e.built!;
      await repo.saveExpense(built);
      expect(built.personalTotal, greaterThan(0));
      expect(built.payload.amountMinor + built.personalTotal, 13200,
          reason: 'the group sees the shared part only');
      expect(await cash(), {'cash': -13200});
      expect(await spending(), myShare(built) + built.personalTotal);
      expect(await lineOf(LedgerRole.personalPart), -built.personalTotal);
    });

    test('edit: the lines follow the new amount', () async {
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      e.update(() => e.amountMinor = 12000);
      await repo.saveExpense(e.built!);
      expect(await cash(), {'cash': -12000});
      expect(await spending(), 4000);
      expect(await links(), hasLength(2), reason: 'no duplicate lines');
    });

    test('restore an earlier version: back to its lines', () async {
      final e = bill(9000);
      final v1 = e.built!;
      await repo.saveExpense(v1);
      e.update(() => e.amountMinor = 12000);
      await repo.saveExpense(e.built!);
      // The server answers a revert with the old content; the cache then
      // holds it again.
      await repo.saveExpense(v1);
      expect(await cash(), {'cash': -9000});
      expect(await spending(), 3000);
    });
  });

  group('"Split with group" from a transaction I already had', () {
    test('it becomes my share; the clearing joins it in the same wallet',
        () async {
      final pk = await bankSms(9000);
      final e = bill(9000);
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      final share = (await links(LedgerRole.share)).single;
      expect(share.transactionPk, pk);
      expect(share.originalAmount, -9000);
      expect(await cash(), {'bank': -9000}, reason: 'nothing in Cash');
      expect(await spending(), 3000);
      final sms = await (db.select(db.transactions)
            ..where((t) => t.transactionPk.equals(pk)))
          .getSingle();
      expect(sms.note, startsWith('[sms_draft]'), reason: 'the SMS stays');
      expect(sms.categoryFk, '2', reason: 'my own category is kept');
    });

    test('with personal items it is the personal part; cash = the bill',
        () async {
      final pk = await bankSms(13200);
      final e = itemized();
      final built = e.built!;
      await repo.saveExpense(built, linkTransactionPk: pk);
      expect((await links(LedgerRole.personalPart)).single.transactionPk, pk);
      expect(await cash(), {'bank': -13200});
      expect(await spending(), myShare(built) + built.personalTotal);
    });

    test('deleting the expense gives my transaction back; Undo relinks it',
        () async {
      final pk = await bankSms(9000);
      final e = bill(9000);
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      await repo.deleteExpense(e.id);
      final after = await txs();
      expect(after.map((t) => t.transactionPk), [pk], reason: 'never deleted');
      expect(after.single.amount, -9000);
      expect(after.single.note, startsWith('[sms_draft]'));
      expect(await spending(), 9000);

      await repo.restoreExpense(e.id);
      expect((await links(LedgerRole.share)).single.transactionPk, pk);
      expect(await cash(), {'bank': -9000});
      expect(await spending(), 3000);
      expect(await txs(), hasLength(2), reason: 'share + clearing, no more');
    });

    test('"delete my items too" still keeps my own transaction', () async {
      final pk = await bankSms(13200);
      final e = itemized();
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      await repo.deleteExpense(e.id, keepPersonalPart: false);
      final after = await txs();
      expect(after.map((t) => t.transactionPk), [pk]);
      expect(minor(after.single.amount), -13200);
    });

    test('no personal items left after an edit: it is my share again',
        () async {
      final pk = await bankSms(13200);
      final e = itemized();
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      // Shampoo is shared after all.
      final shampoo = e.lines.firstWhere((l) => l.id == 'shampoo');
      e.putLine(DraftLine(
          id: shampoo.id,
          kind: shampoo.kind,
          split: shampoo.split,
          name: shampoo.name,
          amountMinor: shampoo.amountMinor,
          shares: const [LineShare(me), LineShare(bob), LineShare(gran)]));
      e.update(() {});
      final built = e.built!;
      expect(built.personalTotal, 0);
      await repo.saveExpense(built);
      expect((await links(LedgerRole.share)).single.transactionPk, pk);
      expect(await links(LedgerRole.personalPart), isEmpty);
      expect(await cash(), {'bank': -13200});
      expect(await spending(), myShare(built));
    });

    test('a personal item added later goes into the same wallet', () async {
      final pk = await bankSms(13200);
      final e = itemized();
      // First saved all shared…
      final shampoo = e.lines.firstWhere((l) => l.id == 'shampoo');
      DraftLine withShares(List<LineShare> s) => DraftLine(
          id: shampoo.id,
          kind: shampoo.kind,
          split: shampoo.split,
          name: shampoo.name,
          amountMinor: shampoo.amountMinor,
          shares: s);
      e.putLine(withShares(const [LineShare(me), LineShare(bob)]));
      e.update(() {});
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      // …then shampoo is just me.
      e.putLine(withShares(const [LineShare(me)]));
      e.update(() {});
      final built = e.built!;
      await repo.saveExpense(built);
      expect(await cash(), {'bank': -13200});
      expect(await spending(), myShare(built) + built.personalTotal);
    });
  });

  group('a real SMS draft (unsigned, unpaid, as SmsService saves it)', () {
    Future<String> draft(int amountMinor) async {
      const pk = 'draft-1';
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          transactionPk: const Value(pk),
          name: 'Shop',
          amount: amountMinor.toDouble(),
          note: '[sms_draft]\nYou paid 9,000 RWF to SHOP',
          categoryFk: '2',
          walletFk: const Value('bank'),
          dateCreated: Value(DateTime(2027, 1, 2, 14, 30)),
          income: const Value(false),
          paid: const Value(false)));
      return pk;
    }

    Future<Transaction> tx(String pk) =>
        (db.select(db.transactions)..where((t) => t.transactionPk.equals(pk)))
            .getSingle();

    test('split as my share: signed, paid, name and date kept', () async {
      final pk = await draft(9000);
      final e = bill(9000);
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      final t = await tx(pk);
      expect(t.paid, isTrue);
      expect(minor(t.amount), -3000);
      expect(t.income, isFalse);
      expect(t.name, 'Shop', reason: 'my own field');
      expect(t.dateCreated, DateTime(2027, 1, 2, 14, 30));
      expect((await links(LedgerRole.share)).single.originalAmount, -9000);
      expect(await cash(), {'bank': -9000});
      expect(await spending(), 3000);

      await repo.deleteExpense(e.id);
      final back = await tx(pk);
      expect(minor(back.amount), -9000);
      expect(back.income, isFalse);
      expect(back.name, 'Shop');
    });

    test('split as the personal part of an itemized bill', () async {
      final pk = await draft(13200);
      final e = itemized();
      final built = e.built!;
      await repo.saveExpense(built, linkTransactionPk: pk);
      expect(await cash(), {'bank': -13200});
      expect(await spending(), myShare(built) + built.personalTotal);
      expect((await tx(pk)).income, isFalse);
    });
  });

  group('hiding', () {
    test('hiding my own transaction gives it back whole; wallet = cash',
        () async {
      final pk = await bankSms(9000);
      final e = bill(9000);
      await repo.saveExpense(e.built!, linkTransactionPk: pk);
      await repo.ledger.hide(pk);
      final all = await txs();
      expect(all.map((t) => t.transactionPk), [pk], reason: 'never deleted');
      expect(await cash(), {'bank': -9000});
      expect(all.single.note, startsWith('[sms_draft]'));
      // A later sync doesn't bring the lines back.
      await repo.ledger.reconcile();
      expect(await txs(), hasLength(1));
    });
  });

  group('the group changes the category', () {
    Future<void> recategorise(ExpenseEditor e, String key) async {
      e.update(() => e.categoryKey = key);
      await repo.saveExpense(e.built!);
    }

    Future<String> shareCategory() async {
      final l = (await links(LedgerRole.share)).single;
      return (await (db.select(db.transactions)
                ..where((x) => x.transactionPk.equals(l.transactionPk)))
              .getSingle())
          .categoryFk;
    }

    test('my share line follows it', () async {
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      final before = await shareCategory();
      await recategorise(e, 'food');
      final after = await shareCategory();
      expect(after, await repo.ledger.localCategoryFor('food'));
      expect(after, isNot(before));
    });

    test('unless I recategorised it myself', () async {
      await db.into(db.categories).insert(CategoriesCompanion.insert(
          categoryPk: const Value('mine'), name: 'Date night', order: 5));
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      final l = (await links(LedgerRole.share)).single;
      await (db.update(db.transactions)
            ..where((x) => x.transactionPk.equals(l.transactionPk)))
          .write(const TransactionsCompanion(categoryFk: Value('mine')));
      await recategorise(e, 'food');
      expect(await shareCategory(), 'mine');
    });
  });

  group('delete and undo', () {
    test('an expense I entered: its lines go, Undo brings them back', () async {
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      await repo.deleteExpense(e.id);
      expect(await cash(), isEmpty);
      expect(await spending(), 0);
      await repo.restoreExpense(e.id);
      expect(await cash(), {'cash': -9000});
      expect(await spending(), 3000);
    });

    test('keeping my items: they stay; Undo + edit makes no second copy',
        () async {
      final e = itemized();
      final built = e.built!;
      await repo.saveExpense(built);
      await repo.deleteExpense(e.id);
      expect(await cash(), {'cash': -built.personalTotal});
      expect(await spending(), built.personalTotal);

      await repo.restoreExpense(e.id);
      expect(await cash(), {'cash': -13200});
      e.update(() => e.title = 'Groceries (market)');
      await repo.saveExpense(e.built!);
      expect(await links(LedgerRole.personalPart), hasLength(1));
      expect(await cash(), {'cash': -13200});
      expect(await spending(), myShare(built) + built.personalTotal);
    });

    test('deleting my items too: nothing of the bill is left', () async {
      final e = itemized();
      await repo.saveExpense(e.built!);
      await repo.deleteExpense(e.id, keepPersonalPart: false);
      expect(await txs(), isEmpty);
    });

    test('a line I hid stays hidden after delete and Undo', () async {
      final e = bill(9000);
      await repo.saveExpense(e.built!);
      final share = (await links(LedgerRole.share)).single;
      await repo.ledger.hide(share.transactionPk);
      await repo.deleteExpense(e.id);
      await repo.restoreExpense(e.id);
      expect((await links(LedgerRole.share)).single.hiddenByUser, isTrue);
      expect(await txs(), hasLength(1), reason: 'only the clearing');
    });
  });

  group('settling up', () {
    Future<void> dinner() => repo.saveExpense(bill(9000).built!);

    test('Bob pays me back: +3,000 cash, spending unchanged', () async {
      await dinner();
      await repo.recordSettlement(
          groupId: g,
          kind: 'payment',
          fromMemberId: bob,
          toMemberId: me,
          amountMinor: 3000,
          currency: 'RWF');
      expect(await cash(), {'cash': -6000});
      expect(await spending(), 3000);
    });

    test('I pay Bob: -x cash, not spending', () async {
      final e = bill(9000)..update(() {});
      e.update(() => e.payerId = bob);
      await repo.saveExpense(e.built!);
      await repo.recordSettlement(
          groupId: g,
          kind: 'payment',
          fromMemberId: me,
          toMemberId: bob,
          amountMinor: 3000,
          currency: 'RWF');
      expect(await cash(), {'cash': -3000});
      expect(await spending(), 3000);
      final line = (await links(LedgerRole.settlement)).single;
      final t = await (db.select(db.transactions)
            ..where((x) => x.transactionPk.equals(line.transactionPk)))
          .getSingle();
      expect(t.categoryFk, SettlementCategory.categoryPk);
    });

    test('I forgive Gran: no cash moves; her part becomes my spending',
        () async {
      await dinner();
      await repo.recordSettlement(
          groupId: g,
          kind: 'forgiveness',
          fromMemberId: gran,
          toMemberId: me,
          amountMinor: 3000,
          currency: 'RWF');
      expect(await cash(), {'cash': -9000});
      expect(await spending(), 6000);
    });

    test('Bob forgives me: no cash moves; my spending goes down', () async {
      final e = bill(9000)..update(() {});
      e.update(() => e.payerId = bob);
      await repo.saveExpense(e.built!);
      await repo.recordSettlement(
          groupId: g,
          kind: 'forgiveness',
          fromMemberId: me,
          toMemberId: bob,
          amountMinor: 3000,
          currency: 'RWF');
      expect(await cash(), isEmpty);
      expect(await spending(), 0);
    });

    test('deleting a payment takes its line away', () async {
      await dinner();
      final id = await repo.recordSettlement(
          groupId: g,
          kind: 'payment',
          fromMemberId: bob,
          toMemberId: me,
          amountMinor: 3000,
          currency: 'RWF');
      await repo.deleteSettlement(id);
      expect(await cash(), {'cash': -9000});
    });
  });
}
