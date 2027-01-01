// Sheet 2: Split (§9.9). Who's in: Everyone or Some people. How to split
// (Portions, Exact amounts, Percent) and "Itemize the bill instead" are under
// "More options".

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/expense_labels.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectChips.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// True when the user chose "Itemize the bill instead" (the caller opens
/// the Items screen).
Future<bool> openSplitSheet(BuildContext context,
    {required ExpenseEditor editor, required GroupView view}) async {
  final dynamic itemize = await openBottomSheet(
    context,
    PopupFramework(child: _SplitSheet(editor: editor, view: view)),
  );
  if (itemize == true) {
    editor.startItemizing();
    return true;
  }
  return false;
}

class _SplitSheet extends StatefulWidget {
  const _SplitSheet({required this.editor, required this.view});
  final ExpenseEditor editor;
  final GroupView view;

  @override
  State<_SplitSheet> createState() => _SplitSheetState();
}

class _SplitSheetState extends State<_SplitSheet> {
  ExpenseEditor get e => widget.editor;
  late bool some = !e.everyone;
  late bool moreOptions = e.method != SplitMethod.equal;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: e,
      builder: (context, _) {
        final EditorIssue? issue = e.issue;
        final bool splitIssue = issue != null &&
            const {
              IssueKind.nobodyIn,
              IssueKind.leftToAssign,
              IssueKind.overAssigned,
              IssueKind.percentNot100,
              IssueKind.portionsMissing,
            }.contains(issue.kind);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
                text: "cg-whos-in".tr(),
                fontSize: 22,
                fontWeight: FontWeight.bold),
            const SizedBox(height: 8),
            SelectChips<bool>(
              items: const [false, true],
              getSelected: (s) => s == some,
              onSelected: (s) {
                setState(() => some = s);
                if (!s) {
                  e.update(
                      () => e.participants = {for (final m in e.members) m.id});
                }
              },
              getLabel: (s) => s
                  ? "cg-some-people".tr()
                  : "cg-everyone-n"
                      .tr(namedArgs: {"count": "${e.members.length}"}),
              padding: EdgeInsetsDirectional.zero,
            ),
            AnimatedExpanded(
              expand: some || e.method != SplitMethod.equal,
              child: Column(children: [
                for (final m in e.members)
                  _PersonRow(editor: e, member: m, showCheck: some),
              ]),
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
                  TextFont(
                    text: "cg-how-to-split".tr(),
                    fontSize: 15,
                    textColor: getColor(context, "textLight"),
                  ),
                  SelectChips<SplitMethod>(
                    items: const [
                      SplitMethod.equal,
                      SplitMethod.shares,
                      SplitMethod.exact,
                      SplitMethod.percent,
                    ],
                    getSelected: (m) => m == e.method,
                    onSelected: (m) => e.update(() => e.method = m),
                    getLabel: (m) => switch (m) {
                      SplitMethod.shares => "cg-portions".tr(),
                      SplitMethod.exact => "cg-exact-amounts".tr(),
                      SplitMethod.percent => "cg-percent".tr(),
                      _ => "cg-equally".tr(),
                    },
                    padding: EdgeInsetsDirectional.zero,
                  ),
                  TextButton(
                    onPressed: () => popRoute(context, true),
                    child: Text("cg-itemize-instead".tr()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Button(
              label:
                  splitIssue ? issueLabel(issue, e.currency) : "cg-done".tr(),
              disabled: splitIssue,
              onTap: () => popRoute(context),
            ),
          ],
        );
      },
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow(
      {required this.editor, required this.member, required this.showCheck});
  final ExpenseEditor editor;
  final EditorMember member;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final ExpenseEditor e = editor;
    final bool inIt = e.participants.contains(member.id);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          if (showCheck)
            Checkbox(
              value: inIt,
              onChanged: (v) => e.update(() => v == true
                  ? e.participants.add(member.id)
                  : e.participants.remove(member.id)),
            ),
          MemberAvatar(member.name, me: member.isMe, size: 30),
          const SizedBox(width: 10),
          Expanded(
              child: TextFont(text: member.name, fontSize: 16, maxLines: 2)),
          if (inIt) _input(context),
        ],
      ),
    );
  }

  Widget _input(BuildContext context) {
    final ExpenseEditor e = editor;
    switch (e.method) {
      case SplitMethod.exact:
        return TextButton(
          onPressed: () async {
            final int? v = await pickAmount(context,
                currency: e.currency,
                initialMinor: e.exact[member.id] ?? 0,
                allowZero: true,
                title: member.name);
            if (v != null) e.update(() => e.exact[member.id] = v);
          },
          child: Text(money(e.exact[member.id] ?? 0, e.currency)),
        );
      case SplitMethod.shares:
        final double n = e.portions[member.id] ?? 1;
        return Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            tooltip: "cg-fewer-portions".tr(),
            onPressed: n <= 0.5
                ? null
                : () => e.update(() => e.portions[member.id] = n - 0.5),
            icon: const Icon(Icons.remove_rounded),
          ),
          Text(n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toString()),
          IconButton(
            tooltip: "cg-more-portions".tr(),
            onPressed: () => e.update(() => e.portions[member.id] = n + 0.5),
            icon: const Icon(Icons.add_rounded),
          ),
        ]);
      case SplitMethod.percent:
        return SizedBox(
          width: 80,
          child: TextFormField(
            initialValue: e.percent[member.id]?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
            ],
            textAlign: TextAlign.end,
            decoration: const InputDecoration(suffixText: '%', isDense: true),
            onChanged: (v) => e.update(() {
              final double? p = double.tryParse(v);
              if (p == null) {
                e.percent.remove(member.id);
              } else {
                e.percent[member.id] = p;
              }
            }),
          ),
        );
      default:
        final built = e.built;
        final int? owed = built?.payload.shares
            .where((s) => s.memberId == member.id)
            .firstOrNull
            ?.owedMinor;
        return TextFont(
          text: owed == null ? "" : money(owed, e.currency),
          fontSize: 15,
          textColor: getColor(context, "textLight"),
        );
    }
  }
}
