// Sheet 6: Who paid? (§9.9). One choice per member, you first. "Several
// people paid" is under "More options".

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Future<void> openWhoPaidSheet(BuildContext context,
    {required ExpenseEditor editor, required GroupView view}) async {
  await openBottomSheet(
    context,
    PopupFramework(child: _WhoPaid(editor: editor, view: view)),
  );
}

class _WhoPaid extends StatefulWidget {
  const _WhoPaid({required this.editor, required this.view});
  final ExpenseEditor editor;
  final GroupView view;

  @override
  State<_WhoPaid> createState() => _WhoPaidState();
}

class _WhoPaidState extends State<_WhoPaid> {
  ExpenseEditor get e => widget.editor;
  late bool moreOptions = e.severalPayers;

  List<EditorMember> get ordered =>
      [...e.members]..sort((a, b) => a.isMe ? -1 : (b.isMe ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: e,
      builder: (context, _) {
        final List<dynamic> moving = e.justMeItemsShared;
        final int movingTotal =
            moving.fold(0, (a, l) => a + (l.amountMinor as int));
        final EditorIssue? issue = e.issue;
        final bool payerIssue = e.severalPayers &&
            issue != null &&
            (issue.kind == IssueKind.payersLeft ||
                issue.kind == IssueKind.payersOver);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
                text: "cg-who-paid".tr(),
                fontSize: 22,
                fontWeight: FontWeight.bold),
            const SizedBox(height: 8),
            if (!e.severalPayers)
              RadioGroup<String>(
                groupValue: e.payerId,
                onChanged: (v) {
                  if (v != null) e.update(() => e.payerId = v);
                },
                child: Column(children: [
                  for (final m in ordered)
                    RadioListTile<String>(
                      value: m.id,
                      title: Text(m.name),
                      secondary: MemberAvatar(m.name, me: m.isMe, size: 30),
                      contentPadding: EdgeInsets.zero,
                    ),
                ]),
              ),
            if (moving.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: TextFont(
                  text: "cg-just-me-will-be-shared".plural(moving.length,
                      namedArgs: {"amount": money(movingTotal, e.currency)}),
                  fontSize: 14,
                  maxLines: 4,
                  textColor: getColor(context, "textLight"),
                ),
              ),
            TextButton(
              onPressed: () => setState(() => moreOptions = !moreOptions),
              child: Text(moreOptions
                  ? "cg-fewer-options".tr()
                  : "cg-more-options".tr()),
            ),
            AnimatedExpanded(
              expand: moreOptions,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("cg-several-people-paid".tr()),
                    value: e.severalPayers,
                    onChanged: (v) => e.update(() {
                      e.severalPayers = v;
                      if (v && e.paid.isEmpty) {
                        e.paid[e.payerId] = e.amountMinor;
                      }
                    }),
                  ),
                  if (e.severalPayers)
                    for (final m in ordered)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Row(children: [
                          MemberAvatar(m.name, me: m.isMe, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                              child: TextFont(
                                  text: m.name, fontSize: 16, maxLines: 2)),
                          TextButton(
                            onPressed: () async {
                              final int? v = await pickAmount(context,
                                  currency: e.currency,
                                  initialMinor: e.paid[m.id] ?? 0,
                                  allowZero: true,
                                  title: m.name);
                              if (v != null) e.update(() => e.paid[m.id] = v);
                            },
                            child: Text(money(e.paid[m.id] ?? 0, e.currency)),
                          ),
                        ]),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Button(
              label:
                  payerIssue ? _payerLabel(issue, e.currency) : "cg-done".tr(),
              disabled: payerIssue,
              onTap: () => popRoute(context),
            ),
          ],
        );
      },
    );
  }

  String _payerLabel(EditorIssue issue, String currency) {
    final String amount = money(issue.amountMinor, currency);
    return issue.kind == IssueKind.payersLeft
        ? "cg-left-to-assign".tr(namedArgs: {"amount": amount})
        : "cg-over-the-total".tr(namedArgs: {"amount": amount});
  }
}
