// Categories for group expenses (§4.2): which of my own categories my share
// of a group expense is recorded under, per shared category. Only on this
// phone; other members choose their own.

import 'package:budget/colors.dart';
import 'package:budget/database/cloud_tables.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/supabase/payloads.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectCategory.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SharedCategoryMappingPage extends StatelessWidget {
  const SharedCategoryMappingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      title: "cg-categories-for-groups".tr(),
      dragDownToDismiss: true,
      horizontalPaddingConstrained: true,
      getExtraHorizontalPadding: (_) => 13,
      listWidgets: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
          child: TextFont(
            text: "cg-categories-explainer".tr(),
            fontSize: 15,
            maxLines: 5,
            textColor: getColor(context, "textLight"),
          ),
        ),
        StreamBuilder<List<SharedCategoryMapping>>(
          stream: database.select(database.sharedCategoryMap).watch(),
          builder: (context, snapshot) {
            final Map<String, String> mapped = {
              for (final m in snapshot.data ?? const <SharedCategoryMapping>[])
                m.categoryKey: m.localCategoryPk
            };
            return Column(children: [
              for (final key in kSharedCategoryKeys)
                _Row(
                  categoryKey: key,
                  localCategoryPk:
                      mapped[key] ?? kDefaultSharedCategoryPks[key],
                ),
            ]);
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.categoryKey, required this.localCategoryPk});
  final String categoryKey;
  final String? localCategoryPk;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TransactionCategory?>(
      future: localCategoryPk == null
          ? Future.value(null)
          : database.getCategoryInstanceOrNull(localCategoryPk!),
      builder: (context, snapshot) {
        final String current =
            snapshot.data?.name ?? "cg-group-expenses-category".tr();
        return Tappable(
          borderRadius: 14,
          color: Colors.transparent,
          onTap: () => _pick(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(children: [
                Expanded(
                  child: TextFont(
                      text: categoryKeyLabel(categoryKey), fontSize: 16),
                ),
                Flexible(
                  child: TextFont(
                    text: current,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    maxLines: 2,
                    textAlign: TextAlign.end,
                  ),
                ),
                Icon(
                    icon(Icons.chevron_right_rounded,
                        Icons.chevron_right_outlined),
                    color: getColor(context, "textLight")),
              ]),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context) async {
    await openBottomSheet(
      context,
      PopupFramework(
        title: categoryKeyLabel(categoryKey),
        child: SelectCategory(
          selectedCategory: null,
          addButton: false,
          setSelectedCategory: (TransactionCategory category) async {
            await database
                .into(database.sharedCategoryMap)
                .insertOnConflictUpdate(SharedCategoryMapCompanion.insert(
                    categoryKey: categoryKey,
                    localCategoryPk: category.categoryPk));
          },
          next: () => popRoute(context),
        ),
      ),
    );
  }
}
