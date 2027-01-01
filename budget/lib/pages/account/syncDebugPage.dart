// Hidden sync test screen (long-press your name on the Account page).
// Shows the group cache and the outbox, with a few actions to test sync
// between two phones before the group screens exist. English only: it is a
// tool for testing, not part of the product.

import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/money.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/cloud_sync_service.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class SyncDebugPage extends StatefulWidget {
  const SyncDebugPage({super.key});

  @override
  State<SyncDebugPage> createState() => _SyncDebugPageState();
}

class _SyncDebugPageState extends State<SyncDebugPage> {
  GawaGroups? get groups => GawaGroups.instance;
  String log = '';
  bool busy = false;

  Future<void> run(String label, Future<String?> Function() action) async {
    setState(() => busy = true);
    try {
      final String? result = await action();
      log = '$label: ${result ?? 'ok'}';
    } catch (e) {
      log = '$label failed: $e';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<String?> ask(String title, {String initial = ''}) {
    final TextEditingController c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, c.text.trim()),
              child: const Text('OK')),
        ],
      ),
    );
  }

  Future<CloudGroup?> pickGroup(List<CloudGroup> list) async {
    if (list.isEmpty) return null;
    if (list.length == 1) return list.first;
    return showDialog<CloudGroup>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Group'),
        children: [
          for (final g in list)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(context, g),
                child: Text(g.name)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GawaGroups? g = groups;
    if (g == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Sync test')),
          body: const Center(child: Text('Groups are not started.')));
    }
    final GroupsRepository repo = g.repository;
    final CloudSyncService sync = g.sync;
    final FinanceDatabase db = repo.db;
    return Scaffold(
      appBar: AppBar(title: const Text('Sync test')),
      body: StreamBuilder<List<CloudGroup>>(
        stream: repo.watchGroups(),
        builder: (context, snapshot) {
          final List<CloudGroup> list = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ValueListenableBuilder<SyncStatus>(
                valueListenable: sync.status,
                builder: (context, status, _) =>
                    ValueListenableBuilder<DateTime?>(
                  valueListenable: sync.lastSynced,
                  builder: (context, last, _) => Text(
                      'Status: ${status.name}   Last sync: ${last == null ? 'never' : TimeOfDay.fromDateTime(last).format(context)}'),
                ),
              ),
              if (busy) const LinearProgressIndicator(),
              if (log.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SelectableText(log),
                ),
              Wrap(spacing: 8, runSpacing: 8, children: [
                FilledButton(
                    onPressed: busy
                        ? null
                        : () => run('Sync', () async {
                              await sync.sync();
                              return sync.status.value.name;
                            }),
                    child: const Text('Sync now')),
                OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            final String? name = await ask('Group name');
                            if (name == null || name.isEmpty) return;
                            final String? me = await ask('Your name in it');
                            if (me == null || me.isEmpty) return;
                            await run(
                                'Create group',
                                () => repo.createGroup(
                                    name: name,
                                    currency: 'RWF',
                                    myDisplayName: me));
                          },
                    child: const Text('Create group')),
                OutlinedButton(
                    onPressed: busy || list.isEmpty
                        ? null
                        : () async {
                            final CloudGroup? grp = await pickGroup(list);
                            if (grp == null) return;
                            await run('Invite', () async {
                              final answer = await repo.createInvite(grp.id);
                              return 'code ${answer['code']}';
                            });
                          },
                    child: const Text('Invite code')),
                OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            final String? code = await ask('Invite code');
                            if (code == null || code.isEmpty) return;
                            final String? me = await ask('Your name');
                            if (me == null || me.isEmpty) return;
                            await run('Join', () async {
                              final answer = await repo.acceptInvite(code, me);
                              return '${answer['status']}';
                            });
                          },
                    child: const Text('Join')),
                OutlinedButton(
                    onPressed: busy || list.isEmpty
                        ? null
                        : () async {
                            final CloudGroup? grp = await pickGroup(list);
                            if (grp == null) return;
                            final String? amount = await ask(
                                'Amount I paid (split equally)',
                                initial: '3000');
                            final int? value = int.tryParse(amount ?? '');
                            if (value == null || value <= 0) return;
                            await run('Expense',
                                () => _addEqualExpense(repo, grp, value));
                          },
                    child: const Text('Add expense')),
                OutlinedButton(
                    onPressed: busy || list.isEmpty
                        ? null
                        : () async {
                            final CloudGroup? grp = await pickGroup(list);
                            if (grp == null) return;
                            await run('Settle', () => _settleMine(repo, grp));
                          },
                    child: const Text('Settle my first debt')),
              ]),
              const Divider(height: 32),
              for (final CloudGroup grp in list) _GroupSummary(repo, grp),
              const Divider(height: 32),
              const Text('Outbox',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              StreamBuilder<List<OutboxEntry>>(
                stream: db.select(db.syncOutbox).watch(),
                builder: (context, snap) {
                  final entries = snap.data ?? const <OutboxEntry>[];
                  if (entries.isEmpty) return const Text('Empty');
                  return Column(children: [
                    for (final OutboxEntry e in entries)
                      ListTile(
                        dense: true,
                        title: Text('${e.op} · ${e.status}'),
                        subtitle: Text(
                            'attempts ${e.attempts}${e.lastError == null ? '' : ' · ${e.lastError}'}'),
                        trailing: e.status == 'failed' || e.status == 'conflict'
                            ? TextButton(
                                onPressed: () => run('Discard', () async {
                                      await sync.discard(e.id);
                                      return null;
                                    }),
                                child: const Text('Discard'))
                            : null,
                      ),
                  ]);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<String?> _addEqualExpense(
      GroupsRepository repo, CloudGroup grp, int whole) async {
    final GroupView? view = await repo.loadGroup(grp.id);
    final String? me = grp.myMemberId;
    if (view == null || me == null) return 'not a member';
    final int amount = toMinor(whole.toDouble(), grp.currency);
    final List<String> members = [
      for (final m in view.members)
        if (m.status == 'active') m.id
    ];
    final ExpenseDraft draft = ExpenseDraft(
      id: const Uuid().v4(),
      groupId: grp.id,
      title: 'Test ${TimeOfDay.now().format(context)}',
      currency: grp.currency,
      categoryKey: 'food',
      spentAt: DateTime.now(),
      payers: {me: amount},
      method: SplitMethod.equal,
      totalMinor: amount,
      participants: [for (final id in members) SplitParticipant(id)],
    );
    await repo.saveExpense(buildExpense(draft, myMemberId: me));
    return 'split between ${members.length}';
  }

  Future<String?> _settleMine(GroupsRepository repo, CloudGroup grp) async {
    final GroupView? view = await repo.loadGroup(grp.id);
    final String? me = grp.myMemberId;
    if (view == null || me == null) return 'not a member';
    for (final d in view.suggestions) {
      if (d.from == me) {
        await repo.recordSettlement(
            groupId: grp.id,
            kind: 'payment',
            fromMemberId: me,
            toMemberId: d.to,
            amountMinor: d.amountMinor,
            currency: grp.currency);
        return 'paid ${formatMinor(d.amountMinor, grp.currency)}';
      }
    }
    return 'I owe nothing';
  }
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary(this.repo, this.group);
  final GroupsRepository repo;
  final CloudGroup group;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<GroupView?>(
      stream: repo.watchGroup(group.id),
      builder: (context, snapshot) {
        final GroupView? v = snapshot.data;
        if (v == null) return Text(group.name);
        String name(String id) => v.member(id)?.displayName ?? '?';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${group.name} (${group.currency}) · v${group.version}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                  'Members: ${v.members.map((m) => '${m.displayName}${m.id == group.myMemberId ? ' (me)' : ''}${m.userId == null ? ' [placeholder]' : ''}').join(', ')}'),
              Text(
                  '${v.expenses.length} expenses · ${v.settlements.length} settlements · ${v.pendingIds.length} unsent'),
              for (final e in v.expenses.take(5))
                Text(
                    '  ${e.expense.title}: ${formatMinor(e.expense.amountMinor, group.currency)}${e.expense.deletedAt != null ? ' (deleted)' : ''}${e.pending ? ' ⏳' : ''}'),
              for (final d in v.suggestions)
                Text(
                    '  ${name(d.from)} owes ${name(d.to)} ${formatMinor(d.amountMinor, group.currency)}'),
            ],
          ),
        );
      },
    );
  }
}
