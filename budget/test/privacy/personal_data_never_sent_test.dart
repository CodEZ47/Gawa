// Personal data is never sent (docs/supabase-design.md §2.4).
//
// Personal data carrying canary strings goes into an in-memory database; a
// full group cycle then runs against a recording gateway. Nothing personal may
// appear in anything sent: only allowlisted RPCs, allowlisted payload keys, no
// canary, no local ids, and no personal-only item.
import 'dart:convert';
import 'dart:io';

import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/payloads.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_gateway.dart';
import '../helpers/host_sqlite.dart';

const canaries = [
  'CANARY_PERSONAL_NAME',
  'CANARY_NOTE',
  'CANARY_SMS_BODY',
  '999,999',
  'CANARY_WALLET',
  'CANARY_BUDGET',
  'CANARY_PERSONAL_ITEM',
  'CANARY_CATEGORY',
  'sms_draft',
];

/// Just enough of the server for the cycle: it remembers what was created
/// and returns it from sync_pull.
class FakeServer {
  String groupId = 'unset';
  final String myMemberId = 'bbbbbbbb-0000-0000-0000-00000000000b';
  final Map<String, Map<String, dynamic>> members = {};
  final Map<String, Map<String, dynamic>> expenses = {};
  final Map<String, Map<String, dynamic>> settlements = {};
  bool groupExists = false;
  int version = 1;

  Map<String, dynamic> _member(String id, String name, String? userId) => {
        'id': id,
        'group_id': groupId,
        'user_id': userId,
        'display_name': name,
        'role': userId == null ? 'member' : 'owner',
        'status': 'active',
        'updated_at': '2027-01-01T09:00:00Z',
        'version': 1,
      };

  Map<String, dynamic> handle(String name, Map<String, dynamic> params) {
    switch (name) {
      case 'create_group':
        groupExists = true;
        groupId = params['p_id'];
        members[myMemberId] =
            _member(myMemberId, params['p_my_display_name'], 'user-1');
        return {
          'status': 'ok',
          'group_id': groupId,
          'member_id': myMemberId,
          'version': 1
        };
      case 'group_members.insert':
        return {};
      case 'save_expense':
        final Map<String, dynamic> e = Map.of(params['p_expense']);
        expenses[e['id']] = {
          ...e,
          'version': ++version,
          'deleted_at': null,
          'created_by': 'user-1',
          'updated_at': '2027-01-01T09:00:00Z',
          'revisions': [],
        };
        return {'status': 'ok', 'version': version};
      case 'save_settlement':
        final Map<String, dynamic> s = Map.of(params['p_settlement']);
        settlements[s['id']] = {
          ...s,
          'version': 1,
          'deleted_at': null,
          'created_by': 'user-1',
          'updated_at': '2027-01-01T09:00:00Z',
        };
        return {'status': 'ok', 'version': 1};
      case 'sync_pull':
      case 'sync_pull_group':
        return {
          ...emptyPage(),
          'memberships': groupExists ? [members[myMemberId]] : [],
          'groups': groupExists
              ? [
                  {
                    'id': groupId,
                    'name': 'Flat',
                    'color_hex': null,
                    'currency': 'RWF',
                    'simplify_debts': true,
                    'members_can_invite': true,
                    'archived_at': null,
                    'updated_at': '2027-01-01T09:00:00Z',
                    'version': 1,
                  }
                ]
              : [],
          'members': members.values.toList(),
          'expenses': expenses.values.toList(),
          'settlements': settlements.values.toList(),
        };
    }
    return {'status': 'ok'};
  }
}

void main() {
  useHostSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a full group cycle sends nothing personal', () async {
    final db = FinanceDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final server = FakeServer();
    final gateway = FakeGateway(handler: server.handle);
    final sync = CloudSyncService(db, gateway);
    final repo = GroupsRepository(db, sync);

    // ---- personal data with canaries
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: const Value('wallet-canary-pk'),
        name: 'CANARY_WALLET',
        order: 0,
        currency: const Value('rwf')));
    for (final (pk, name) in [
      ('2', 'Groceries'),
      ('cat-canary-pk', 'CANARY_CATEGORY')
    ]) {
      await db.into(db.categories).insert(CategoriesCompanion.insert(
          categoryPk: Value(pk), name: name, order: 0));
    }
    await db.into(db.budgets).insert(BudgetsCompanion.insert(
        budgetPk: const Value('budget-canary-pk'),
        name: 'CANARY_BUDGET',
        amount: 50000,
        startDate: DateTime(2027),
        endDate: DateTime(2027, 2),
        periodLength: 1,
        reoccurrence: const Value(BudgetReoccurence.monthly),
        order: 0,
        addedTransactionsOnly: const Value(false)));
    Future<void> tx(String pk, String name, String note, double amount) =>
        db.into(db.transactions).insert(TransactionsCompanion.insert(
            transactionPk: Value(pk),
            name: name,
            amount: amount,
            note: note,
            categoryFk: '2',
            walletFk: const Value('wallet-canary-pk'),
            income: const Value(false),
            paid: const Value(true)));
    await tx(
        'tx-personal-canary-pk', 'CANARY_PERSONAL_NAME', 'CANARY_NOTE', -4000);
    await tx('tx-sms-draft-canary-pk', 'MTN payment',
        '[sms_draft]\nCANARY_SMS_BODY bal 999,999 RWF', -30000);

    // ---- the cycle: sign in (fake) → group → placeholder → split the SMS draft
    await sync.sync();
    final groupId = await repo.createGroup(
        name: 'Flat', currency: 'RWF', myDisplayName: 'Me');
    final me = server.myMemberId;
    final cousin = await repo.addPlaceholder(groupId, 'Cousin');

    ExpenseDraft draft(String title) => ExpenseDraft(
          id: 'eeeeeeee-0000-0000-0000-00000000000e',
          groupId: groupId,
          title: title,
          currency: 'RWF',
          categoryKey: 'food',
          spentAt: DateTime(2027, 1, 1),
          payers: {me: 30000},
          method: SplitMethod.itemized,
          localNote: '[sms_draft]\nCANARY_SMS_BODY bal 999,999 RWF',
          lines: [
            DraftLine(
                id: 'item-shared',
                kind: LineKind.item,
                split: LineSplit.equal,
                name: 'Dinner',
                amountMinor: 23877,
                shares: [LineShare(me), LineShare(cousin)]),
            DraftLine(
                id: 'item-personal-canary',
                kind: LineKind.item,
                split: LineSplit.equal,
                name: 'CANARY_PERSONAL_ITEM',
                amountMinor: 6123,
                shares: [LineShare(me)],
                localCategoryFk: 'cat-canary-pk'),
          ],
        );
    await repo.saveExpense(
        buildExpense(draft('Dinner at Heaven'), myMemberId: me),
        linkTransactionPk: 'tx-sms-draft-canary-pk');
    await sync.sync();
    // edit
    await repo
        .saveExpense(buildExpense(draft('Dinner with Cousin'), myMemberId: me));
    // a payment and a forgiveness
    await repo.recordSettlement(
        groupId: groupId,
        kind: 'payment',
        fromMemberId: cousin,
        toMemberId: me,
        amountMinor: 5000,
        currency: 'RWF');
    await repo.recordSettlement(
        groupId: groupId,
        kind: 'forgiveness',
        fromMemberId: cousin,
        toMemberId: me,
        amountMinor: 1000,
        currency: 'RWF');
    await sync.sync(); // flush + pull
    await sync.stop();

    // ---- what was sent
    final calls = gateway.calls;
    expect(calls.where((c) => c.name == 'save_expense'), hasLength(2));
    for (final c in calls) {
      final bool allowed = kAllowedRpcs.contains(c.name) ||
          c.name == 'group_members.insert' ||
          c.name == 'realtime.activity';
      expect(allowed, isTrue, reason: 'unexpected call ${c.name}');
    }

    // payload keys are exactly the allowlist, recursively
    for (final c in calls.where((c) => c.name == 'save_expense')) {
      final Map e = c.params['p_expense'];
      expect(e.keys.toSet(), kExpensePayloadKeys.toSet());
      for (final p in e['payers'])
        expect((p as Map).keys.toSet(), kPayerKeys.toSet());
      for (final s in e['shares'])
        expect((s as Map).keys.toSet(), kShareKeys.toSet());
      for (final i in e['items']) {
        expect((i as Map).keys.toSet(), kItemKeys.toSet());
        for (final s in i['shares'])
          expect((s as Map).keys.toSet(), kItemShareKeys.toSet());
      }
      // personal-only items are never in the payload
      expect(e['amount_minor'], 30000 - 6123);
      expect((e['items'] as List).map((i) => i['id']), ['item-shared']);
    }
    for (final c in calls.where((c) => c.name == 'save_settlement')) {
      expect((c.params['p_settlement'] as Map).keys.toSet(),
          kSettlementPayloadKeys.toSet());
    }

    final String recording = jsonEncode([
      for (final c in calls) {'n': c.name, 'p': c.params}
    ]);
    for (final canary in canaries) {
      expect(recording.contains(canary), isFalse, reason: 'sent "$canary"');
    }
    for (final localId in [
      'tx-personal-canary-pk',
      'tx-sms-draft-canary-pk',
      'wallet-canary-pk',
      'budget-canary-pk',
      'cat-canary-pk',
      'item-personal-canary',
    ]) {
      expect(recording.contains(localId), isFalse,
          reason: 'sent local id $localId');
    }
    void noAmount(Object? v) {
      if (v is Map) v.values.forEach(noAmount);
      if (v is List) v.forEach(noAmount);
      expect(v == 6123, isFalse, reason: 'sent the personal-only amount');
    }

    noAmount(jsonDecode(recording));

    // ---- and my ledger (§9.1, §9.8): the SMS draft is now the personal part
    final draftTx = await (db.select(db.transactions)
          ..where((t) => t.transactionPk.equals('tx-sms-draft-canary-pk')))
        .getSingle();
    expect(draftTx.amount, -6123);
    expect(draftTx.note, contains('CANARY_SMS_BODY'),
        reason: 'the SMS stays on the phone');
    final all = await db.select(db.transactions).get();
    final walletTotal = all
        .where((t) => t.transactionPk != 'tx-personal-canary-pk')
        .fold<double>(0, (a, t) => a + t.amount);
    // −30,000 paid, +5,000 received back; forgiveness moves nothing
    expect(walletTotal, -30000 + 5000);
  });

  test('architecture: only lib/services/supabase/ talks to Supabase', () {
    final offenders = <String>[];
    final toJsonOnRows = RegExp(
        r'\b(transaction|tx|wallet|budget)\w*\.toJson\(',
        caseSensitive: false);
    for (final f
        in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final String path = f.path.replaceAll('\\', '/');
      final String source = f.readAsStringSync();
      final bool inGateway = path.startsWith('lib/services/supabase/');
      if (!inGateway && source.contains("package:supabase_flutter/"))
        offenders.add(path);
      if (inGateway && toJsonOnRows.hasMatch(source))
        offenders.add('$path (toJson on a local row)');
    }
    expect(offenders, isEmpty);
  });
}
