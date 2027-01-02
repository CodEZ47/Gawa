// The old device-only groups (before Gawa groups moved to Supabase): kept
// read-only so nothing is lost, and exportable as CSV. Nothing here writes.

import 'dart:convert';

import 'package:budget/database/tables.dart';

class LegacyGroupSummary {
  const LegacyGroupSummary(this.group, this.members, this.expenses);
  final Group group;
  final List<GroupMember> members;
  final List<SharedExpense> expenses;
}

class LegacySplit {
  const LegacySplit(this.memberId, this.amount, {this.settled = false});
  final String memberId;
  final double amount;
  final bool settled;
}

List<LegacySplit> legacySplits(SharedExpense e) {
  try {
    final List<dynamic> raw = jsonDecode(e.splitsJson) as List<dynamic>;
    return [
      for (final dynamic r in raw)
        if (r is Map && r['memberId'] != null)
          LegacySplit(
              r['memberId'].toString(), (r['amount'] as num?)?.toDouble() ?? 0,
              settled: r['settled'] == true)
    ];
  } catch (_) {
    return const [];
  }
}

Future<List<LegacyGroupSummary>> loadLegacyGroups(FinanceDatabase db) async {
  final List<Group> groups = await db.select(db.groups).get();
  final List<GroupMember> members = await db.select(db.groupMembers).get();
  final List<SharedExpense> expenses = await db.select(db.sharedExpenses).get();
  return [
    for (final Group g in groups)
      LegacyGroupSummary(
        g,
        members.where((m) => m.groupId == g.id).toList(),
        expenses.where((e) => e.groupId == g.id).toList()
          ..sort((a, b) => a.dateCreated.compareTo(b.dateCreated)),
      )
  ];
}

String _csv(Object? v) {
  final String s = v?.toString() ?? '';
  if (s.contains(RegExp(r'[",\n\r]'))) return '"${s.replaceAll('"', '""')}"';
  return s;
}

/// One row per person per expense: group, date, expense, total, paid by,
/// person, their part, settled. The expense name comes from the linked
/// transaction when it still exists.
Future<String> legacyGroupsCsv(FinanceDatabase db) async {
  final List<LegacyGroupSummary> groups = await loadLegacyGroups(db);
  final Map<String, String> titles = {
    for (final t in await db.select(db.transactions).get())
      t.transactionPk: t.name
  };
  final List<String> lines = [
    'group,date,expense,total,paid_by,person,part,settled',
  ];
  for (final LegacyGroupSummary g in groups) {
    final Map<String, String> names = {for (final m in g.members) m.id: m.name};
    for (final SharedExpense e in g.expenses) {
      final String date = e.dateCreated.toIso8601String().substring(0, 10);
      final String title = titles[e.transactionId] ?? '';
      for (final LegacySplit s in legacySplits(e)) {
        lines.add([
          g.group.name,
          date,
          title,
          e.totalAmount,
          names[e.payerId] ?? '?',
          names[s.memberId] ?? '?',
          s.amount,
          s.settled ? 'yes' : 'no',
        ].map(_csv).join(','));
      }
    }
  }
  return '${lines.join('\n')}\n';
}
