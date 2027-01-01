// Settle up (§5.4, §6): record a payment, or (creditor only) forgive a debt.
// One decision: which debt. Amount defaults to all of it; how it was paid
// sits under "More options".

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/group_balances.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/settle_rules.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/radioItems.dart';
import 'package:budget/widgets/selectChips.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Future<void> openSettleUpSheet(BuildContext context,
    {required GroupView view, Debt? preset, bool forgive = false}) async {
  await openBottomSheet(
    context,
    PopupFramework(
      child: _SettleUp(view: view, preset: preset, startForgiving: forgive),
    ),
  );
}

class _SettleUp extends StatefulWidget {
  const _SettleUp(
      {required this.view, this.preset, this.startForgiving = false});
  final GroupView view;
  final Debt? preset;
  final bool startForgiving;

  @override
  State<_SettleUp> createState() => _SettleUpState();
}

class _SettleUpState extends State<_SettleUp> {
  late bool forgiving = widget.startForgiving;
  Debt? selected;
  int amount = 0;
  String method = 'cash';
  bool moreOptions = false;

  GroupView get v => widget.view;
  String get currency => v.group.currency;

  List<Debt> get candidates => forgiving ? forgivableDebts(v) : payableDebts(v);

  @override
  void initState() {
    super.initState();
    _select(widget.preset ?? _firstMine(candidates));
  }

  Debt? _firstMine(List<Debt> list) {
    for (final d in list) {
      if (d.from == v.myId || d.to == v.myId) return d;
    }
    return list.isEmpty ? null : list.first;
  }

  void _select(Debt? d) {
    selected = d;
    amount = d?.amountMinor ?? 0;
  }

  int get limit {
    final Debt? d = selected;
    if (d == null) return 0;
    return forgiving
        ? maxForgiveness(v, d.from, d.to)
        : maxPayment(v, d.from, d.to);
  }

  String describe(Debt d) => forgiving
      ? "cg-forgive-debt-line".tr(namedArgs: {
          "debtor": memberName(v, d.from),
          "creditor": memberName(v, d.to),
          "amount": money(d.amountMinor, currency),
        })
      : "cg-pays-line".tr(namedArgs: {
          "from": memberName(v, d.from),
          "to": memberName(v, d.to),
          "amount": money(d.amountMinor, currency),
        });

  String? get reason {
    if (selected == null) return "cg-choose-a-debt".tr();
    if (amount <= 0) return "cg-enter-an-amount".tr();
    if (amount > limit) {
      return "cg-more-than-owed"
          .tr(namedArgs: {"amount": money(limit, currency)});
    }
    return null;
  }

  Future<void> save() async {
    final Debt d = selected!;
    final bool ok = await runLocal(() async {
      await groupsRepo!.recordSettlement(
        groupId: v.group.id,
        kind: forgiving ? 'forgiveness' : 'payment',
        fromMemberId: d.from,
        toMemberId: d.to,
        amountMinor: amount,
        currency: currency,
        method: forgiving ? null : method,
      );
    });
    if (ok && mounted) {
      popRoute(context);
      showMessage(forgiving
          ? "cg-forgiveness-recorded".tr()
          : "cg-payment-recorded".tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canForgiveAny = forgivableDebts(v).isNotEmpty;
    final List<Debt> list = candidates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
          text: forgiving ? "cg-forgive".tr() : "cg-settle-up".tr(),
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        if (canForgiveAny) ...[
          const SizedBox(height: 8),
          SelectChips<bool>(
            items: const [false, true],
            getSelected: (f) => f == forgiving,
            onSelected: (f) => setState(() {
              forgiving = f;
              _select(_firstMine(candidates));
            }),
            getLabel: (f) => f ? "cg-forgive".tr() : "cg-record-payment".tr(),
            padding: EdgeInsetsDirectional.zero,
          ),
        ],
        const SizedBox(height: 8),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: TextFont(
              text: "cg-nothing-to-settle".tr(),
              fontSize: 16,
              textAlign: TextAlign.center,
              maxLines: 3,
              textColor: getColor(context, "textLight"),
            ),
          )
        else
          RadioItems<Debt>(
            items: list,
            initial: selected ?? list.first,
            getSelected: (d) =>
                d.from == selected?.from && d.to == selected?.to,
            displayFilter: describe,
            onChanged: (d) => setState(() => _select(d)),
          ),
        if (selected != null) ...[
          const SizedBox(height: 4),
          BigAmount(
            text: money(amount, currency),
            semanticsLabel: "cg-amount-tap-to-change".tr(),
            onTap: () async {
              final int? value = await pickAmount(context,
                  currency: currency, initialMinor: amount);
              if (value != null) setState(() => amount = value);
            },
          ),
          if (forgiving)
            TextFont(
              text: "cg-forgive-explainer".tr(),
              fontSize: 14,
              maxLines: 4,
              textAlign: TextAlign.center,
              textColor: getColor(context, "textLight"),
            ),
          if (!forgiving) ...[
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
                    text: "cg-how-was-it-paid".tr(),
                    fontSize: 15,
                    textColor: getColor(context, "textLight"),
                  ),
                  SelectChips<String>(
                    items: const ['cash', 'mobile_money', 'bank', 'other'],
                    getSelected: (m) => m == method,
                    onSelected: (m) => setState(() => method = m),
                    getLabel: (m) => "cg-method-$m".tr(),
                    padding: EdgeInsetsDirectional.zero,
                  ),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        Button(
          label: reason ??
              (forgiving
                  ? "cg-forgive-amount"
                      .tr(namedArgs: {"amount": money(amount, currency)})
                  : "cg-record-amount"
                      .tr(namedArgs: {"amount": money(amount, currency)})),
          disabled: reason != null,
          onTap: save,
        ),
      ],
    );
  }
}

/// Tapping a payment or forgiveness in the list: what it was, and Delete for
/// its creator or an admin.
Future<void> openSettlementActions(BuildContext context,
    {required GroupView view, required CloudSettlement settlement}) async {
  final String? myUserId = GawaGroups.instance?.sync.gateway.currentUserId;
  final bool canDelete = view.canWrite &&
      (view.isAdmin ||
          settlement.createdBy == null ||
          settlement.createdBy == myUserId);
  final bool forgiven = settlement.kind == 'forgiveness';
  final String text = forgiven
      ? "cg-x-forgave-y".tr(namedArgs: {
          "creditor": memberName(view, settlement.toMemberId),
          "debtor": memberName(view, settlement.fromMemberId),
          "amount": money(settlement.amountMinor, settlement.currency)
        })
      : "cg-x-paid-y".tr(namedArgs: {
          "from": memberName(view, settlement.fromMemberId),
          "to": memberName(view, settlement.toMemberId),
          "amount": money(settlement.amountMinor, settlement.currency)
        });
  await openBottomSheet(
    context,
    PopupFramework(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFont(
              text: text,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              maxLines: 4),
          const SizedBox(height: 6),
          TextFont(
            text: [
              DateFormat.yMMMd().format(settlement.settledAt),
              if (settlement.method != null)
                "cg-method-${settlement.method}".tr(),
            ].join(' · '),
            fontSize: 15,
            textColor: getColor(context, "textLight"),
          ),
          if (canDelete) ...[
            const SizedBox(height: 16),
            Button(
              label: "delete".tr(),
              color: Theme.of(context).colorScheme.errorContainer,
              textColor: Theme.of(context).colorScheme.onErrorContainer,
              onTap: () async {
                final bool yes = await confirm(context,
                    title: "cg-delete-settlement-question".tr(),
                    description: "cg-delete-settlement-description".tr(),
                    yes: "delete".tr());
                if (!yes) return;
                final bool ok = await runLocal(
                    () => groupsRepo!.deleteSettlement(settlement.id));
                if (ok && context.mounted) popRoute(context);
              },
            ),
          ],
        ],
      ),
    ),
  );
}
