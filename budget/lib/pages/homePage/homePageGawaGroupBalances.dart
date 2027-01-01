// Home: what I'm owed and what I owe across my groups (from the group
// cache, docs/supabase-design.md §10.3). Hidden when I'm in no group.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/cloudGroupsPage.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/widgets/util/keepAliveClientMixin.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class HomePageGawaGroupBalances extends StatelessWidget {
  const HomePageGawaGroupBalances({super.key});

  @override
  Widget build(BuildContext context) {
    final GroupsRepository? repo = groupsRepo;
    if (repo == null) return const SizedBox.shrink();
    return KeepAliveClientMixin(
      child: StreamBuilder<List<GroupView>>(
        stream: repo.watchAllGroups(),
        builder: (context, snapshot) {
          final List<GroupView> groups = [
            for (final v in snapshot.data ?? const <GroupView>[])
              if (v.group.archivedAt == null && v.group.myStatus == 'active') v
          ];
          if (groups.isEmpty) return const SizedBox.shrink();
          // Totals per currency: groups can use different currencies.
          final Map<String, int> owedToMe = {};
          final Map<String, int> iOwe = {};
          for (final v in groups) {
            final int net = v.myNet;
            final String c = v.group.currency;
            if (net > 0) owedToMe[c] = (owedToMe[c] ?? 0) + net;
            if (net < 0) iOwe[c] = (iOwe[c] ?? 0) - net;
          }
          final List<(String, Color)> lines = [
            if (owedToMe.isNotEmpty)
              (
                "cg-you-get-back".tr(namedArgs: {
                  "amount": owedToMe.entries
                      .map((e) => money(e.value, e.key))
                      .join(' + ')
                }),
                getColor(context, "incomeAmount")
              ),
            if (iOwe.isNotEmpty)
              (
                "cg-you-owe".tr(namedArgs: {
                  "amount":
                      iOwe.entries.map((e) => money(e.value, e.key)).join(' + ')
                }),
                getColor(context, "expenseAmount")
              ),
          ];
          if (lines.isEmpty) {
            lines.add(("cg-settled-up".tr(), getColor(context, "black")));
          }
          return Padding(
            padding: const EdgeInsetsDirectional.only(
                bottom: 13, start: 13, end: 13),
            child: Tappable(
              onTap: () => pushRoute(context, const CloudGroupsPage()),
              borderRadius: getPlatform() == PlatformOS.isIOS ? 10 : 18,
              color: getColor(context, "standardContainerColor"),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(icon(Icons.groups_rounded, Icons.groups_outlined),
                        color: Theme.of(context).colorScheme.secondary,
                        size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFont(
                            text: "gawa-groups".tr(),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            textColor: getColor(context, "textLight"),
                          ),
                          const SizedBox(height: 4),
                          for (final (String text, Color color) in lines)
                            TextFont(
                              text: text,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              textColor: color,
                              maxLines: 3,
                            ),
                        ],
                      ),
                    ),
                    Icon(
                        icon(Icons.chevron_right_rounded,
                            Icons.chevron_right_outlined),
                        color: getColor(context, "textLight")),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
