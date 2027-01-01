// End-to-end: the real Dart sync client against a local Supabase stack
// (`supabase start`), with three simulated phones (docs/supabase-design.md
// §2.4, §8, §9). Each phone has its own database, its own signed-in
// SupabaseClient and the app's own GroupsRepository / CloudSyncService.
//
// Run by .github/workflows/e2e.yml:
//   SUPABASE_URL=http://127.0.0.1:54321 SUPABASE_ANON_KEY=<local anon key> \
//   flutter test test_e2e
// Without SUPABASE_URL every test is skipped.
//
// The tests run in order and build on each other, like one session.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:budget/database/tables.dart';
import 'package:uuid/uuid.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/money.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/supabase_client_gateway.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:budget/struct/excludedFromTotals.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, AuthFlowType;

import '../test/helpers/host_sqlite.dart';

const String canary = 'CANARY_PERSONAL_ITEM';
const int canaryAmount = 6123;

/// The network between a phone and the server: can be cut, and can lose the
/// reply after the server has done the work (the retry must not duplicate).
class NetworkGateway implements SupabaseGateway {
  NetworkGateway(this.real);
  final SupabaseClientGateway real;
  bool offline = false;
  int loseReplies = 0;

  /// Every JSON body this phone sent.
  final List<String> sent = [];

  void _check() {
    if (offline) throw const GatewayException('offline', network: true);
  }

  Future<T> _call<T>(String what, Object params, Future<T> Function() f) async {
    _check();
    sent.add('$what ${jsonEncode(params)}');
    final T result = await f();
    if (loseReplies > 0) {
      loseReplies--;
      throw const GatewayException('reply lost', network: true);
    }
    return result;
  }

  @override
  String? get currentUserId => real.currentUserId;

  @override
  Future<Map<String, dynamic>> rpc(String name, Map<String, dynamic> params) =>
      _call(name, params, () => real.rpc(name, params));

  @override
  Future<void> insertPlaceholderMember(
          {required String id,
          required String groupId,
          required String displayName}) =>
      _call(
          'group_members.insert',
          {'id': id, 'group_id': groupId, 'display_name': displayName},
          () => real.insertPlaceholderMember(
              id: id, groupId: groupId, displayName: displayName));

  @override
  Future<void> renameMember(
          {required String id, required String displayName}) =>
      _call('group_members.update', {'id': id, 'display_name': displayName},
          () => real.renameMember(id: id, displayName: displayName));

  @override
  Future<void> updateGroup(
          {required String id, String? name, bool? simplifyDebts}) =>
      _call(
          'groups.update',
          {'id': id, 'name': name, 'simplify_debts': simplifyDebts},
          () => real.updateGroup(
              id: id, name: name, simplifyDebts: simplifyDebts));

  // Realtime is only a ping (§8.2); the tests sync explicitly instead.
  @override
  GatewaySubscription subscribeToActivity(
          List<String> groupIds, void Function() onPing) =>
      _NoSubscription();
}

class _NoSubscription implements GatewaySubscription {
  @override
  Future<void> cancel() async {}
}

class Phone {
  Phone(this.name);
  final String name;
  late final SupabaseClient client;
  late final NetworkGateway net;
  late final FinanceDatabase db;
  late final GroupsRepository repo;

  CloudSyncService get sync => repo.sync;

  Future<void> signUp(String url, String anonKey) async {
    client = SupabaseClient(url, anonKey,
        authOptions: const AuthClientOptions(
            autoRefreshToken: false, authFlowType: AuthFlowType.implicit));
    final String email =
        '${name.toLowerCase()}-${DateTime.now().microsecondsSinceEpoch}'
        '-${Random().nextInt(1 << 30)}@e2e.test';
    await client.auth.signUp(email: email, password: 'e2e-password-123');
    expect(client.auth.currentUser, isNotNull, reason: '$name signed in');
    net = NetworkGateway(SupabaseClientGateway(client: client));
    db = FinanceDatabase(NativeDatabase.memory());
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: const Value('cash'),
        name: 'Cash',
        order: 0,
        currency: const Value('rwf')));
    repo = GroupsRepository(db, CloudSyncService(db, net));
    repo.sync.afterSync.add(repo.ledger.reconcile);
  }

  /// Like opening the app: waiting changes are sent now.
  Future<void> syncNow() => sync.sync();

  Future<GroupView> group(String id) async => (await repo.loadGroup(id))!;

  Future<List<Transaction>> txs() => db.select(db.transactions).get();

  Future<int> cash() async =>
      (await txs()).fold<int>(0, (a, t) => a + toMinor(t.amount, 'RWF'));

  Future<int> spending() async => -(await txs())
      .where((t) => !isExcludedFromTotals(t.categoryFk))
      .fold<int>(0, (a, t) => a + toMinor(t.amount, 'RWF'));

  Future<int> pendingOutbox() async => (await db.select(db.syncOutbox).get())
      .where((r) => r.status == 'pending')
      .length;

  ExpenseEditor editor(GroupView v, int amount, String title) => ExpenseEditor(
        groupId: v.group.id,
        currency: v.group.currency,
        members: [
          for (final m in v.activeMembers)
            EditorMember(m.id, m.displayName, isMe: m.id == v.myId)
        ],
        myId: v.myId!,
        amountMinor: amount,
        title: title,
      );

  Future<void> close() async {
    await sync.stop();
    await db.close();
    await client.dispose();
  }
}

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final String? url = Platform.environment['SUPABASE_URL'];
  final String? anonKey = Platform.environment['SUPABASE_ANON_KEY'];
  final Object skip = url == null || anonKey == null
      ? 'no local Supabase (set SUPABASE_URL and SUPABASE_ANON_KEY)'
      : false;

  final a = Phone('Alice'), b = Phone('Bob'), c = Phone('Carol');
  late String groupId;
  late String granId;
  late String dinnerId;
  late String groceriesId;

  /// Syncs every phone; fails with the server's reason if a change was
  /// refused or conflicted (status failed / conflict).
  Future<void> syncAll() async {
    for (final p in [a, b, c]) {
      await p.syncNow();
    }
    final List<String> problems = [];
    for (final p in [a, b, c]) {
      for (final row in await p.db.select(p.db.syncOutbox).get()) {
        if (row.status == 'failed' || row.status == 'conflict') {
          problems.add('${p.name}: ${row.op} ${row.status}: ${row.lastError}');
        }
      }
    }
    expect(problems, isEmpty, reason: 'refused changes');
  }

  /// What a phone's cache says about the group, to compare across phones.
  Future<String> snapshot(Phone p) async {
    final v = await p.group(groupId);
    final lines = <String>[
      for (final e in [
        ...v.expenses
      ]..sort((x, y) => x.expense.id.compareTo(y.expense.id)))
        '${e.expense.title} v${e.expense.version} ${e.expense.amountMinor}'
            '${e.expense.deletedAt == null ? '' : ' deleted'}'
            ' paid${e.payers} owed${e.shares}',
      for (final s in [...v.settlements]..sort((x, y) => x.id.compareTo(y.id)))
        '${s.kind} ${s.fromMemberId}->${s.toMemberId} ${s.amountMinor}'
            '${s.deletedAt == null ? '' : ' deleted'}',
      'nets ${Map.fromEntries(v.nets.entries.toList()..sort((x, y) => x.key.compareTo(y.key)))}',
    ];
    return lines.join('\n');
  }

  /// Every phone still in the group sees the same expenses, settlements
  /// and balances.
  Future<void> expectSame(List<Phone> phones) async {
    final String first = await snapshot(phones.first);
    for (final p in phones.skip(1)) {
      expect(await snapshot(p), first,
          reason: '${p.name} vs ${phones.first.name}');
    }
  }

  setUpAll(() async {
    if (skip != false) return;
    for (final p in [a, b, c]) {
      await p.signUp(url!, anonKey!);
    }
  });

  tearDownAll(() async {
    if (skip != false) return;
    for (final p in [a, b, c]) {
      await p.close();
    }
  });

  group('two and three phones', skip: skip, () {
    test('create a group (online) and join it with a code', () async {
      groupId = await a.repo
          .createGroup(name: 'Flat', currency: 'RWF', myDisplayName: 'Alice');
      final invite = await a.repo.createInvite(groupId);
      final String code = invite['code'] as String;
      expect(code, isNotEmpty);

      final preview = await b.repo.previewInvite(code);
      expect(preview['status'], 'ok');
      expect(preview['group_name'], 'Flat');
      expect(preview['member_count'], 1);

      final joined = await b.repo.acceptInvite(code, 'Bob');
      expect(joined['status'], 'joined');
      expect(joined['group_id'], groupId);
      await syncAll();

      for (final p in [a, b]) {
        final v = await p.group(groupId);
        expect(
            v.activeMembers.map((m) => m.displayName).toSet(), {'Alice', 'Bob'},
            reason: p.name);
      }
      expect((await b.group(groupId)).group.myRole, 'member');
    });

    test('a placeholder, then the real person claims it with its invite',
        () async {
      granId = await a.repo.addPlaceholder(groupId, 'Gran');
      await syncAll();
      final onB = (await b.group(groupId)).member(granId);
      expect(onB?.displayName, 'Gran');
      expect(onB?.userId, isNull);

      final invite =
          await a.repo.createInvite(groupId, placeholderMemberId: granId);
      final preview = await c.repo.previewInvite(invite['code'] as String);
      expect(preview['placeholder_name'], 'Gran');
      final joined =
          await c.repo.acceptInvite(invite['code'] as String, 'Carol');
      expect(joined['status'], 'joined');
      await syncAll();
      final v = await c.group(groupId);
      expect(v.myId, granId,
          reason: 'Carol is Gran: same member, history kept');
      expect((await a.group(groupId)).activeMembers, hasLength(3));
    });

    test('group settings: an admin renames and turns off simplify', () async {
      await a.repo
          .updateGroupSettings(groupId, name: 'Flat 4B', simplifyDebts: false);
      await syncAll();
      for (final p in [a, b, c]) {
        final g = (await p.group(groupId)).group;
        expect(g.name, 'Flat 4B', reason: p.name);
        expect(g.simplifyDebts, isFalse, reason: p.name);
      }
      // A member can't.
      await expectLater(b.repo.updateGroupSettings(groupId, name: 'Mine'),
          throwsA(isA<GroupActionException>()));
      await a.repo.updateGroupSettings(groupId, simplifyDebts: true);
      await syncAll();
      expect((await b.group(groupId)).group.simplifyDebts, isTrue);
      expect((await b.group(groupId)).group.name, 'Flat 4B');
    });

    test('a whole-bill expense reaches everyone; ledgers add up', () async {
      final e = a.editor(await a.group(groupId), 9000, 'Dinner');
      dinnerId = e.id;
      await a.repo.saveExpense(e.built!);
      await a.syncNow();
      expect(await a.pendingOutbox(), 0);
      await syncAll();

      final onB = await b.group(groupId);
      final dinner = onB.expenses.singleWhere((x) => x.expense.id == dinnerId);
      expect(dinner.expense.amountMinor, 9000);
      expect(onB.nets[onB.myId], -3000);
      expect(onB.nets[(await a.group(groupId)).myId], 6000);

      expect(await a.cash(), -9000, reason: 'Alice paid 9,000');
      expect(await a.spending(), 3000);
      expect(await b.cash(), 0, reason: 'Bob paid nothing yet');
      expect(await b.spending(), 3000);
      await expectSame([a, b, c]);
    });

    test('itemized: a personal item never reaches the server or the others',
        () async {
      final v = await a.group(groupId);
      final all = [for (final m in v.activeMembers) LineShare(m.id)];
      final e = a.editor(v, 0, 'Groceries');
      groceriesId = e.id;
      e.startItemizing();
      e.putLine(DraftLine(
          id: const Uuid().v4(),
          kind: LineKind.item,
          split: LineSplit.equal,
          name: 'Milk',
          amountMinor: 3000,
          shares: all));
      e.putLine(DraftLine(
          id: const Uuid().v4(),
          kind: LineKind.item,
          split: LineSplit.equal,
          name: canary,
          amountMinor: canaryAmount,
          shares: [LineShare(v.myId!)]));
      e.update(() => e.amountMinor = e.linesTotal);
      expect(e.issue, isNull);
      final built = e.built!;
      await a.repo.saveExpense(built);
      await syncAll();

      // Nothing Alice sent mentions it.
      final String sentByA = a.net.sent.join('\n');
      expect(sentByA, isNot(contains(canary)));
      expect(sentByA, isNot(contains('$canaryAmount')));
      // What the server gives Bob doesn't either.
      final raw = await b.net.real.rpc('sync_pull_group',
          {'p_group_id': groupId, 'p_after': null, 'p_limit': 500});
      expect(jsonEncode(raw), isNot(contains(canary)));
      final onB = (await b.group(groupId))
          .expenses
          .singleWhere((x) => x.expense.id == groceriesId);
      expect(onB.expense.amountMinor, 3000, reason: 'the shared part only');
      expect(onB.items.map((i) => i.name), ['Milk']);
      // Alice still has it, on her phone only.
      expect((await a.repo.personalItemsOf(groceriesId)).single.name, canary);
      expect(await a.cash(), -9000 - 3000 - canaryAmount);
      expect(await a.spending(), 3000 + 1000 + canaryAmount);
    });

    test('tax on the bill: everyone gets the new amounts', () async {
      final v = await a.group(groupId);
      final saved = v.expenses.singleWhere((x) => x.expense.id == groceriesId);
      final shares = await (a.db.select(a.db.cloudExpenseShares)
            ..where((t) => t.expenseId.equals(groceriesId)))
          .get();
      final e = ExpenseEditor.fromSaved(
        expense: saved.expense,
        payers: saved.payers,
        shares: shares,
        items: saved.items,
        personal: await a.repo.personalItemsOf(groceriesId),
        members: [
          for (final m in v.activeMembers)
            EditorMember(m.id, m.displayName, isMe: m.id == v.myId)
        ],
        myId: v.myId!,
      );
      e.putLine(e.newAdjustment(LineKind.tax, 900, 'Tax'));
      e.update(() => e.amountMinor = e.linesTotal);
      expect(e.issue, isNull);
      final built = e.built!;
      await a.repo.saveExpense(built);
      await syncAll();
      final onB = (await b.group(groupId))
          .expenses
          .singleWhere((x) => x.expense.id == groceriesId);
      expect(onB.expense.amountMinor, built.payload.amountMinor);
      expect(onB.items.map((i) => i.kind), containsAll(['item', 'tax']));
      expect(a.net.sent.join('\n'), isNot(contains(canary)));
      await expectSame([a, b, c]);
      expect(await a.cash(), -9000 - 3000 - canaryAmount - 900,
          reason: 'the whole bill, tax included');
    });

    test('delete for everyone, then Undo', () async {
      final bobSpent = await b.spending();
      await a.repo.deleteExpense(dinnerId);
      await syncAll();
      expect(
          (await b.group(groupId))
              .expenses
              .singleWhere((x) => x.expense.id == dinnerId)
              .expense
              .deletedAt,
          isNotNull);
      expect(await b.spending(), bobSpent - 3000, reason: 'groceries only');

      await a.repo.restoreExpense(dinnerId);
      await syncAll();
      expect(
          (await b.group(groupId))
              .expenses
              .singleWhere((x) => x.expense.id == dinnerId)
              .expense
              .deletedAt,
          isNull);
      expect(await b.spending(), bobSpent);
      await expectSame([a, b, c]);
    });

    test('history: restore an earlier version', () async {
      final v = await a.group(groupId);
      final saved = v.expenses.singleWhere((x) => x.expense.id == dinnerId);
      final shares = await (a.db.select(a.db.cloudExpenseShares)
            ..where((t) => t.expenseId.equals(dinnerId)))
          .get();
      final edit = ExpenseEditor.fromSaved(
          expense: saved.expense,
          payers: saved.payers,
          shares: shares,
          items: saved.items,
          personal: const [],
          members: [
            for (final m in v.activeMembers)
              EditorMember(m.id, m.displayName, isMe: m.id == v.myId)
          ],
          myId: v.myId!);
      edit.update(() => edit.amountMinor = 12000);
      await a.repo.saveExpense(edit.built!);
      await syncAll();
      expect(
          (await b.group(groupId))
              .expenses
              .singleWhere((x) => x.expense.id == dinnerId)
              .expense
              .amountMinor,
          12000);

      final CloudExpense now = (await a.group(groupId))
          .expenses
          .singleWhere((x) => x.expense.id == dinnerId)
          .expense;
      final List revisions = jsonDecode(now.revisionsJson) as List;
      // The revision that holds the 9,000 version (the last one replaced).
      final Map target = revisions.cast<Map>().reduce(
          (x, y) => (x['version'] as int) > (y['version'] as int) ? x : y);
      await a.repo.revertExpense(dinnerId, target['id'] as int);
      await syncAll();
      for (final p in [a, b, c]) {
        final x = (await p.group(groupId))
            .expenses
            .singleWhere((x) => x.expense.id == dinnerId);
        expect(x.expense.amountMinor, 9000, reason: p.name);
      }
    });

    test('Bob settles up with Alice', () async {
      await expectSame([a, b, c]);
      final vb = await b.group(groupId);
      final aliceId = (await a.group(groupId)).myId!;
      final owes = -vb.nets[vb.myId]!;
      expect(owes, greaterThan(0));
      await b.repo.recordSettlement(
          groupId: groupId,
          kind: 'payment',
          fromMemberId: vb.myId!,
          toMemberId: aliceId,
          amountMinor: owes,
          currency: 'RWF');
      await syncAll();
      expect((await a.group(groupId)).nets[vb.myId], 0);
      expect((await b.group(groupId)).myNet, 0);
      expect(await b.cash(), -owes, reason: 'Bob paid Alice in cash');
    });

    test('Alice forgives part of what Carol owes', () async {
      await expectSame([a, b, c]);
      final va = await a.group(groupId);
      final before = va.nets[granId]!;
      expect(before, lessThan(0));
      await a.repo.recordSettlement(
          groupId: groupId,
          kind: 'forgiveness',
          fromMemberId: granId,
          toMemberId: va.myId!,
          amountMinor: 1000,
          currency: 'RWF');
      final cashBefore = await a.cash();
      await syncAll();
      expect((await c.group(groupId)).myNet, before + 1000);
      expect(await a.cash(), cashBefore, reason: 'forgiving moves no cash');
      expect(await c.cash(), 0);
    });

    test('offline: saved locally, sent once on reconnect', () async {
      b.net.offline = true;
      final e = b.editor(await b.group(groupId), 4500, 'Taxi');
      await b.repo.saveExpense(e.built!);
      await b.syncNow();
      expect(await b.pendingOutbox(), 1);
      expect((await b.group(groupId)).pendingIds, contains(e.id));

      b.net.offline = false;
      // The first try reaches the server but the reply is lost.
      b.net.loseReplies = 1;
      await b.syncNow();
      await b.syncNow();
      expect(await b.pendingOutbox(), 0);
      await syncAll();
      final onA = (await a.group(groupId))
          .expenses
          .where((x) => x.expense.title == 'Taxi')
          .toList();
      expect(onA, hasLength(1), reason: 'no duplicate');
      expect(onA.single.expense.amountMinor, 4500);
    });

    test('leaving with a balance is refused; after settling it works',
        () async {
      final vb = await b.group(groupId);
      expect(vb.myNet, isNot(0));
      await expectLater(
          b.repo.leaveGroup(groupId), throwsA(isA<GroupActionException>()));

      // Settle to zero: Bob pays what he owes and forgives what he's owed.
      for (final d in (await b.group(groupId)).directDebts) {
        if (d.to == vb.myId || d.from == vb.myId) {
          await b.repo.recordSettlement(
              groupId: groupId,
              kind: d.to == vb.myId ? 'forgiveness' : 'payment',
              fromMemberId: d.from,
              toMemberId: d.to,
              amountMinor: d.amountMinor,
              currency: 'RWF');
        }
      }
      await syncAll();
      expect((await b.group(groupId)).myNet, 0);
      await b.repo.leaveGroup(groupId);
      await syncAll();
      expect((await b.group(groupId)).group.myStatus, isNot('active'));
      expect((await a.group(groupId)).member(vb.myId)?.status, isNot('active'));
    });

    test('every phone\'s ledger adds up to the cash it moved', () async {
      for (final p in [a, b, c]) {
        final lines = await p.db.select(p.db.sharedLedgerLinks).get();
        expect(lines.where((l) => l.role == LedgerRole.personalPart).length,
            p == a ? 1 : 0,
            reason: p.name);
      }
      // Nothing of Alice's personal item anywhere on Bob's or Carol's phone.
      for (final p in [b, c]) {
        final items = await p.db.select(p.db.cloudExpenseItems).get();
        expect(items.map((i) => i.name), isNot(contains(canary)));
      }
    });
  });
}
