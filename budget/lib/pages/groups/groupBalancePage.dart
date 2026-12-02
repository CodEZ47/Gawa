import 'package:budget/colors.dart';
import 'package:budget/database/initializeDefaultDatabase.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/groups/groups_layout.dart';
import 'package:budget/services/group_balance_logic.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupBalancePage extends StatefulWidget {
  const GroupBalancePage({super.key, required this.groupId});

  final String groupId;

  @override
  State<GroupBalancePage> createState() => _GroupBalancePageState();
}

class _GroupSettleAmountBody extends StatefulWidget {
  const _GroupSettleAmountBody({
    required this.initialText,
    required this.onConfirm,
  });

  final String initialText;
  final ValueChanged<double> onConfirm;

  @override
  State<_GroupSettleAmountBody> createState() => _GroupSettleAmountBodyState();
}

class _GroupSettleAmountBodyState extends State<_GroupSettleAmountBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _parseAmount(String s) {
    final t = s.trim().replaceAll(',', '.').replaceAll(RegExp(r'\s'), '');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextInput(
          labelText: "gawa-settle-amount-label".tr(),
          controller: _controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Button(
                label: "cancel".tr(),
                color: Theme.of(context).colorScheme.secondaryContainer,
                textColor: Theme.of(context).colorScheme.onSecondaryContainer,
                onTap: () => popRoute(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Button(
                label: "gawa-settle-up".tr(),
                onTap: () {
                  final v = _parseAmount(_controller.text);
                  if (v == null || v <= GroupBalanceLogic.eps) {
                    openSnackbar(
                      SnackbarMessage(
                        title: "gawa-settle-amount-invalid".tr(),
                        icon: appStateSettings["outlinedIcons"]
                            ? Icons.error_outline
                            : Icons.error_rounded,
                      ),
                    );
                    return;
                  }
                  popRoute(context);
                  widget.onConfirm(v);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GroupBalancePageState extends State<GroupBalancePage> {
  bool dragDownToDismissEnabled = true;

  String? _currentMemberId(List<GroupMember> members) {
    for (final m in members) {
      if (m.isCurrentDevice == true) return m.id;
    }
    return members.isEmpty ? null : members.first.id;
  }

  String _editableAmount(double v, int decimals) {
    if (decimals <= 0) return v.round().toString();
    return v.toStringAsFixed(decimals);
  }

  Future<void> _confirmSettle({
    required BuildContext context,
    required GroupMember member,
    required String? meId,
    required List<SharedExpense> expenses,
  }) async {
    if (meId == null) return;
    final totalUnsettled = GroupBalanceLogic.totalUnsettledForMemberInGroup(
      member.id,
      expenses,
    );
    if (totalUnsettled <= GroupBalanceLogic.eps) return;

    final gross = GroupBalanceLogic.buildGrossOwedMatrix(expenses);
    final net = GroupBalanceLogic.netVersus(meId, member.id, gross);
    final wallets = Provider.of<AllWallets>(context, listen: false);
    final walletPk = appStateSettings["selectedWalletPk"] as String? ?? '';
    final decimals = wallets.indexedByPk[walletPk]?.decimals ?? 2;
    final amtStr = convertToMoney(
      wallets,
      totalUnsettled,
      currencyKey: wallets.indexedByPk[walletPk]?.currency,
      decimals: decimals,
    );

    await openBottomSheet(
      context,
      PopupFramework(
        title: "gawa-settle-amount-title".tr(),
        subtitle: "gawa-settle-amount-description".tr(namedArgs: {
          'name': member.name,
          'amount': amtStr,
        }),
        child: _GroupSettleAmountBody(
          initialText: _editableAmount(totalUnsettled, decimals),
          onConfirm: (payEntered) async {
            final pay = payEntered.clamp(0.0, totalUnsettled);
            if (pay <= GroupBalanceLogic.eps) return;

            try {
              await ensureSettlementCategoryExists();
              final theyOweMe = net >= -GroupBalanceLogic.eps;
              final income = theyOweMe;
              final title = "gawa-settlement-title".tr();
              final payStr = convertToMoney(
                wallets,
                pay,
                currencyKey: wallets.indexedByPk[walletPk]?.currency,
                decimals: decimals,
              );
              final note = income
                  ? "gawa-settlement-note-they-paid".tr(namedArgs: {
                      'name': member.name,
                      'amount': payStr,
                    })
                  : "gawa-settlement-note-you-paid".tr(namedArgs: {
                      'name': member.name,
                      'amount': payStr,
                    });

              await GroupBalanceLogic.applyMemberSettlement(
                groupId: widget.groupId,
                memberId: member.id,
                paymentAmount: pay,
                categoryFk: SettlementCategory.categoryPk,
                settlementTitle: title,
                settlementNote: note,
                income: income,
              );
              if (mounted) {
                openSnackbar(
                  SnackbarMessage(
                    title: "gawa-settlement-saved".tr(),
                    icon: appStateSettings["outlinedIcons"]
                        ? Icons.check_circle_outline
                        : Icons.check_circle_rounded,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                openSnackbar(
                  SnackbarMessage(
                    title: "gawa-settlement-error".tr(),
                    description: e.toString(),
                    icon: appStateSettings["outlinedIcons"]
                        ? Icons.error_outline
                        : Icons.error_rounded,
                  ),
                );
              }
            }
          },
        ),
      ),
      popupWithKeyboard: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      horizontalPaddingConstrained: true,
      getExtraHorizontalPadding: (_) => 13,
      dragDownToDismiss: true,
      dragDownToDismissEnabled: dragDownToDismissEnabled,
      title: "gawa-group-balance-title".tr(),
      scrollToTopButton: true,
      slivers: [
        StreamBuilder<List<Group>>(
          stream: (database.select(database.groups)
                ..where((t) => t.id.equals(widget.groupId)))
              .watch(),
          builder: (context, gSnap) {
            final groups = gSnap.data ?? [];
            if (groups.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: GawaGroupsLayout.emptyStatePadding,
                  child: TextFont(
                    text: "gawa-group-not-found".tr(),
                    fontSize: 16,
                  ),
                ),
              );
            }
            final group = groups.first;
            final groupFrozen = group.disabledAt != null;
            return SliverToBoxAdapter(
              child: StreamBuilder<List<GroupMember>>(
                stream: (database.select(database.groupMembers)
                      ..where((t) => t.groupId.equals(widget.groupId)))
                    .watch(),
                builder: (context, mSnap) {
                  final members = mSnap.data ?? [];
                  return StreamBuilder<List<SharedExpense>>(
                    stream: database.watchSharedExpensesForGroupId(
                        widget.groupId),
                    builder: (context, eSnap) {
                      final expenses = eSnap.data ?? [];
                      final meId = _currentMemberId(members);
                      final wallets =
                          Provider.of<AllWallets>(context, listen: false);
                      final walletPk =
                          appStateSettings["selectedWalletPk"] as String? ??
                              '';

                      String money(double v) => convertToMoney(
                            wallets,
                            v,
                            currencyKey:
                                wallets.indexedByPk[walletPk]?.currency,
                            decimals:
                                wallets.indexedByPk[walletPk]?.decimals,
                          );

                      if (meId == null) {
                        return Padding(
                          padding: GawaGroupsLayout.emptyStatePadding,
                          child: TextFont(
                            text: "gawa-balance-no-members".tr(),
                            fontSize: 15,
                          ),
                        );
                      }

                      final gross =
                          GroupBalanceLogic.buildGrossOwedMatrix(expenses);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (groupFrozen)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: 12,
                              ),
                              child: TextFont(
                                text: 'gawa-group-disabled-banner'.tr(),
                                fontSize: 13,
                                textColor: getColor(context, 'textLight'),
                                maxLines: 6,
                              ),
                            ),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2E7D32),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFont(
                                  text: "gawa-firestore-sync-status".tr(),
                                  fontSize: 13,
                                  textColor:
                                      getColor(context, "textLight"),
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextFont(
                            text: group.name,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          const SizedBox(height: 6),
                          TextFont(
                            text: "gawa-balance-legend".tr(),
                            fontSize: 13,
                            textColor: getColor(context, "textLight"),
                          ),
                          const SizedBox(height: 16),
                          ...members.map((m) {
                            final net =
                                GroupBalanceLogic.netVersus(meId, m.id, gross);
                            final unsettled =
                                GroupBalanceLogic.totalUnsettledForMemberInGroup(
                              m.id,
                              expenses,
                            );
                            final isSelf = m.id == meId;
                            Color amountColor;
                            String subtitle;
                            String amountLabel;
                            if (isSelf) {
                              amountColor =
                                  getColor(context, "textLight");
                              subtitle = "gawa-balance-self".tr();
                              amountLabel = "—";
                            } else if (net > GroupBalanceLogic.eps) {
                              amountColor =
                                  getColor(context, "incomeAmount");
                              subtitle =
                                  "gawa-balance-they-owe-you".tr();
                              amountLabel = money(net);
                            } else if (net < -GroupBalanceLogic.eps) {
                              amountColor =
                                  getColor(context, "expenseAmount");
                              subtitle = "gawa-balance-you-owe-them".tr();
                              amountLabel = money(-net);
                            } else {
                              amountColor =
                                  getColor(context, "textLight");
                              subtitle = "gawa-balance-even".tr();
                              amountLabel = money(0);
                            }

                            final canSettle = !groupFrozen &&
                                !isSelf &&
                                unsettled > GroupBalanceLogic.eps;

                            return Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: 10,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: getColor(
                                      context, "standardContainerColor"),
                                  borderRadius: BorderRadiusDirectional.circular(
                                    getPlatform() == PlatformOS.isIOS
                                        ? 0
                                        : 18,
                                  ),
                                  boxShadow: (getPlatform() == PlatformOS.isIOS
                                          ? <BoxShadow>[]
                                          : appStateSettings["materialYou"]
                                              ? <BoxShadow>[]
                                              : boxShadowCheck(
                                                  boxShadowGeneral(context),
                                                )) ??
                                      <BoxShadow>[],
                                ),
                                child: Padding(
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              appStateSettings["outlinedIcons"]
                                                  ? Icons.person_outlined
                                                  : Icons.person_rounded,
                                              size: 22,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .secondary,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: TextFont(
                                                text: m.name,
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        TextFont(
                                          text: subtitle,
                                          fontSize: 13,
                                          textColor: getColor(
                                              context, "textLight"),
                                        ),
                                        const SizedBox(height: 8),
                                        TextFont(
                                          text: amountLabel,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          textColor: amountColor,
                                        ),
                                        if (unsettled >
                                                GroupBalanceLogic.eps &&
                                            !isSelf)
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                    top: 4),
                                            child: TextFont(
                                              text: "gawa-balance-unsettled-total"
                                                  .tr(namedArgs: {
                                                'amount': money(unsettled),
                                              }),
                                              fontSize: 12,
                                              textColor: getColor(
                                                  context, "textLight"),
                                            ),
                                          ),
                                        if (canSettle)
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                    top: 12),
                                            child: Button(
                                              label: "gawa-settle-up".tr(),
                                              onTap: () => _confirmSettle(
                                                context: context,
                                                member: m,
                                                meId: meId,
                                                expenses: expenses,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
