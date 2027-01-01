// Screen 3: Items (§9.9). A sticky "left to assign" bar, one row per item
// (tap to edit, swipe to delete with Undo), + Add item, and a collapsed
// "Tax, tip & discount" row. The button reads Next once nothing is left.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/adjustmentsSheet.dart';
import 'package:budget/pages/cloud_groups/expense/expense_labels.dart';
import 'package:budget/pages/cloud_groups/expense/itemSheet.dart';
import 'package:budget/pages/cloud_groups/expense/reviewPage.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key, required this.editor, required this.view});
  final ExpenseEditor editor;
  final GroupView view;

  @override
  Widget build(BuildContext context) {
    final ExpenseEditor e = editor;
    return AnimatedBuilder(
      animation: e,
      builder: (context, _) {
        final int left = e.amountMinor - e.linesTotal;
        final EditorIssue? issue = e.issue;
        return PageFramework(
          title: "cg-items".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          staticOverlay: Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              elevation: 8,
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Button(
                    label: issue != null
                        ? issueLabel(issue, e.currency)
                        : "cg-next".tr(),
                    disabled: issue != null,
                    onTap: () async {
                      final bool? saved = await pushRoute(
                          context, ReviewPage(editor: e, view: view));
                      if (saved == true && context.mounted) {
                        popRoute(context, true);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          listWidgets: [
            _LeftBar(editor: e, left: left),
            const SizedBox(height: 8),
            for (final DraftLine l in e.items)
              _ItemRow(editor: e, view: view, line: l),
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => openItemSheet(context, editor: e, view: view),
                icon: const Icon(Icons.add_rounded),
                label: Text("cg-add-item".tr()),
              ),
            ),
            Tappable(
              borderRadius: 14,
              color: Colors.transparent,
              onTap: e.items.isEmpty
                  ? null
                  : () => openAdjustmentsSheet(context, editor: e, view: view),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Row(children: [
                    Expanded(
                      child: TextFont(
                          text: "cg-tax-tip-discount".tr(), fontSize: 16),
                    ),
                    Flexible(
                      child: TextFont(
                        text: _adjustmentSummary(e),
                        fontSize: 15,
                        maxLines: 2,
                        textAlign: TextAlign.end,
                        textColor: getColor(context, "textLight"),
                      ),
                    ),
                    Icon(
                        icon(Icons.chevron_right_rounded,
                            Icons.chevron_right_outlined),
                        color: getColor(context, "textLight")),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 120),
          ],
        );
      },
    );
  }

  String _adjustmentSummary(ExpenseEditor e) {
    final List<DraftLine> adj = e.adjustments;
    if (adj.isEmpty) return "cg-none".tr();
    return adj
        .map((l) =>
            "${adjustmentLabel(l.kind)} ${l.kind == LineKind.discount ? '−' : ''}${money(l.amountMinor, e.currency)}")
        .join(' · ');
  }
}

String adjustmentLabel(LineKind k) => "cg-adjustment-${k.name}".tr();

class _LeftBar extends StatelessWidget {
  const _LeftBar({required this.editor, required this.left});
  final ExpenseEditor editor;
  final int left;

  @override
  Widget build(BuildContext context) {
    final ExpenseEditor e = editor;
    final ColorScheme c = Theme.of(context).colorScheme;
    final String text = left > 0
        ? "cg-left-to-assign".tr(namedArgs: {"amount": money(left, e.currency)})
        : left < 0
            ? "cg-over-the-total"
                .tr(namedArgs: {"amount": money(-left, e.currency)})
            : "cg-all-assigned"
                .tr(namedArgs: {"amount": money(e.amountMinor, e.currency)});
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: left == 0 ? c.primaryContainer : c.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
              text: text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              maxLines: 2,
              textColor:
                  left == 0 ? c.onPrimaryContainer : c.onSecondaryContainer,
            ),
            if (left < 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => e.update(() => e.amountMinor = e.linesTotal),
                  child: Text("cg-update-total-to".tr(
                      namedArgs: {"amount": money(e.linesTotal, e.currency)})),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(
      {required this.editor, required this.view, required this.line});
  final ExpenseEditor editor;
  final GroupView view;
  final DraftLine line;

  @override
  Widget build(BuildContext context) {
    final ExpenseEditor e = editor;
    final bool justMe = e.isJustMe(line);
    final List<String> names = [
      for (final s in line.shares) e.member(s.memberId)?.name ?? '?'
    ];
    return Dismissible(
      key: ValueKey(line.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: Theme.of(context).colorScheme.errorContainer,
        child: Icon(Icons.delete_rounded,
            color: Theme.of(context).colorScheme.onErrorContainer),
      ),
      onDismissed: (_) {
        final int index = e.lines.indexWhere((l) => l.id == line.id);
        final DraftLine? removed = e.removeLine(line.id);
        e.refreshAdjustmentPeople();
        if (removed == null) return;
        showMessage("cg-item-removed".tr(namedArgs: {"name": removed.name}),
            description: "cg-tap-to-undo".tr(), onTap: () {
          e.insertLine(index, removed);
          e.refreshAdjustmentPeople();
        });
      },
      child: Tappable(
        borderRadius: 14,
        color: Colors.transparent,
        onTap: () => openItemSheet(context, editor: e, view: view, line: line),
        child: Semantics(
          label:
              "${line.name}, ${money(line.amountMinor, e.currency)}, ${justMe ? "cg-just-me".tr() : names.join(', ')}",
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  TextFont(text: line.name, fontSize: 16, maxLines: 2),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    TextFont(
                      text: money(line.amountMinor, e.currency),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(width: 10),
                    if (justMe) ...[
                      Icon(icon(Icons.lock_rounded, Icons.lock_outline),
                          size: 16, color: getColor(context, "textLight")),
                      const SizedBox(width: 4),
                      TextFont(
                          text: "cg-just-me".tr(),
                          fontSize: 14,
                          textColor: getColor(context, "textLight")),
                    ] else ...[
                      for (final n in names.take(3))
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 2),
                          child: MemberAvatar(n, size: 26),
                        ),
                      if (names.length > 3)
                        TextFont(
                            text: " +${names.length - 3}",
                            fontSize: 14,
                            textColor: getColor(context, "textLight")),
                    ],
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
