// Activity (§4.4 activity): what happened in the group, newest first, with
// Undo for a deleted expense.

import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expenseDetailPage.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GroupActivityPage extends StatelessWidget {
  const GroupActivityPage({super.key, required this.groupId});
  final String groupId;

  @override
  Widget build(BuildContext context) {
    final GroupsRepository? repo = groupsRepo;
    if (repo == null) return const SizedBox.shrink();
    return StreamBuilder<GroupView?>(
      stream: repo.watchGroup(groupId),
      builder: (context, groupSnap) {
        final GroupView? v = groupSnap.data;
        return PageFramework(
          title: "cg-activity".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          listWidgets: [
            if (v != null)
              StreamBuilder<List<CloudActivityEntry>>(
                stream: repo.watchActivity(groupId),
                builder: (context, snapshot) {
                  final entries = snapshot.data ?? const [];
                  if (snapshot.hasData && entries.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: TextFont(
                        text: "cg-no-activity".tr(),
                        fontSize: 16,
                        textAlign: TextAlign.center,
                        textColor: getColor(context, "textLight"),
                      ),
                    );
                  }
                  return Column(children: [
                    for (final a in entries) _ActivityRow(view: v, entry: a),
                  ]);
                },
              ),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }
}

/// The actor of an activity row is a user id; show their name in the group.
String actorName(GroupView v, String? userId) {
  if (userId == null) return "cg-someone".tr();
  for (final m in v.members) {
    if (m.userId == userId) return memberName(v, m.id);
  }
  return "cg-someone".tr();
}

/// One line in plain words for an activity entry.
String activityText(GroupView v, CloudActivityEntry a) {
  Map<String, dynamic> s;
  try {
    s = (jsonDecode(a.summaryJson) as Map).cast<String, dynamic>();
  } catch (_) {
    s = const {};
  }
  final String who = actorName(v, a.actorId);
  String amount() => s['amount_minor'] is int
      ? money(s['amount_minor'] as int, '${s['currency'] ?? v.group.currency}')
      : '';
  final Map<String, String> args = {
    "who": who,
    "title": '${s['title'] ?? ''}',
    "amount": amount(),
    "member": '${s['member'] ?? ''}',
    "from": '${s['from'] ?? ''}',
    "to": '${s['to'] ?? ''}',
    "role": '${s['role'] ?? ''}',
  };
  final String key = "cg-activity-${a.kind.replaceAll('.', '-')}";
  final String text = key.tr(namedArgs: args);
  final String line =
      text == key ? "cg-activity-other".tr(namedArgs: {"who": who}) : text;
  if (a.kind == 'settlement.forgiven' && s['on_behalf_of'] != null) {
    return "$line ${"cg-on-behalf-of".tr(namedArgs: {
          "name": '${s['on_behalf_of']}'
        })}";
  }
  return line;
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.view, required this.entry});
  final GroupView view;
  final CloudActivityEntry entry;

  ExpenseWithSplit? get expense {
    if (!entry.kind.startsWith('expense.')) return null;
    for (final e in view.expenses) {
      if (e.expense.id == entry.entityId) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseWithSplit? e = expense;
    final bool canUndoDelete = view.canWrite &&
        entry.kind == 'expense.deleted' &&
        e != null &&
        e.expense.deletedAt != null;
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: e == null
          ? null
          : () => pushRoute(
              context,
              ExpenseDetailPage(
                  groupId: view.group.id, expenseId: e.expense.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(_iconFor(entry.kind),
                  size: 20, color: getColor(context, "textLight")),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFont(
                    text: activityText(view, entry),
                    fontSize: 15,
                    maxLines: 4,
                  ),
                  TextFont(
                    text:
                        "${shortDate(entry.createdAt.toLocal())} · ${DateFormat.jm().format(entry.createdAt.toLocal())}",
                    fontSize: 13,
                    textColor: getColor(context, "textLight"),
                  ),
                ],
              ),
            ),
            if (canUndoDelete)
              TextButton(
                onPressed: () =>
                    runLocal(() => groupsRepo!.restoreExpense(e.expense.id)),
                child: Text("cg-undo".tr()),
              ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(String kind) {
  if (kind.startsWith('expense.deleted')) {
    return icon(Icons.delete_rounded, Icons.delete_outline);
  }
  if (kind.startsWith('expense.')) {
    return icon(Icons.receipt_long_rounded, Icons.receipt_long_outlined);
  }
  if (kind == 'settlement.forgiven') {
    return icon(
        Icons.volunteer_activism_rounded, Icons.volunteer_activism_outlined);
  }
  if (kind.startsWith('settlement.')) {
    return icon(Icons.payments_rounded, Icons.payments_outlined);
  }
  if (kind.startsWith('member.')) {
    return icon(Icons.person_rounded, Icons.person_outline);
  }
  return icon(Icons.groups_rounded, Icons.groups_outlined);
}
