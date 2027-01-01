// Sheet 4: Item (§9.9). Name, amount, Who's in (Everyone / Some people /
// Just me). How to split this item is under "More options".

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/expense_draft.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectChips.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// [line] null = a new item.
Future<void> openItemSheet(BuildContext context,
    {required ExpenseEditor editor,
    required GroupView view,
    DraftLine? line}) async {
  await openBottomSheet(
    context,
    PopupFramework(child: _ItemSheet(editor: editor, view: view, line: line)),
    popupWithKeyboard: line == null,
  );
}

enum _Who { everyone, some, justMe }

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.editor, required this.view, this.line});
  final ExpenseEditor editor;
  final GroupView view;
  final DraftLine? line;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  ExpenseEditor get e => widget.editor;
  late final DraftLine start = widget.line ?? e.newItem('', 0);
  late String name = start.name;
  late int amount = start.amountMinor;
  late LineSplit split = start.split;
  late Set<String> people = {for (final s in start.shares) s.memberId};
  late final Map<String, double> weights = {
    for (final s in start.shares)
      if (s.weight != null) s.memberId: s.weight!
  };
  late final Map<String, int> exact = {
    for (final s in start.shares)
      if (s.exactMinor != null) s.memberId: s.exactMinor!
  };
  late bool moreOptions = split != LineSplit.equal;
  late _Who who = people.length == e.members.length
      ? _Who.everyone
      : (people.length == 1 && people.contains(e.myId))
          ? _Who.justMe
          : _Who.some;

  int get exactLeft => amount - people.fold(0, (a, id) => a + (exact[id] ?? 0));

  String? get reason {
    if (name.trim().isEmpty) return "cg-add-item-name".tr();
    if (amount <= 0) return "cg-enter-an-amount".tr();
    if (people.isEmpty) return "cg-choose-whos-in".tr();
    if (split == LineSplit.exact && exactLeft != 0) {
      return exactLeft > 0
          ? "cg-left-to-assign"
              .tr(namedArgs: {"amount": money(exactLeft, e.currency)})
          : "cg-over-the-total"
              .tr(namedArgs: {"amount": money(-exactLeft, e.currency)});
    }
    return null;
  }

  void done() {
    final List<LineShare> shares = [
      for (final m in e.members)
        if (people.contains(m.id))
          LineShare(m.id,
              weight: split == LineSplit.shares ? (weights[m.id] ?? 1) : null,
              exactMinor: split == LineSplit.exact ? (exact[m.id] ?? 0) : null),
    ];
    e.putLine(start.copyWith(
        name: name.trim(), amountMinor: amount, shares: shares, split: split));
    e.refreshAdjustmentPeople();
    popRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final String payerName = memberName(widget.view, e.payerId);
    final bool iPaid = !e.severalPayers && e.payerId == e.myId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextInput(
          labelText: "cg-item-name-hint".tr(),
          initialValue: name,
          autoFocus: widget.line == null,
          padding: EdgeInsetsDirectional.zero,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => setState(() => name = v),
        ),
        BigAmount(
          text: money(amount, e.currency),
          semanticsLabel: "cg-amount-tap-to-change".tr(),
          onTap: () async {
            final int? v = await pickAmount(context,
                currency: e.currency, initialMinor: amount, title: name);
            if (v != null) setState(() => amount = v);
          },
        ),
        TextFont(
            text: "cg-whos-in".tr(),
            fontSize: 15,
            textColor: getColor(context, "textLight")),
        SelectChips<_Who>(
          items: _Who.values,
          getSelected: (w) => w == who,
          onSelected: (w) => setState(() {
            who = w;
            switch (w) {
              case _Who.everyone:
                people = {for (final m in e.members) m.id};
              case _Who.justMe:
                people = {e.myId};
                split = LineSplit.equal;
              case _Who.some:
                break;
            }
          }),
          getLabel: (w) => switch (w) {
            _Who.everyone => "cg-everyone".tr(),
            _Who.some => "cg-some-people".tr(),
            _Who.justMe => "cg-just-me".tr(),
          },
          padding: EdgeInsetsDirectional.zero,
        ),
        if (who == _Who.justMe)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: TextFont(
              text: iPaid
                  ? "cg-just-me-stays-local".tr()
                  : "cg-just-me-on-your-tab".tr(namedArgs: {"name": payerName}),
              fontSize: 14,
              maxLines: 4,
              textColor: getColor(context, "textLight"),
            ),
          ),
        if (who == _Who.some || split != LineSplit.equal)
          for (final m in e.members)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(children: [
                if (who == _Who.some)
                  Checkbox(
                    value: people.contains(m.id),
                    onChanged: (v) => setState(() =>
                        v == true ? people.add(m.id) : people.remove(m.id)),
                  ),
                MemberAvatar(m.name, me: m.isMe, size: 28),
                const SizedBox(width: 10),
                Expanded(
                    child: TextFont(text: m.name, fontSize: 16, maxLines: 2)),
                if (people.contains(m.id) && split == LineSplit.shares)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: "cg-fewer-portions".tr(),
                      onPressed: (weights[m.id] ?? 1) <= 0.5
                          ? null
                          : () => setState(
                              () => weights[m.id] = (weights[m.id] ?? 1) - 0.5),
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Text(_fmt(weights[m.id] ?? 1)),
                    IconButton(
                      tooltip: "cg-more-portions".tr(),
                      onPressed: () => setState(
                          () => weights[m.id] = (weights[m.id] ?? 1) + 0.5),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ]),
                if (people.contains(m.id) && split == LineSplit.exact)
                  TextButton(
                    onPressed: () async {
                      final int? v = await pickAmount(context,
                          currency: e.currency,
                          initialMinor: exact[m.id] ?? 0,
                          allowZero: true,
                          title: m.name);
                      if (v != null) setState(() => exact[m.id] = v);
                    },
                    child: Text(money(exact[m.id] ?? 0, e.currency)),
                  ),
              ]),
            ),
        if (who != _Who.justMe) ...[
          TextButton(
            onPressed: () => setState(() => moreOptions = !moreOptions),
            child: Text(
                moreOptions ? "cg-fewer-options".tr() : "cg-more-options".tr()),
          ),
          AnimatedExpanded(
            expand: moreOptions,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFont(
                  text: "cg-split-this-item".tr(),
                  fontSize: 15,
                  textColor: getColor(context, "textLight"),
                ),
                SelectChips<LineSplit>(
                  items: const [
                    LineSplit.equal,
                    LineSplit.shares,
                    LineSplit.exact
                  ],
                  getSelected: (s) => s == split,
                  onSelected: (s) => setState(() => split = s),
                  getLabel: (s) => switch (s) {
                    LineSplit.shares => "cg-portions".tr(),
                    LineSplit.exact => "cg-exact-amounts".tr(),
                    _ => "cg-equally".tr(),
                  },
                  padding: EdgeInsetsDirectional.zero,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Button(
          label: reason ?? "cg-done".tr(),
          disabled: reason != null,
          onTap: done,
        ),
        if (widget.line != null) ...[
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {
              e.removeLine(start.id);
              e.refreshAdjustmentPeople();
              popRoute(context);
            },
            child: Text("cg-remove-item".tr(),
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ],
    );
  }
}

String _fmt(double n) =>
    n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toString();
