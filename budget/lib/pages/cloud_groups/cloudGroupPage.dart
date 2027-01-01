// One group: my balance, Settle up, and the list of expenses and payments.
// The ➕ opens Add expense (§9.9). Members, activity and settings are in the
// app bar, so the page itself stays uncrowded.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/addSharedExpensePage.dart';
import 'package:budget/pages/cloud_groups/expenseDetailPage.dart';
import 'package:budget/pages/cloud_groups/groupActivityPage.dart';
import 'package:budget/pages/cloud_groups/groupBalancesPage.dart';
import 'package:budget/pages/cloud_groups/groupMembersPage.dart';
import 'package:budget/pages/cloud_groups/groupSettingsPage.dart';
import 'package:budget/pages/cloud_groups/settleUpSheet.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/fab.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CloudGroupPage extends StatelessWidget {
  const CloudGroupPage({super.key, required this.groupId});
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
          title: v?.group.name ?? "",
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          actions: v == null
              ? null
              : [
                  IconButton(
                    tooltip: "cg-members".tr(),
                    icon:
                        Icon(icon(Icons.people_rounded, Icons.people_outline)),
                    onPressed: () =>
                        pushRoute(context, GroupMembersPage(groupId: groupId)),
                  ),
                  if (v.isAdmin && v.canWrite)
                    IconButton(
                      tooltip: "cg-group-settings".tr(),
                      icon: Icon(icon(
                          Icons.settings_rounded, Icons.settings_outlined)),
                      onPressed: () => pushRoute(
                          context, GroupSettingsPage(groupId: groupId)),
                    ),
                  IconButton(
                    tooltip: "cg-activity".tr(),
                    icon: Icon(
                        icon(Icons.history_rounded, Icons.history_outlined)),
                    onPressed: () =>
                        pushRoute(context, GroupActivityPage(groupId: groupId)),
                  ),
                ],
          floatingActionButton: v != null && v.canWrite
              ? AddFAB(
                  tooltip: "cg-add-expense".tr(),
                  onTap: () => openAddSharedExpense(context, groupId: groupId),
                )
              : null,
          listWidgets: v == null
              ? [const SizedBox(height: 200)]
              : [
                  if (!v.canWrite) _ReadOnlyBanner(view: v),
                  _BalanceCard(view: v),
                  _Feed(view: v),
                  const SizedBox(height: 90),
                ],
        );
      },
    );
  }
}

class _ReadOnlyBanner extends StatelessWidget {
  const _ReadOnlyBanner({required this.view});
  final GroupView view;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CgCard(
        child: Row(
          children: [
            Icon(icon(Icons.lock_rounded, Icons.lock_outline),
                color: getColor(context, "textLight")),
            const SizedBox(width: 12),
            Expanded(
              child: TextFont(
                text: view.group.archivedAt != null
                    ? "cg-archived-read-only".tr()
                    : "cg-left-read-only".tr(),
                fontSize: 15,
                maxLines: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.view});
  final GroupView view;

  @override
  Widget build(BuildContext context) {
    final String currency = view.group.currency;
    final (String words, Color color) =
        balanceWords(context, view.myNet, currency);
    final List<String> lines = [
      for (final d in view.suggestions)
        if (d.from == view.myId)
          "cg-you-owe-person".tr(namedArgs: {
            "name": memberName(view, d.to),
            "amount": money(d.amountMinor, currency)
          })
        else if (d.to == view.myId)
          "cg-person-owes-you".tr(namedArgs: {
            "name": memberName(view, d.from),
            "amount": money(d.amountMinor, currency)
          }),
    ];
    final bool anyDebts = view.suggestions.isNotEmpty;
    return CgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: TextFont(
              text: words,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              textColor: color,
              maxLines: 2,
            ),
          ),
          for (final l in lines.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextFont(
                text: l,
                fontSize: 15,
                maxLines: 2,
                textColor: getColor(context, "textLight"),
              ),
            ),
          if (lines.length > 3)
            TextFont(
              text:
                  "cg-and-more".tr(namedArgs: {"count": "${lines.length - 3}"}),
              fontSize: 15,
              textColor: getColor(context, "textLight"),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (view.canWrite && anyDebts)
                Expanded(
                  child: Button(
                    label: "cg-settle-up".tr(),
                    onTap: () => openSettleUpSheet(context, view: view),
                  ),
                ),
              if (view.canWrite && anyDebts) const SizedBox(width: 10),
              Expanded(
                child: Button(
                  label: "cg-balances".tr(),
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  textColor: Theme.of(context).colorScheme.onSecondaryContainer,
                  onTap: () => pushRoute(
                      context, GroupBalancesPage(groupId: view.group.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Expenses and payments, newest first. Deleted expenses are in Activity.
class _Feed extends StatelessWidget {
  const _Feed({required this.view});
  final GroupView view;

  @override
  Widget build(BuildContext context) {
    final List<(DateTime, Widget)> rows = [
      for (final e in view.expenses)
        if (e.expense.deletedAt == null)
          (e.expense.spentAt, _ExpenseRow(view: view, e: e)),
      for (final s in view.settlements)
        if (s.deletedAt == null)
          (s.settledAt, _SettlementRow(view: view, s: s)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 30),
        child: TextFont(
          text: view.canWrite ? "cg-no-expenses-yet".tr() : "",
          fontSize: 16,
          textAlign: TextAlign.center,
          maxLines: 4,
          textColor: getColor(context, "textLight"),
        ),
      );
    }
    String? lastMonth;
    final List<Widget> children = [];
    for (final (DateTime at, Widget row) in rows) {
      final String month = DateFormat.yMMMM().format(at);
      if (month != lastMonth) {
        children.add(SectionTitle(month));
        lastMonth = month;
      }
      children.add(row);
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.view, required this.e});
  final GroupView view;
  final ExpenseWithSplit e;

  @override
  Widget build(BuildContext context) {
    final String currency = e.expense.currency;
    final String? me = view.myId;
    final int paidByMe = e.payers[me] ?? 0;
    final int owedByMe = e.shares[me] ?? 0;
    final int net = paidByMe - owedByMe;
    final String who = e.payers.length == 1
        ? "cg-x-paid".tr(namedArgs: {
            "name": memberName(view, e.payers.keys.single),
            "amount": money(e.expense.amountMinor, currency)
          })
        : "cg-several-paid"
            .tr(namedArgs: {"amount": money(e.expense.amountMinor, currency)});
    final (String side, Color color) = net > 0
        ? ("cg-you-lent".tr(), getColor(context, "incomeAmount"))
        : net < 0
            ? ("cg-you-borrowed".tr(), getColor(context, "expenseAmount"))
            : (
                owedByMe == 0 && paidByMe == 0 ? "cg-not-involved".tr() : "",
                getColor(context, "textLight")
              );
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: () => pushRoute(context,
          ExpenseDetailPage(groupId: view.group.id, expenseId: e.expense.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(children: [
                TextFont(
                    text: DateFormat.MMM().format(e.expense.spentAt),
                    fontSize: 12,
                    textColor: getColor(context, "textLight")),
                TextFont(
                    text: "${e.expense.spentAt.day}",
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: TextFont(
                        text: e.expense.title,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        maxLines: 2,
                      ),
                    ),
                    if (e.pending) ...[
                      const SizedBox(width: 6),
                      const PendingIcon(),
                    ],
                  ]),
                  TextFont(
                    text: who,
                    fontSize: 14,
                    maxLines: 2,
                    textColor: getColor(context, "textLight"),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              label: net == 0 ? side : "$side ${money(net.abs(), currency)}",
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (side.isNotEmpty)
                    TextFont(text: side, fontSize: 12, textColor: color),
                  if (net != 0)
                    TextFont(
                      text: money(net.abs(), currency),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      textColor: color,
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

class _SettlementRow extends StatelessWidget {
  const _SettlementRow({required this.view, required this.s});
  final GroupView view;
  final CloudSettlement s;

  @override
  Widget build(BuildContext context) {
    final bool forgiven = s.kind == 'forgiveness';
    final String text = forgiven
        ? "cg-x-forgave-y".tr(namedArgs: {
            "creditor": memberName(view, s.toMemberId),
            "debtor": memberName(view, s.fromMemberId),
            "amount": money(s.amountMinor, s.currency)
          })
        : "cg-x-paid-y".tr(namedArgs: {
            "from": memberName(view, s.fromMemberId),
            "to": memberName(view, s.toMemberId),
            "amount": money(s.amountMinor, s.currency)
          });
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: () => openSettlementActions(context, view: view, settlement: s),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Icon(
                forgiven
                    ? icon(Icons.volunteer_activism_rounded,
                        Icons.volunteer_activism_outlined)
                    : icon(Icons.payments_rounded, Icons.payments_outlined),
                color: getColor(context, "textLight"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFont(
                text: text,
                fontSize: 15,
                maxLines: 3,
              ),
            ),
            if (view.pendingIds.contains(s.id)) const PendingIcon(),
          ],
        ),
      ),
    );
  }
}
