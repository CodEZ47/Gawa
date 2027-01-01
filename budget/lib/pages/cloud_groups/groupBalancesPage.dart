// Balances (§6): who is owed and who owes, and the suggested payments to
// settle up (simplified when the group has that on). Tap a payment to record
// it; a debt owed to me can be forgiven.

import 'package:budget/colors.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/settleUpSheet.dart';
import 'package:budget/services/group_balances.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/settle_rules.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GroupBalancesPage extends StatelessWidget {
  const GroupBalancesPage({super.key, required this.groupId});
  final String groupId;

  @override
  Widget build(BuildContext context) {
    final GroupsRepository? repo = groupsRepo;
    if (repo == null) return const SizedBox.shrink();
    return StreamBuilder<GroupView?>(
      stream: repo.watchGroup(groupId),
      builder: (context, snapshot) {
        final GroupView? v = snapshot.data;
        return PageFramework(
          title: "cg-balances".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          listWidgets: v == null ? const [] : _content(context, v),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, GroupView v) {
    final String currency = v.group.currency;
    final Map<String, int> nets = v.nets;
    final members = [...v.members]
      ..removeWhere((m) => m.status != 'active' && (nets[m.id] ?? 0) == 0)
      ..sort((a, b) => (nets[b.id] ?? 0).compareTo(nets[a.id] ?? 0));
    final List<Debt> suggestions = v.suggestions;
    final List<Debt> forgivable = forgivableDebts(v);
    return [
      SectionTitle(v.group.simplifyDebts
          ? "cg-suggested-payments".tr()
          : "cg-who-owes-whom".tr()),
      if (suggestions.isEmpty)
        CgCard(
          child: TextFont(
            text: "cg-everyone-settled".tr(),
            fontSize: 16,
            textAlign: TextAlign.center,
          ),
        ),
      for (final Debt d in suggestions)
        _DebtRow(
          view: v,
          debt: d,
          canRecord: canRecordPayment(v, d.from, d.to),
        ),
      if (v.group.simplifyDebts && suggestions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
          child: TextFont(
            text: "cg-simplified-explainer".tr(),
            fontSize: 13,
            maxLines: 4,
            textColor: getColor(context, "textLight"),
          ),
        ),
      if (forgivable.isNotEmpty) ...[
        SectionTitle("cg-owed-to-you".tr()),
        for (final Debt d in forgivable)
          Tappable(
            borderRadius: 14,
            color: Colors.transparent,
            onTap: () =>
                openSettleUpSheet(context, view: v, preset: d, forgive: true),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(children: [
                Expanded(
                  child: TextFont(
                    text: "cg-person-owes-person".tr(namedArgs: {
                      "from": memberName(v, d.from),
                      "to": memberName(v, d.to),
                      "amount": money(d.amountMinor, currency),
                    }),
                    fontSize: 15,
                    maxLines: 3,
                  ),
                ),
                TextFont(
                  text: "cg-forgive".tr(),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  textColor: Theme.of(context).colorScheme.primary,
                ),
              ]),
            ),
          ),
      ],
      SectionTitle("cg-everyones-balance".tr()),
      for (final m in members)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              MemberAvatar(m.displayName, me: m.id == v.myId),
              const SizedBox(width: 12),
              Expanded(
                child: TextFont(
                  text: memberName(v, m.id) +
                      (isPlaceholder(m) ? " · ${"cg-not-on-gawa".tr()}" : "") +
                      (m.status != 'active' ? " · ${"cg-former".tr()}" : ""),
                  fontSize: 16,
                  maxLines: 2,
                ),
              ),
              _NetText(net: nets[m.id] ?? 0, currency: currency),
            ],
          ),
        ),
      const SizedBox(height: 40),
    ];
  }
}

class _NetText extends StatelessWidget {
  const _NetText({required this.net, required this.currency});
  final int net;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final String label = net > 0
        ? "cg-gets-back".tr(namedArgs: {"amount": money(net, currency)})
        : net < 0
            ? "cg-owes".tr(namedArgs: {"amount": money(-net, currency)})
            : "cg-settled-up".tr();
    final Color color = net > 0
        ? getColor(context, "incomeAmount")
        : net < 0
            ? getColor(context, "expenseAmount")
            : getColor(context, "textLight");
    return TextFont(
      text: label,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      textColor: color,
    );
  }
}

class _DebtRow extends StatelessWidget {
  const _DebtRow(
      {required this.view, required this.debt, required this.canRecord});
  final GroupView view;
  final Debt debt;
  final bool canRecord;

  @override
  Widget build(BuildContext context) {
    final String currency = view.group.currency;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tappable(
        borderRadius: 16,
        color: getColor(context, "standardContainerColor"),
        onTap: canRecord
            ? () => openSettleUpSheet(context, view: view, preset: debt)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              MemberAvatar(memberName(view, debt.from),
                  me: debt.from == view.myId, size: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                    icon(Icons.arrow_forward_rounded,
                        Icons.arrow_forward_outlined),
                    size: 18,
                    color: getColor(context, "textLight")),
              ),
              MemberAvatar(memberName(view, debt.to),
                  me: debt.to == view.myId, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: TextFont(
                  text: "cg-pays-line".tr(namedArgs: {
                    "from": memberName(view, debt.from),
                    "to": memberName(view, debt.to),
                    "amount": money(debt.amountMinor, currency),
                  }),
                  fontSize: 15,
                  maxLines: 3,
                ),
              ),
              if (canRecord)
                Icon(
                    icon(Icons.chevron_right_rounded,
                        Icons.chevron_right_outlined),
                    color: getColor(context, "textLight")),
            ],
          ),
        ),
      ),
    );
  }
}
