// History (§4.4): every earlier version of an expense is kept on the server.
// "Restore this version" makes it the current one again (as a new version,
// so this too can be undone).

import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/groupActivityPage.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ExpenseHistoryPage extends StatelessWidget {
  const ExpenseHistoryPage(
      {super.key, required this.groupId, required this.expenseId});
  final String groupId;
  final String expenseId;

  @override
  Widget build(BuildContext context) {
    final GroupsRepository? repo = groupsRepo;
    if (repo == null) return const SizedBox.shrink();
    return StreamBuilder<GroupView?>(
      stream: repo.watchGroup(groupId),
      builder: (context, snapshot) {
        final GroupView? v = snapshot.data;
        ExpenseWithSplit? e;
        for (final x in v?.expenses ?? const <ExpenseWithSplit>[]) {
          if (x.expense.id == expenseId) e = x;
        }
        final List<Map> revisions = e == null
            ? const []
            : ((jsonDecode(e.expense.revisionsJson) as List)
                .cast<Map>()
                .toList()
              ..sort((a, b) => ((b['version'] as int?) ?? 0)
                  .compareTo((a['version'] as int?) ?? 0)));
        return PageFramework(
          title: "cg-history".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          listWidgets: v == null || e == null
              ? const []
              : [
                  CgCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFont(
                          text: "cg-current-version"
                              .tr(namedArgs: {"n": "${e.expense.version}"}),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        TextFont(
                          text:
                              "${e.expense.title} · ${money(e.expense.amountMinor, e.expense.currency)}",
                          fontSize: 15,
                          maxLines: 2,
                          textColor: getColor(context, "textLight"),
                        ),
                      ],
                    ),
                  ),
                  if (revisions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: TextFont(
                        text: "cg-no-earlier-versions".tr(),
                        fontSize: 15,
                        textAlign: TextAlign.center,
                        textColor: getColor(context, "textLight"),
                      ),
                    ),
                  for (final r in revisions)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFont(
                                  text: "cg-version-n"
                                      .tr(namedArgs: {"n": "${r['version']}"}),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                TextFont(
                                  text: "cg-replaced-by".tr(namedArgs: {
                                    "who": actorName(
                                        v, r['replacedBy'] as String?),
                                    "when": _when(r['replacedAt']),
                                  }),
                                  fontSize: 14,
                                  maxLines: 2,
                                  textColor: getColor(context, "textLight"),
                                ),
                              ],
                            ),
                          ),
                          if (v.canWrite && r['id'] is int)
                            TextButton(
                              onPressed: () =>
                                  _restore(context, r['id'] as int),
                              child: Text("cg-restore-this-version".tr()),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 40),
                ],
        );
      },
    );
  }

  String _when(Object? raw) {
    final DateTime? t = DateTime.tryParse('$raw');
    if (t == null) return '';
    final DateTime local = t.toLocal();
    return "${shortDate(local)} ${DateFormat.jm().format(local)}";
  }

  Future<void> _restore(BuildContext context, int revisionId) async {
    final bool yes = await confirm(context,
        title: "cg-restore-version-question".tr(),
        description: "cg-restore-version-description".tr(),
        yes: "cg-restore".tr());
    if (!yes) return;
    final bool ok =
        await runLocal(() => groupsRepo!.revertExpense(expenseId, revisionId));
    if (ok && context.mounted) {
      popRoute(context);
      showMessage("cg-version-restored".tr());
    }
  }
}
