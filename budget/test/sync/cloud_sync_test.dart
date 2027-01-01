import 'dart:convert';

import 'package:budget/database/tables.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/outbox_service.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_gateway.dart';
import '../helpers/host_sqlite.dart';

const g1 = 'aaaaaaaa-0000-0000-0000-000000000001';
const me = 'bbbbbbbb-0000-0000-0000-000000000001';
const bob = 'bbbbbbbb-0000-0000-0000-000000000002';

Map<String, dynamic> groupJson({int version = 1}) => {
      'id': g1,
      'name': 'Flat',
      'color_hex': null,
      'currency': 'RWF',
      'simplify_debts': true,
      'members_can_invite': true,
      'archived_at': null,
      'updated_at': '2027-01-01T09:00:00Z',
      'version': version,
    };

Map<String, dynamic> member(String id, String name) => {
      'id': id,
      'group_id': g1,
      'user_id': id == me ? 'user-1' : null,
      'display_name': name,
      'role': id == me ? 'owner' : 'member',
      'status': 'active',
      'updated_at': '2027-01-01T09:00:00Z',
      'version': 1,
    };

Map<String, dynamic> expense(String id,
        {int version = 1, String title = 'Rent'}) =>
    {
      'id': id,
      'group_id': g1,
      'title': title,
      'amount_minor': 3000,
      'currency': 'RWF',
      'category_key': 'rent',
      'spent_at': '2027-01-01T08:00:00Z',
      'split_method': 'equal',
      'created_by': 'user-1',
      'deleted_at': null,
      'updated_at': '2027-01-01T09:00:00Z',
      'version': version,
      'payers': [
        {'member_id': me, 'paid_minor': 3000}
      ],
      'shares': [
        {'member_id': me, 'owed_minor': 1500, 'share_input': null},
        {'member_id': bob, 'owed_minor': 1500, 'share_input': null},
      ],
      'items': [],
      'revisions': [],
    };

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FinanceDatabase db;
  late FakeGateway gateway;
  late CloudSyncService sync;

  setUp(() {
    db = FinanceDatabase(NativeDatabase.memory());
    gateway = FakeGateway();
    sync = CloudSyncService(db, gateway, pageSize: 1);
  });
  tearDown(() async {
    await sync.stop();
    await db.close();
  });

  test('pull walks every page and keeps the first server_time as the cursor',
      () async {
    gateway.handler = (name, params) {
      if (params['p_after'] == null) {
        return {
          ...emptyPage(serverTime: '2027-01-01T10:00:00Z'),
          'memberships': [member(me, 'Me')],
          'groups': [groupJson()],
          'members': [member(me, 'Me')],
          'expenses': [expense('e1')],
          'next': {
            'members': {'updated_at': 'x', 'id': me},
            'expenses': {'updated_at': 'x', 'id': 'e1'},
          },
          'has_more': true,
        };
      }
      return {
        ...emptyPage(serverTime: '2027-01-01T10:00:05Z'),
        'memberships': [member(me, 'Me')],
        'members': [member(bob, 'Bob')],
        'expenses': [expense('e2', title: 'Water')],
      };
    };
    await sync.sync();

    final pulls = gateway.calls.where((c) => c.name == 'sync_pull').toList();
    expect(pulls, hasLength(2));
    expect(pulls[1].params['p_after'], {
      'members': {'updated_at': 'x', 'id': me},
      'expenses': {'updated_at': 'x', 'id': 'e1'}
    });
    expect(pulls[1].params['p_since'], isNull,
        reason: 'same since on every page');

    expect(
        (await db.select(db.cloudExpenses).get()).map((e) => e.title).toSet(),
        {'Rent', 'Water'});
    expect((await db.select(db.cloudGroupMembers).get()), hasLength(2));
    final groupRow = await db.select(db.cloudGroups).getSingle();
    expect(groupRow.myMemberId, me);
    expect(groupRow.myRole, 'owner');
    final state = await db.select(db.syncState).getSingle();
    expect(state.pullCursor!.toUtc(), DateTime.utc(2027, 1, 1, 10));
    expect(state.ownerUserId, 'user-1');
    expect(gateway.calls.last.name, 'realtime.activity');
  });

  test('after my own push, the pull still brings what the server added',
      () async {
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'groups': [groupJson()],
          'expenses': [expense('e1', version: 3, title: 'Mine')],
        };
    await sync.sync();
    // The outbox stamped version 4 on my copy after "Restore this version";
    // the server's version 4 has the restored title and a new revision.
    await (db.update(db.cloudExpenses)..where((t) => t.id.equals('e1')))
        .write(const CloudExpensesCompanion(version: Value(4)));
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'expenses': [
            {
              ...expense('e1', version: 4, title: 'Restored'),
              'revisions': [
                {'id': 7, 'version': 3, 'replaced_by': 'user-1'}
              ],
            }
          ],
        };
    await sync.sync();
    final row = await db.select(db.cloudExpenses).getSingle();
    expect(row.title, 'Restored');
    expect(row.revisionsJson, contains('"version":3'));
  });

  test('an older version never overwrites the cache', () async {
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'groups': [groupJson()],
          'expenses': [expense('e1', version: 3, title: 'New')],
        };
    await sync.sync();
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'expenses': [expense('e1', version: 2, title: 'Old')],
        };
    await sync.sync();
    expect((await db.select(db.cloudExpenses).getSingle()).title, 'New');
  });

  test('a pull skips an entity with an unsent change', () async {
    await sync.ensureOwner();
    await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
        id: 'e1',
        groupId: g1,
        title: 'Mine, not sent',
        amountMinor: 3000,
        currency: 'RWF',
        categoryKey: 'rent',
        spentAt: DateTime(2027),
        splitMethod: 'equal',
        updatedAt: DateTime(2027),
        version: 1));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        id: 'm1',
        op: OutboxOp.saveExpense,
        entityId: 'e1',
        payloadJson: '{}',
        status: const Value('failed'), // stays unsent, under review
        createdAt: DateTime(2027)));
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'expenses': [expense('e1', version: 5, title: 'Theirs')],
        };
    await sync.pull();
    expect((await db.select(db.cloudExpenses).getSingle()).title,
        'Mine, not sent');
  });

  test('a different account wipes the cache before syncing', () async {
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'groups': [groupJson()]
        };
    await sync.sync();
    expect(await db.select(db.cloudGroups).get(), hasLength(1));
    gateway.userId = 'user-2';
    gateway.handler = (_, __) => emptyPage();
    await sync.sync();
    expect(await db.select(db.cloudGroups).get(), isEmpty);
    expect((await db.select(db.syncState).getSingle()).ownerUserId, 'user-2');
  });

  test('a newly visible group is fetched whole', () async {
    gateway.handler = (_, __) => emptyPage();
    await sync.sync(); // sets the cursor
    gateway.handler = (name, params) => name == 'sync_pull_group'
        ? {
            ...emptyPage(),
            'groups': [groupJson()],
            'expenses': [expense('old')]
          }
        : {
            ...emptyPage(),
            'memberships': [member(me, 'Me')]
          };
    await sync.sync();
    expect(gateway.calls.any((c) => c.name == 'sync_pull_group'), isTrue);
    expect((await db.select(db.cloudExpenses).getSingle()).id, 'old');
  });

  test('a Realtime ping only triggers a pull', () async {
    gateway.handler = (_, __) => {
          ...emptyPage(),
          'groups': [groupJson()],
          'memberships': [member(me, 'Me')]
        };
    await sync.sync();
    final before = gateway.calls.where((c) => c.name == 'sync_pull').length;
    gateway.ping();
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    await sync.sync();
    expect(gateway.calls.where((c) => c.name == 'sync_pull').length,
        greaterThan(before));
  });

  group('outbox', () {
    late OutboxService outbox;
    setUp(() => outbox = sync.outbox);

    Future<List<OutboxEntry>> entries() => db.select(db.syncOutbox).get();

    test('a newer save replaces an unsent one and keeps its base version',
        () async {
      await outbox.enqueue(
          op: OutboxOp.saveExpense,
          entityId: 'e1',
          payload: {'title': 'A'},
          baseVersion: 4);
      await outbox.enqueue(
          op: OutboxOp.saveExpense,
          entityId: 'e1',
          payload: {'title': 'B'},
          baseVersion: 4);
      final list = await entries();
      expect(list, hasLength(1));
      expect(jsonDecode(list.single.payloadJson), {'title': 'B'});
      expect(list.single.baseVersion, 4);
    });

    test('created and deleted before sending: nothing is sent', () async {
      await outbox
          .enqueue(op: OutboxOp.saveExpense, entityId: 'e1', payload: {});
      await outbox.enqueue(
          op: OutboxOp.deleteExpense,
          entityId: 'e1',
          payload: {},
          baseVersion: 0);
      expect(await entries(), isEmpty);
    });

    test('ok: the entry goes, the cached version is updated', () async {
      await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
          id: 'e1',
          groupId: g1,
          title: 'Rent',
          amountMinor: 3000,
          currency: 'RWF',
          categoryKey: 'rent',
          spentAt: DateTime(2027),
          splitMethod: 'equal',
          updatedAt: DateTime(2027),
          version: 0));
      await outbox.enqueue(
          op: OutboxOp.saveExpense, entityId: 'e1', payload: {'id': 'e1'});
      gateway.handler = (_, __) => {'status': 'ok', 'version': 1};
      expect(await outbox.flush(), FlushResult.done);
      expect(await entries(), isEmpty);
      expect((await db.select(db.cloudExpenses).getSingle()).version, 1);
      final call = gateway.calls.single;
      expect(call.name, 'save_expense');
      expect(call.params.keys.toSet(),
          {'p_expense', 'p_base_version', 'p_mutation_id'});
      expect(call.params['p_base_version'], isNull);
    });

    test(
        'conflict: the server copy replaces the cache; the entry waits for review',
        () async {
      await outbox.enqueue(
          op: OutboxOp.saveExpense,
          entityId: 'e1',
          payload: {'id': 'e1'},
          baseVersion: 1);
      gateway.handler = (_, __) => {
            'status': 'conflict',
            'server': expense('e1', version: 2, title: 'Theirs')
          };
      await outbox.flush();
      expect((await entries()).single.status, 'conflict');
      expect((await db.select(db.cloudExpenses).getSingle()).title, 'Theirs');

      await outbox.reapply((await entries()).single.id);
      final retried = (await entries()).single;
      expect(retried.status, 'pending');
      expect(retried.baseVersion, 2);
    });

    test('offline: retried later with backoff; other work keeps its order',
        () async {
      await outbox
          .enqueue(op: OutboxOp.saveExpense, entityId: 'e1', payload: {});
      gateway.handler =
          (_, __) => throw const GatewayException('down', network: true);
      expect(await outbox.flush(), FlushResult.offline);
      final entry = (await entries()).single;
      expect(entry.status, 'pending');
      expect(entry.attempts, 1);
      expect(entry.nextAttemptAt, isNotNull);
      // not due yet: nothing is sent
      gateway.calls.clear();
      await outbox.flush();
      expect(gateway.calls, isEmpty);
    });

    test('back online and the user opens the app: sent now, not in 15 min',
        () async {
      await outbox
          .enqueue(op: OutboxOp.saveExpense, entityId: 'e1', payload: {});
      gateway.handler =
          (_, __) => throw const GatewayException('down', network: true);
      for (int i = 0; i < 8; i++) {
        await outbox.retryWaitingNow();
        await outbox.flush();
      }
      expect((await entries()).single.nextAttemptAt, isNotNull);
      gateway.handler = null;
      gateway.calls.clear();
      await outbox.flush();
      expect(gateway.calls, isEmpty, reason: 'the timer keeps the backoff');
      await outbox.retryWaitingNow();
      await outbox.flush();
      expect(gateway.calls.map((c) => c.name), ['save_expense']);
      expect(await entries(), isEmpty);
    });

    test('refused by the server: marked failed with a plain message', () async {
      await outbox
          .enqueue(op: OutboxOp.saveSettlement, entityId: 's1', payload: {});
      gateway.handler = (_, __) => throw const GatewayException(
          'amount exceeds what is owed',
          code: '23514');
      await outbox.flush();
      final entry = (await entries()).single;
      expect(entry.status, 'failed');
      expect(entry.lastError, isNotEmpty);
    });

    test('backoff grows from 2 s to at most 15 min', () {
      for (int i = 1; i < 20; i++) {
        final d = outbox.backoff(i);
        expect(d.inMilliseconds, greaterThanOrEqualTo(1500));
        expect(d.inMinutes, lessThanOrEqualTo(19));
      }
    });
  });

  test('discarding a refused change brings the server copy back', () async {
    await sync.ensureOwner();
    await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
        id: 'e1',
        groupId: g1,
        title: 'Mine',
        amountMinor: 3000,
        currency: 'RWF',
        categoryKey: 'rent',
        spentAt: DateTime(2027),
        splitMethod: 'equal',
        updatedAt: DateTime(2027),
        version: 1));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        id: 'm1',
        op: OutboxOp.saveExpense,
        entityId: 'e1',
        groupId: const Value(g1),
        payloadJson: '{}',
        status: const Value('failed'),
        createdAt: DateTime(2027)));
    gateway.handler = (name, _) => name == 'sync_pull_group'
        ? {
            ...emptyPage(),
            'expenses': [expense('e1', version: 1, title: 'Server')]
          }
        : emptyPage();
    await sync.discard('m1');
    expect(await db.select(db.syncOutbox).get(), isEmpty);
    expect((await db.select(db.cloudExpenses).getSingle()).title, 'Server');
  });

  test('discard offline changes nothing: the expense and my lines stay',
      () async {
    await sync.ensureOwner();
    await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
        id: 'e1',
        groupId: g1,
        title: 'Mine',
        amountMinor: 3000,
        currency: 'RWF',
        categoryKey: 'rent',
        spentAt: DateTime(2027),
        splitMethod: 'equal',
        updatedAt: DateTime(2027),
        version: 1));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        id: 'm1',
        op: OutboxOp.saveExpense,
        entityId: 'e1',
        groupId: const Value(g1),
        payloadJson: '{}',
        status: const Value('failed'),
        createdAt: DateTime(2027)));
    gateway.handler =
        (_, __) => throw const GatewayException('offline', network: true);
    await expectLater(sync.discard('m1'), throwsA(isA<GatewayException>()));
    expect((await db.select(db.syncOutbox).getSingle()).status, 'failed');
    expect((await db.select(db.cloudExpenses).getSingle()).title, 'Mine');
  });

  test('"Keep theirs" on a conflict needs no network', () async {
    await sync.ensureOwner();
    await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
        id: 'e1',
        groupId: g1,
        title: 'Theirs',
        amountMinor: 3000,
        currency: 'RWF',
        categoryKey: 'rent',
        spentAt: DateTime(2027),
        splitMethod: 'equal',
        updatedAt: DateTime(2027),
        version: 2));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        id: 'm1',
        op: OutboxOp.saveExpense,
        entityId: 'e1',
        groupId: const Value(g1),
        payloadJson: '{}',
        status: const Value('conflict'),
        createdAt: DateTime(2027)));
    gateway.handler =
        (_, __) => throw const GatewayException('offline', network: true);
    await sync.discard('m1');
    expect(await db.select(db.syncOutbox).get(), isEmpty);
    expect((await db.select(db.cloudExpenses).getSingle()).title, 'Theirs');
  });

  test('discarding a change the server never had removes it', () async {
    await sync.ensureOwner();
    await db.into(db.cloudExpenses).insert(CloudExpensesCompanion.insert(
        id: 'e9',
        groupId: g1,
        title: 'Refused new one',
        amountMinor: 3000,
        currency: 'RWF',
        categoryKey: 'rent',
        spentAt: DateTime(2027),
        splitMethod: 'equal',
        updatedAt: DateTime(2027),
        version: 0));
    await db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
        id: 'm9',
        op: OutboxOp.saveExpense,
        entityId: 'e9',
        groupId: const Value(g1),
        payloadJson: '{}',
        status: const Value('failed'),
        createdAt: DateTime(2027)));
    gateway.handler = (_, __) => emptyPage();
    await sync.discard('m9');
    expect(await db.select(db.cloudExpenses).get(), isEmpty);
  });

  test('the gateway refuses RPCs that are not on the allowlist', () {
    expect(() => gateway.rpc('delete_my_account', {}), throwsArgumentError);
  });
}
