import 'package:budget/struct/settlement_category.dart';

/// Cashew's balance-correction category.
const String balanceCorrectionCategoryPk = "0";

/// Categories whose transactions move money but are neither spending nor income,
/// so they're left out of spending and income totals (budgets, home graphs,
/// wallet and category totals, per-day totals). They still count in the net
/// balance, because the money really moved.
///
/// - Balance correction ("0"): adjusts a wallet to its real balance.
/// - Settlement (`gawa-settlement`): paying back or being paid back by a group
///   member. The expense was already counted when it was shared.
///
/// Settlement stays a normal, visible, editable category: this only affects
/// totals, not the balance-correction-only UI (which still checks "0").
const Set<String> excludedFromTotalsCategoryPks = {
  balanceCorrectionCategoryPk,
  SettlementCategory.categoryPk,
};

bool isExcludedFromTotals(String? categoryPk) =>
    excludedFromTotalsCategoryPks.contains(categoryPk);
