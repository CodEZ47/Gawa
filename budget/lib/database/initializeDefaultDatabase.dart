import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/struct/settings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/defaultCategories.dart';
import 'package:budget/struct/settlement_category.dart';
import 'package:flutter/material.dart';

//Initialize default values in database
Future<bool> initializeDefaultDatabase() async {
  //Initialize default categories, but not after a backup load
  if (isDatabaseImportedOnThisSession != true &&
      (await database.getAllCategories()).length <= 0) {
    await createDefaultCategories();
  }

  await ensureSettlementCategoryExists();

  if ((await database.getAllWallets()).length <= 0) {
    await database.createOrUpdateWallet(
      defaultWallet(),
      customDateTimeModified: DateTime(0),
    );
  }

  await database.pruneOrphanedSharedExpenses();
  await database.migrateGroupRowIdsToMatchGroupKeys();
  return true;
}

/// Ensures the dedicated category used for group settlement transactions exists.
Future<void> ensureSettlementCategoryExists() async {
  final existing =
      await database.getCategoryInstanceOrNull(SettlementCategory.categoryPk);
  if (existing != null) return;
  await database.createOrUpdateCategory(
    TransactionCategory(
      categoryPk: SettlementCategory.categoryPk,
      name: "default-category-settlement".tr(),
      colour: toHexString(const Color(0xFF1565C0)),
      iconName: "exchange-arrows.png",
      dateCreated: DateTime.now(),
      dateTimeModified: null,
      order: 12,
      income: false,
    ),
    customDateTimeModified: DateTime(0),
    updateSharedEntry: false,
  );
}

Future<bool> createDefaultCategories() async {
  print("Creating default categories");
  for (TransactionCategory category in defaultCategories()) {
    try {
      await database.getCategory(category.categoryPk).$2;
    } catch (e) {
      print(
          e.toString() + " default category does not already exist, creating");
      await database.createOrUpdateCategory(category,
          customDateTimeModified: DateTime(0));
    }
  }
  return true;
}

TransactionWallet defaultWallet() {
  return TransactionWallet(
    walletPk: "0",
    name: "default-account-name".tr(),
    dateCreated: DateTime.now(),
    order: 0,
    currency: getDevicesDefaultCurrencyCode(),
    dateTimeModified: null,
    decimals: 2,
    homePageWidgetDisplay: defaultWalletHomePageWidgetDisplay,
  );
}
