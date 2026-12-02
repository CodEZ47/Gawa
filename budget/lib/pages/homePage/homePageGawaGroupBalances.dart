import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:budget/pages/groups/groupsListPage.dart';
import 'package:budget/services/group_balance_logic.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/widgets/util/keepAliveClientMixin.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePageGawaGroupBalances extends StatelessWidget {
  const HomePageGawaGroupBalances({super.key});

  String? _meIdForGroup(String groupId, List<GroupMember> allMembers) {
    final inGroup =
        allMembers.where((m) => m.groupId == groupId).toList();
    for (final m in inGroup) {
      if (m.isCurrentDevice == true) return m.id;
    }
    return inGroup.isEmpty ? null : inGroup.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return KeepAliveClientMixin(
      child: StreamBuilder<List<SharedExpense>>(
        stream: database.watchAllSharedExpenses(),
        builder: (context, eSnap) {
          return StreamBuilder<List<Group>>(
            stream: (database.select(database.groups)
                  ..orderBy([(t) => OrderingTerm.desc(t.dateCreated)]))
                .watch(),
            builder: (context, gSnap) {
              return StreamBuilder<List<GroupMember>>(
                stream: database.select(database.groupMembers).watch(),
                builder: (context, mSnap) {
                  final expenses = eSnap.data ?? [];
                  final groups = gSnap.data ?? [];
                  final members = mSnap.data ?? [];

                  if (groups.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  double totalOwed = 0;
                  int groupsWithOwed = 0;
                  for (final g in groups) {
                    if (g.disabledAt != null) continue;
                    final me = _meIdForGroup(g.id, members);
                    if (me == null) continue;
                    final inGroup = members.where((m) => m.groupId == g.id);
                    final groupExp =
                        expenses.where((e) => e.groupId == g.id).toList();
                    final owed = GroupBalanceLogic.reimbursableOwedToMe(
                      me: me,
                      membersInGroup: inGroup,
                      groupExpenses: groupExp,
                    );
                    if (owed > GroupBalanceLogic.eps) {
                      totalOwed += owed;
                      groupsWithOwed++;
                    }
                  }

                  final wallets = Provider.of<AllWallets>(context);
                  final walletPk =
                      appStateSettings["selectedWalletPk"] as String? ?? '';
                  final amtStr = convertToMoney(
                    wallets,
                    totalOwed,
                    currencyKey: wallets.indexedByPk[walletPk]?.currency,
                    decimals: wallets.indexedByPk[walletPk]?.decimals,
                  );

                  final String line = totalOwed > GroupBalanceLogic.eps
                      ? "gawa-home-reimbursements".tr(namedArgs: {
                          'amount': amtStr,
                          'count': '$groupsWithOwed',
                        })
                      : "gawa-home-reimbursements-none".tr();

                  return Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: 13,
                      start: 13,
                      end: 13,
                    ),
                    child: Tappable(
                      onTap: () => pushRoute(context, GroupsListPage()),
                      borderRadius:
                          getPlatform() == PlatformOS.isIOS ? 10 : 18,
                      color: getColor(context, "standardContainerColor"),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              appStateSettings["outlinedIcons"]
                                  ? Icons.groups_outlined
                                  : Icons.groups_rounded,
                              color: Theme.of(context).colorScheme.secondary,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFont(
                                    text: "gawa-home-reimbursements-title".tr(),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    textColor:
                                        getColor(context, "textLight"),
                                  ),
                                  const SizedBox(height: 4),
                                  TextFont(
                                    text: line,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    textColor: totalOwed >
                                            GroupBalanceLogic.eps
                                        ? getColor(
                                            context, "incomeAmount")
                                        : getColor(context, "black"),
                                    maxLines: 3,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              appStateSettings["outlinedIcons"]
                                  ? Icons.chevron_right_outlined
                                  : Icons.chevron_right_rounded,
                              color: getColor(context, "textLight"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
