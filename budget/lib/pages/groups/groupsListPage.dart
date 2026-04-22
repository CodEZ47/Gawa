import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/groups/groupDetailPage.dart';
import 'package:budget/pages/groups/groupEditPage.dart';
import 'package:budget/services/group_balance_logic.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/fab.dart';
import 'package:budget/widgets/fadeIn.dart' show AnimateFABDelayed;
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/noResults.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupsListPage extends StatefulWidget {
  const GroupsListPage({super.key, this.enableBackButton = true});

  final bool enableBackButton;

  @override
  State<GroupsListPage> createState() => GroupsListPageState();
}

class GroupsListPageState extends State<GroupsListPage> {
  bool dragDownToDismissEnabled = true;
  final GlobalKey<PageFrameworkState> pageState = GlobalKey();

  void scrollToTop() {
    pageState.currentState?.scrollToTop();
  }

  String? _meIdForGroup(String groupId, List<GroupMember> allMembers) {
    final inGroup = allMembers.where((m) => m.groupId == groupId).toList();
    for (final m in inGroup) {
      if (m.isCurrentDevice == true) return m.id;
    }
    return inGroup.isEmpty ? null : inGroup.first.id;
  }

  Color _swatchForGroup(Group g) {
    try {
      return HexColor(g.colorHex);
    } catch (_) {
      return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      key: pageState,
      horizontalPaddingConstrained: true,
      dragDownToDismiss: widget.enableBackButton,
      dragDownToDismissEnabled: dragDownToDismissEnabled,
      backButton: widget.enableBackButton,
      title: "gawa-groups".tr(),
      scrollToTopButton: true,
      floatingActionButton: AnimateFABDelayed(
        fab: AddFAB(
          tooltip: "gawa-new-group".tr(),
          openPage: const GroupEditPage(),
        ),
      ),
      slivers: [
        StreamBuilder<List<SharedExpense>>(
          stream: database.watchAllSharedExpenses(),
          builder: (context, allExpSnap) {
            final allExpenses = allExpSnap.data ?? [];
            return StreamBuilder<List<GroupMember>>(
              stream: database.select(database.groupMembers).watch(),
              builder: (context, memberSnap) {
                final members = memberSnap.data ?? [];
                final counts = <String, int>{};
                for (final m in members) {
                  counts[m.groupId] = (counts[m.groupId] ?? 0) + 1;
                }
                return StreamBuilder<List<Group>>(
                  stream: (database.select(database.groups)
                        ..orderBy([(t) => OrderingTerm.desc(t.dateCreated)]))
                      .watch(),
                  builder: (context, groupSnap) {
                    final groups = groupSnap.data ?? [];
                    if (groups.isEmpty) {
                      return SliverToBoxAdapter(
                        child: NoResults(
                          message: "gawa-groups-empty".tr(),
                        ),
                      );
                    }
                    final wallets = Provider.of<AllWallets>(context);
                    final walletPk =
                        appStateSettings["selectedWalletPk"] as String? ?? '';

                    String money(double v) => convertToMoney(
                          wallets,
                          v,
                          currencyKey:
                              wallets.indexedByPk[walletPk]?.currency,
                          decimals:
                              wallets.indexedByPk[walletPk]?.decimals,
                        );

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final group = groups[index];
                          final n = counts[group.id] ?? 0;
                          final me = _meIdForGroup(group.id, members);
                          final inGroup =
                              members.where((m) => m.groupId == group.id);
                          final groupExp = allExpenses
                              .where((e) => e.groupId == group.id)
                              .toList();
                          String balanceLine;
                          Color balanceColor =
                              getColor(context, "textLight");
                          if (me == null) {
                            balanceLine = "gawa-groups-list-balance-even".tr();
                          } else {
                            final owed = GroupBalanceLogic.reimbursableOwedToMe(
                              me: me,
                              membersInGroup: inGroup,
                              groupExpenses: groupExp,
                            );
                            final owe = GroupBalanceLogic.totalYouOweOthers(
                              me: me,
                              membersInGroup: inGroup,
                              groupExpenses: groupExp,
                            );
                            if (owed > GroupBalanceLogic.eps) {
                              balanceLine =
                                  "gawa-groups-list-balance-they-owe-you".tr(
                                namedArgs: {'amount': money(owed)},
                              );
                              balanceColor =
                                  getColor(context, "incomeAmount");
                            } else if (owe > GroupBalanceLogic.eps) {
                              balanceLine =
                                  "gawa-groups-list-balance-you-owe".tr(
                                namedArgs: {'amount': money(owe)},
                              );
                              balanceColor =
                                  getColor(context, "expenseAmount");
                            } else {
                              balanceLine =
                                  "gawa-groups-list-balance-even".tr();
                            }
                          }

                          return Padding(
                            padding:
                                const EdgeInsetsDirectional.only(bottom: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: getColor(
                                    context, "standardContainerColor"),
                                borderRadius: BorderRadiusDirectional.circular(
                                  getPlatform() == PlatformOS.isIOS ? 0 : 18,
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
                              child: Tappable(
                                onTap: () => pushRoute(
                                  context,
                                  GroupDetailPage(groupId: group.id),
                                ),
                                borderRadius:
                                    getPlatform() == PlatformOS.isIOS ? 10 : 18,
                                color: Colors.transparent,
                                child: Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 14,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: _swatchForGroup(group),
                                          borderRadius:
                                              BorderRadiusDirectional.circular(
                                                  6),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextFont(
                                              text: group.name,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              maxLines: 2,
                                            ),
                                            const SizedBox(height: 4),
                                            TextFont(
                                              text: "gawa-members-count".tr(
                                                namedArgs: {"count": "$n"},
                                              ),
                                              fontSize: 14,
                                              textColor: getColor(
                                                  context, "textLight"),
                                            ),
                                            const SizedBox(height: 4),
                                            TextFont(
                                              text: balanceLine,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              textColor: balanceColor,
                                              maxLines: 2,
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
                            ),
                          );
                        },
                        childCount: groups.length,
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 90)),
      ],
    );
  }
}
