// "Old groups on this phone": the device-only groups from before Gawa groups
// moved online. Read-only (nothing can be added or changed), with a CSV
// export so nothing is lost.

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/legacy_groups_export.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/widgets/util/saveFile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LegacyGroupsPage extends StatelessWidget {
  const LegacyGroupsPage({super.key});

  Future<void> _export(BuildContext context) async {
    final String csv = await legacyGroupsCsv(database);
    if (!context.mounted) return;
    await saveFile(
      boxContext: context,
      dataStore: null,
      dataString: csv,
      fileName:
          "gawa-old-groups-${DateTime.now().toIso8601String().substring(0, 10)}.csv",
      successMessage: "cg-legacy-exported".tr(),
      errorMessage: "cg-something-went-wrong".tr(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LegacyGroupSummary>>(
      future: loadLegacyGroups(database),
      builder: (context, snapshot) {
        final List<LegacyGroupSummary> groups = snapshot.data ?? const [];
        return PageFramework(
          title: "cg-old-groups-title".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          listWidgets: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
              child: TextFont(
                text: "cg-legacy-explainer".tr(),
                fontSize: 15,
                maxLines: 6,
                textColor: getColor(context, "textLight"),
              ),
            ),
            if (groups.isNotEmpty)
              Button(
                label: "cg-legacy-export".tr(),
                icon: Icons.file_download_rounded,
                onTap: () => _export(context),
              ),
            const SizedBox(height: 12),
            for (final LegacyGroupSummary g in groups) _LegacyGroupCard(g),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }
}

class _LegacyGroupCard extends StatelessWidget {
  const _LegacyGroupCard(this.summary);
  final LegacyGroupSummary summary;

  @override
  Widget build(BuildContext context) {
    final Map<String, String> names = {
      for (final m in summary.members) m.id: m.name
    };
    return CgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFont(
              text: summary.group.name,
              fontSize: 18,
              fontWeight: FontWeight.bold),
          const SizedBox(height: 4),
          TextFont(
            text: summary.members.map((m) => m.name).join(", "),
            fontSize: 14,
            maxLines: 3,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 8),
          for (final SharedExpense e in summary.expenses.reversed.take(20))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(
                  child: TextFont(
                    text: "cg-legacy-paid-by".tr(namedArgs: {
                      "who": names[e.payerId] ?? "?",
                      "date": shortDate(e.dateCreated),
                    }),
                    fontSize: 14,
                    maxLines: 2,
                  ),
                ),
                TextFont(
                    text: e.totalAmount
                        .toStringAsFixed(e.totalAmount % 1 == 0 ? 0 : 2),
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
              ]),
            ),
          if (summary.expenses.length > 20)
            TextFont(
              text: "cg-legacy-more"
                  .tr(namedArgs: {"count": "${summary.expenses.length - 20}"}),
              fontSize: 13,
              textColor: getColor(context, "textLight"),
            ),
        ],
      ),
    );
  }
}
