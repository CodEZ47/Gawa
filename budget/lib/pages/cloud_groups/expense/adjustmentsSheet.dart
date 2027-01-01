// Sheet 5: Tax, tip & discount (§9.9). Add a line by type, enter an amount
// or a percent of the items, split by what each person had (default). "Same
// amount for each person" and "Choose who" are under "More options". A live
// preview shows what each person adds.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/itemsPage.dart'
    show adjustmentLabel;
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> openAdjustmentsSheet(BuildContext context,
    {required ExpenseEditor editor, required GroupView view}) async {
  await openBottomSheet(
    context,
    PopupFramework(child: _Adjustments(editor: editor)),
  );
}

/// What each person adds through tax, tip, service and discount (the
/// adjustment lines only), for the live preview. Null if the lines can't be
/// split yet.
Map<String, int>? adjustmentPreview(ExpenseEditor e) {
  try {
    final List<SplitLine> lines = [
      for (final (int i, DraftLine l) in e.lines.indexed)
        SplitLine(
            id: l.id,
            kind: l.kind,
            split: l.split,
            name: l.name.isEmpty ? 'x' : l.name,
            amountMinor: l.amountMinor,
            shares: l.shares,
            position: i),
    ];
    final ItemizedResult r = computeItemizedShares(lines);
    final Map<String, int> out = {};
    for (final DraftLine l in e.adjustments) {
      final int sign = l.kind == LineKind.discount ? -1 : 1;
      r.lineOwed[l.id]?.forEach((id, v) => out[id] = (out[id] ?? 0) + sign * v);
    }
    return out;
  } on SplitException {
    return null;
  }
}

class _Adjustments extends StatefulWidget {
  const _Adjustments({required this.editor});
  final ExpenseEditor editor;

  @override
  State<_Adjustments> createState() => _AdjustmentsState();
}

class _AdjustmentsState extends State<_Adjustments> {
  ExpenseEditor get e => widget.editor;

  /// Lines entered as a percent of the items: line id → percent.
  final Map<String, double> percentOf = {};
  final Set<String> moreOptions = {};

  void add(LineKind kind) {
    e.putLine(e.newAdjustment(kind, 0, adjustmentLabel(kind)));
  }

  int fromPercent(double p) => (e.itemsTotal * p / 100).round();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: e,
      builder: (context, _) {
        final Map<String, int>? preview = adjustmentPreview(e);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
              text: "cg-tax-tip-discount".tr(),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final k in const [
                LineKind.tax,
                LineKind.tip,
                LineKind.service,
                LineKind.discount
              ])
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: Text(adjustmentLabel(k)),
                  onPressed: () => add(k),
                ),
            ]),
            for (final DraftLine l in e.adjustments) _line(context, l),
            if (e.adjustments.isNotEmpty &&
                preview != null &&
                preview.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Semantics(
                  liveRegion: true,
                  child: TextFont(
                    text: [
                      for (final m in e.members)
                        if ((preview[m.id] ?? 0) != 0)
                          "${m.name} ${(preview[m.id]! > 0) ? '+' : '−'}${money(preview[m.id]!.abs(), e.currency)}"
                    ].join(' · '),
                    fontSize: 15,
                    maxLines: 4,
                    textColor: getColor(context, "textLight"),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Button(label: "cg-done".tr(), onTap: () => popRoute(context)),
          ],
        );
      },
    );
  }

  Widget _line(BuildContext context, DraftLine l) {
    final bool usesPercent = percentOf.containsKey(l.id);
    final bool proportional = l.split == LineSplit.proportional;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: CgCard(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: TextFont(
                    text: adjustmentLabel(l.kind),
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
              SegmentedButton<bool>(
                segments: [
                  const ButtonSegment(value: true, label: Text('%')),
                  ButtonSegment(value: false, label: Text(e.currency)),
                ],
                selected: {usesPercent},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  if (s.first) {
                    percentOf[l.id] = e.itemsTotal == 0
                        ? 0
                        : (l.amountMinor * 100 / e.itemsTotal);
                  } else {
                    percentOf.remove(l.id);
                  }
                }),
              ),
              IconButton(
                tooltip: "cg-remove".tr(),
                onPressed: () {
                  percentOf.remove(l.id);
                  e.removeLine(l.id);
                },
                icon: const Icon(Icons.close_rounded),
              ),
            ]),
            if (usesPercent)
              TextFormField(
                initialValue: percentOf[l.id]!.toStringAsFixed(
                    percentOf[l.id]! == percentOf[l.id]!.roundToDouble()
                        ? 0
                        : 2),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ],
                decoration: InputDecoration(
                  suffixText: "% · ${money(l.amountMinor, e.currency)}",
                  isDense: true,
                ),
                onChanged: (v) {
                  final double p = double.tryParse(v) ?? 0;
                  percentOf[l.id] = p;
                  e.putLine(l.copyWith(amountMinor: fromPercent(p)));
                },
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () async {
                    final int? v = await pickAmount(context,
                        currency: e.currency,
                        initialMinor: l.amountMinor,
                        title: adjustmentLabel(l.kind));
                    if (v != null) e.putLine(l.copyWith(amountMinor: v));
                  },
                  child: Text(money(l.amountMinor, e.currency),
                      style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: proportional,
              title: Text("cg-split-by-what-each-had".tr()),
              onChanged: (v) {
                if (v == true) {
                  e.putLine(l.copyWith(split: LineSplit.proportional));
                  e.refreshAdjustmentPeople();
                } else {
                  setState(() => moreOptions.add(l.id));
                  e.putLine(l.copyWith(split: LineSplit.equal));
                }
              },
            ),
            TextButton(
              onPressed: () => setState(() => moreOptions.contains(l.id)
                  ? moreOptions.remove(l.id)
                  : moreOptions.add(l.id)),
              child: Text(moreOptions.contains(l.id)
                  ? "cg-fewer-options".tr()
                  : "cg-more-options".tr()),
            ),
            AnimatedExpanded(
              expand: moreOptions.contains(l.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: !proportional,
                    title: Text("cg-same-amount-each".tr()),
                    onChanged: (v) => e.putLine(l.copyWith(
                        split: v == true
                            ? LineSplit.equal
                            : LineSplit.proportional)),
                  ),
                  TextFont(
                    text: "cg-choose-who".tr(),
                    fontSize: 14,
                    textColor: getColor(context, "textLight"),
                  ),
                  for (final m in e.members)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: l.shares.any((s) => s.memberId == m.id),
                      title: Text(m.name),
                      onChanged: (v) => e.putLine(l.copyWith(shares: [
                        for (final x in e.members)
                          if (x.id == m.id
                              ? v == true
                              : l.shares.any((s) => s.memberId == x.id))
                            LineShare(x.id)
                      ])),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
