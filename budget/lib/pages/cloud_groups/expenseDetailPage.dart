// One shared expense: who paid, who owes what, its items, and my items that
// are only on this phone (§9.8). Edit, delete (with Undo) and history (§4.4).

import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/addSharedExpensePage.dart';
import 'package:budget/pages/cloud_groups/expenseHistoryPage.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ExpenseDetailPage extends StatelessWidget {
  const ExpenseDetailPage(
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
        final bool canEdit = v != null && e != null && v.canWrite;
        return PageFramework(
          title: e?.expense.title ?? "",
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          actions: [
            if (e != null && e.expense.version > 0)
              IconButton(
                tooltip: "cg-history".tr(),
                icon: Icon(icon(Icons.history_rounded, Icons.history_outlined)),
                onPressed: () => pushRoute(context,
                    ExpenseHistoryPage(groupId: groupId, expenseId: expenseId)),
              ),
          ],
          listWidgets: v == null || e == null
              ? const [SizedBox(height: 200)]
              : [
                  _Body(view: v, e: e),
                  const SizedBox(height: 20),
                  if (canEdit && e.expense.deletedAt == null) ...[
                    Button(
                      label: "cg-edit".tr(),
                      icon: icon(Icons.edit_rounded, Icons.edit_outlined),
                      onTap: () => openEditSharedExpense(context,
                          groupId: groupId, expenseId: expenseId),
                    ),
                    const SizedBox(height: 10),
                    Button(
                      label: "delete".tr(),
                      color: Theme.of(context).colorScheme.errorContainer,
                      textColor: Theme.of(context).colorScheme.onErrorContainer,
                      onTap: () => deleteSharedExpense(context, e!.expense),
                    ),
                  ],
                  if (canEdit && e.expense.deletedAt != null)
                    Button(
                      label: "cg-restore".tr(),
                      onTap: () =>
                          runLocal(() => groupsRepo!.restoreExpense(expenseId)),
                    ),
                  const SizedBox(height: 40),
                ],
        );
      },
    );
  }
}

/// Delete for everyone, with Undo in the snackbar. If part of the bill is
/// only mine, ask whether to keep it as a personal expense (default: keep).
Future<void> deleteSharedExpense(BuildContext context, CloudExpense e) async {
  final GroupsRepository repo = groupsRepo!;
  final bool hasPersonal = await repo.hasPersonalPart(e.id);
  if (!context.mounted) return;
  // One question. With items only on my phone, they stay a personal expense
  // unless I also choose "Delete my items too" (§9.8, default keep).
  final dynamic answer = await openPopup(
    context,
    title: "cg-delete-expense-question".tr(namedArgs: {"title": e.title}),
    description: hasPersonal
        ? "cg-delete-keeps-personal".tr()
        : "cg-delete-for-everyone-description".tr(),
    icon: icon(Icons.delete_rounded, Icons.delete_outline),
    onSubmitLabel: "delete".tr(),
    onSubmit: () => popRoute(context, 'keep'),
    onCancelLabel: "cancel".tr(),
    onCancel: () => popRoute(context),
    onExtraLabel: hasPersonal ? "cg-delete-my-items-too".tr() : null,
    onExtra: hasPersonal ? () => popRoute(context, 'all') : null,
  );
  if (answer != 'keep' && answer != 'all') return;
  final bool ok = await runLocal(
      () => repo.deleteExpense(e.id, keepPersonalPart: answer == 'keep'));
  if (!ok) return;
  showMessage("cg-expense-deleted".tr(namedArgs: {"title": e.title}),
      description: "cg-tap-to-undo".tr(),
      onTap: () => runLocal(() => repo.restoreExpense(e.id)));
}

class _Body extends StatefulWidget {
  const _Body({required this.view, required this.e});
  final GroupView view;
  final ExpenseWithSplit e;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late Future<List<LocalExpenseItem>> personal =
      groupsRepo!.personalItemsOf(widget.e.expense.id);

  @override
  void didUpdateWidget(covariant _Body oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.e.expense.version != widget.e.expense.version ||
        oldWidget.e.pending != widget.e.pending) {
      personal = groupsRepo!.personalItemsOf(widget.e.expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final GroupView v = widget.view;
    final ExpenseWithSplit e = widget.e;
    final String currency = e.expense.currency;
    final List<CloudExpenseItem> items =
        e.items.where((i) => i.kind == 'item').toList();
    final List<CloudExpenseItem> adjustments =
        e.items.where((i) => i.kind != 'item').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (e.expense.deletedAt != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CgCard(
              child: TextFont(
                text: "cg-this-was-deleted".tr(),
                fontSize: 15,
                maxLines: 3,
              ),
            ),
          ),
        CgCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFont(
                text: money(e.expense.amountMinor, currency),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 4),
              TextFont(
                text: [
                  DateFormat.yMMMd().format(e.expense.spentAt),
                  categoryKeyLabel(e.expense.categoryKey),
                ].join(' · '),
                fontSize: 15,
                textColor: getColor(context, "textLight"),
              ),
              if (e.pending) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const PendingIcon(),
                  const SizedBox(width: 6),
                  TextFont(
                    text: "cg-not-sent-yet".tr(),
                    fontSize: 14,
                    textColor: getColor(context, "textLight"),
                  ),
                ]),
              ],
            ],
          ),
        ),
        SectionTitle("cg-who-paid".tr()),
        for (final p in e.payers.entries)
          _PersonLine(
              view: v, memberId: p.key, amount: money(p.value, currency)),
        SectionTitle("cg-split-between".tr()),
        for (final s
            in (e.shares.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value))))
          _PersonLine(
              view: v, memberId: s.key, amount: money(s.value, currency)),
        if (items.isNotEmpty) ...[
          SectionTitle("cg-items".tr()),
          for (final i in [...items, ...adjustments])
            _ItemLine(view: v, item: i, currency: currency),
        ],
        FutureBuilder<List<LocalExpenseItem>>(
          future: personal,
          builder: (context, snapshot) {
            final mine =
                (snapshot.data ?? const []).where((p) => p.kind == 'item');
            if (mine.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 18),
              child: CgCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(icon(Icons.lock_rounded, Icons.lock_outline),
                          size: 18, color: getColor(context, "textLight")),
                      const SizedBox(width: 8),
                      TextFont(
                        text: "cg-only-on-your-phone".tr(),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ]),
                    const SizedBox(height: 8),
                    for (final p in mine)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Expanded(
                              child: TextFont(
                                  text: p.name, fontSize: 15, maxLines: 2)),
                          TextFont(
                              text: money(p.amountMinor, currency),
                              fontSize: 15),
                        ]),
                      ),
                    const SizedBox(height: 4),
                    TextFont(
                      text: "cg-not-shared-with-group".tr(),
                      fontSize: 13,
                      textColor: getColor(context, "textLight"),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PersonLine extends StatelessWidget {
  const _PersonLine(
      {required this.view, required this.memberId, required this.amount});
  final GroupView view;
  final String memberId;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final String name = memberName(view, memberId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(children: [
        MemberAvatar(name, me: memberId == view.myId, size: 30),
        const SizedBox(width: 12),
        Expanded(child: TextFont(text: name, fontSize: 16, maxLines: 2)),
        TextFont(text: amount, fontSize: 16, fontWeight: FontWeight.w600),
      ]),
    );
  }
}

class _ItemLine extends StatelessWidget {
  const _ItemLine(
      {required this.view, required this.item, required this.currency});
  final GroupView view;
  final CloudExpenseItem item;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final List<String> who = [
      for (final Map s in (jsonDecode(item.sharesJson) as List).cast<Map>())
        memberName(view, s['memberId'] as String?)
    ];
    final bool discount = item.kind == LineKind.discount.name;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFont(text: item.name, fontSize: 15, maxLines: 2),
                TextFont(
                  text: who.join(', '),
                  fontSize: 13,
                  maxLines: 3,
                  textColor: getColor(context, "textLight"),
                ),
              ],
            ),
          ),
          TextFont(
            text: (discount ? '−' : '') + money(item.amountMinor, currency),
            fontSize: 15,
          ),
        ],
      ),
    );
  }
}
