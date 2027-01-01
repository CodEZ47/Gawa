// Screen 7: Review (§9.9), shown only after itemizing or several payers.
// Per-person results in plain sentences, the exact preview of what the group
// will see (built from the same payload that will be sent), and my items that
// stay on this phone.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/addSharedExpensePage.dart';
import 'package:budget/pages/cloud_groups/expense/itemsPage.dart'
    show adjustmentLabel;
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key, required this.editor, required this.view});
  final ExpenseEditor editor;
  final GroupView view;

  /// One sentence per person (§9.9): "Alice owes you 8,000", "Your share".
  List<String> sentences(BuiltExpense b) {
    final String c = editor.currency;
    final String me = editor.myId;
    final Map<String, int> paid = {
      for (final p in b.payload.payers) p.memberId: p.paidMinor
    };
    final Map<String, int> owed = {
      for (final s in b.payload.shares) s.memberId: s.owedMinor
    };
    final String? onlyPayer = paid.length == 1 ? paid.keys.single : null;
    final List<String> out = [];
    if ((paid[me] ?? 0) > 0) {
      out.add("cg-you-paid"
          .tr(namedArgs: {"amount": money(paid[me]! + b.personalTotal, c)}));
    }
    for (final m in editor.members) {
      if (m.id == me) continue;
      final int o = owed[m.id] ?? 0;
      final int p = paid[m.id] ?? 0;
      if (onlyPayer == me && o > 0) {
        out.add("cg-person-owes-you"
            .tr(namedArgs: {"name": m.name, "amount": money(o, c)}));
      } else if (onlyPayer != null && onlyPayer != me && m.id == onlyPayer) {
        out.add(
            "cg-x-paid".tr(namedArgs: {"name": m.name, "amount": money(p, c)}));
      } else if (onlyPayer == null && p - o != 0) {
        out.add(p - o > 0
            ? "cg-person-gets-back"
                .tr(namedArgs: {"name": m.name, "amount": money(p - o, c)})
            : "cg-person-owes"
                .tr(namedArgs: {"name": m.name, "amount": money(o - p, c)}));
      }
    }
    out.add("cg-your-share".tr(namedArgs: {"amount": money(owed[me] ?? 0, c)}));
    if (onlyPayer != null && onlyPayer != me && (owed[me] ?? 0) > 0) {
      out.add("cg-you-owe-person".tr(namedArgs: {
        "name": editor.member(onlyPayer)?.name ?? '',
        "amount": money(owed[me]!, c)
      }));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final BuiltExpense? b = editor.built;
    final String c = editor.currency;
    final List<DraftLine> moving = [
      ...editor.becomingShared,
      ...editor.justMeItemsShared
          .where((l) => !editor.becomingShared.contains(l)),
    ];
    return PageFramework(
      title: "cg-review".tr(),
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
                label: "cg-save".tr(),
                disabled: b == null,
                onTap: () async {
                  if (await saveEditor(editor) && context.mounted) {
                    popRoute(context, true);
                  }
                },
              ),
            ),
          ),
        ),
      ),
      listWidgets: b == null
          ? const []
          : [
              for (final s in sentences(b))
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: TextFont(text: s, fontSize: 17, maxLines: 3),
                ),
              if (moving.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: CgCard(
                    child: TextFont(
                      text: "cg-items-now-shared".tr(namedArgs: {
                        "names": moving.map((l) => l.name).join(', ')
                      }),
                      fontSize: 15,
                      maxLines: 5,
                    ),
                  ),
                ),
              SectionTitle("cg-what-group-sees".tr()),
              CgCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(
                        child: TextFont(
                          text: b.payload.title,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          maxLines: 2,
                        ),
                      ),
                      TextFont(
                        text: money(b.payload.amountMinor, c),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ]),
                    const SizedBox(height: 6),
                    for (final SplitLine l in b.payload.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(children: [
                          Expanded(
                            child: TextFont(
                              text: l.kind == LineKind.item
                                  ? l.name
                                  : adjustmentLabel(l.kind),
                              fontSize: 15,
                              maxLines: 2,
                              textColor: getColor(context, "textLight"),
                            ),
                          ),
                          TextFont(
                            text: (l.kind == LineKind.discount ? '−' : '') +
                                money(l.amountMinor, c),
                            fontSize: 15,
                            textColor: getColor(context, "textLight"),
                          ),
                        ]),
                      ),
                  ],
                ),
              ),
              if (b.personalItems.isNotEmpty) ...[
                const SizedBox(height: 14),
                Opacity(
                  opacity: 0.75,
                  child: CgCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Icon(icon(Icons.lock_rounded, Icons.lock_outline),
                              size: 18),
                          const SizedBox(width: 8),
                          TextFont(
                            text: "cg-only-on-your-phone".tr(),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ]),
                        const SizedBox(height: 6),
                        for (final p in b.personalItems)
                          Row(children: [
                            Expanded(
                                child: TextFont(
                                    text: p.name, fontSize: 15, maxLines: 2)),
                            TextFont(
                                text: money(p.amountMinor, c), fontSize: 15),
                          ]),
                        const SizedBox(height: 4),
                        TextFont(
                          text: "cg-not-shared-with-group".tr(),
                          fontSize: 13,
                          textColor: getColor(context, "textLight"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 120),
            ],
    );
  }
}
