import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/smsRules/smsImportPage.dart';
import 'package:budget/pages/smsRules/smsRuleEditPage.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/fab.dart';
import 'package:budget/widgets/fadeIn.dart' show AnimateFABDelayed;
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/iconButtonScaled.dart';
import 'package:budget/widgets/noResults.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:budget/widgets/settingsContainers.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SmsRulesListPage extends StatefulWidget {
  const SmsRulesListPage({super.key});

  @override
  State<SmsRulesListPage> createState() => _SmsRulesListPageState();
}

class _SmsRulesListPageState extends State<SmsRulesListPage> {
  bool dragDownToDismissEnabled = true;

  Future<void> _confirmDelete(BuildContext context, SmsRule rule) async {
    final action = await openDeletePopup(
      context,
      title: "sms-delete-rule-title".tr(),
      subtitle: rule.senderName,
    );
    if (action == DeletePopupAction.Delete) {
      await (database.delete(database.smsRules)
            ..where((t) => t.id.equals(rule.id)))
          .go();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      horizontalPaddingConstrained: true,
      dragDownToDismiss: true,
      dragDownToDismissEnabled: dragDownToDismissEnabled,
      title: "sms-rules".tr(),
      scrollToTopButton: true,
      floatingActionButton: AnimateFABDelayed(
        fab: AddFAB(
          tooltip: "sms-new-rule".tr(),
          openPage: const SmsRuleEditPage(),
        ),
      ),
      slivers: [
        StreamBuilder<List<SmsRule>>(
          stream: (database.select(database.smsRules)).watch(),
          builder: (context, snapshot) => SliverToBoxAdapter(
            child: (snapshot.data ?? const []).isEmpty
                ? const SizedBox.shrink()
                : const SmsOptions(),
          ),
        ),
        StreamBuilder<List<SmsRule>>(
          stream: (database.select(database.smsRules)
                ..orderBy([(t) => OrderingTerm.desc(t.dateCreated)]))
              .watch(),
          builder: (context, snapshot) {
            final rules = snapshot.data ?? [];
            if (rules.isEmpty) {
              return SliverToBoxAdapter(
                child: NoResults(
                  message: "sms-rules-empty".tr(),
                ),
              );
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final rule = rules[index];
                  final typeLabel = rule.transactionType == "income"
                      ? "income".tr()
                      : "expense".tr();
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: getColor(context, "standardContainerColor"),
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
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextFont(
                                        text: rule.senderName,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        maxLines: 2,
                                      ),
                                      const SizedBox(height: 4),
                                      TextFont(
                                        text: typeLabel,
                                        fontSize: 14,
                                        textColor:
                                            getColor(context, "textLight"),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButtonScaled(
                                  tooltip: "delete".tr(),
                                  iconData: appStateSettings["outlinedIcons"]
                                      ? Icons.delete_outlined
                                      : Icons.delete_rounded,
                                  iconSize: 22,
                                  scale: 1,
                                  onTap: () => _confirmDelete(context, rule),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SettingsContainerSwitch(
                              title: "sms-rule-active".tr(),
                              initialValue: rule.isActive,
                              syncWithInitialValue: true,
                              icon: appStateSettings["outlinedIcons"]
                                  ? Icons.toggle_on_outlined
                                  : Icons.toggle_on_rounded,
                              onSwitched: (v) async {
                                await (database.update(database.smsRules)
                                      ..where((t) => t.id.equals(rule.id)))
                                    .write(
                                  SmsRulesCompanion(
                                    isActive: Value(v),
                                  ),
                                );
                                return true;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: rules.length,
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 90)),
      ],
    );
  }
}
