import 'package:budget/database/tables.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/navigationFramework.dart';
import 'package:drift/drift.dart' hide Query, Column;
import 'package:flutter/foundation.dart';
Future<dynamic> _noSharedCloudDatabase() async => null;

Future<bool> shareBudget(Budget? budgetToShare, context) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  if (budgetToShare == null) {
    return false;
  }
  final db = await _noSharedCloudDatabase();
  if (db == null) {
    return false;
  }
  return false;
}

Future<bool> removedSharedFromBudget(Budget sharedBudget,
    {bool removeFromServer = true}) async {
  if (appStateSettings["sharedBudgets"] == false) return false;

  List<Transaction> transactionsFromBudget = await database
      .getAllTransactionsBelongingToSharedBudget(sharedBudget.budgetPk);
  List<Transaction> allTransactionsToUpdate = [];
  for (Transaction transactionFromBudget in transactionsFromBudget) {
    allTransactionsToUpdate.add(transactionFromBudget.copyWith(
      sharedKey: Value(null),
      sharedDateUpdated: Value(null),
      sharedStatus: Value(null),
    ));
  }
  await database.updateBatchTransactionsOnly(allTransactionsToUpdate);
  await database.createOrUpdateBudget(
    sharedBudget.copyWith(
      sharedDateUpdated: Value(null),
      sharedKey: Value(null),
      sharedOwnerMember: Value(null),
      sharedMembers: Value(null),
      budgetTransactionFilters: Value(null),
      memberTransactionFilters: Value(null),
    ),
    updateSharedEntry: false,
  );
  return true;
}

Future<bool> leaveSharedBudget(Budget sharedBudget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  await removedSharedFromBudget(sharedBudget, removeFromServer: false);
  return true;
}

Future<bool> addMemberToBudget(
    String sharedKey, String member, Budget budget) async {
  Budget budgetFromDB = await database.getBudgetInstance(budget.budgetPk);
  List<String> memberList = budgetFromDB.sharedMembers ?? [];
  memberList.add(member);
  Set<String> allMembersEver =
      (budgetFromDB.sharedAllMembersEver ?? []).toSet();
  allMembersEver.add(member);
  await database.createOrUpdateBudget(
    budgetFromDB.copyWith(
      sharedMembers: Value(memberList),
      sharedAllMembersEver: Value(
        allMembersEver.toList(),
      ),
    ),
    updateSharedEntry: false,
  );
  return true;
}

Future<bool> removeMemberFromBudget(
    String sharedKey, String member, Budget budget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  Budget budgetFromDB = await database.getBudgetInstance(budget.budgetPk);
  List<String> memberList = budgetFromDB.sharedMembers ?? [];
  memberList.remove(member);
  await database.createOrUpdateBudget(
    budgetFromDB.copyWith(
      sharedMembers: Value(memberList),
    ),
    updateSharedEntry: false,
  );
  return true;
}

Future<dynamic> getMembersFromBudget(String sharedKey, Budget budget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  final db = await _noSharedCloudDatabase();
  if (db == null) {
    return null;
  }
  return null;
}

Future<bool> getCloudBudgets() async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  if (appStateSettings["hasSignedIn"] == false) return false;
  if (errorSigningInDuringCloud == true) return false;
  if (kIsWeb && !entireAppLoaded) return false;
  return false;
}

Future<bool> sendTransactionSet(Transaction transaction, Budget budget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  final db = await _noSharedCloudDatabase();
  if (db == null) {
    Map<dynamic, dynamic> currentSendTransactionsToServerQueue =
        appStateSettings["sendTransactionsToServerQueue"];
    currentSendTransactionsToServerQueue[transaction.transactionPk.toString()] =
        {
      "action": "sendTransactionSet",
      "transactionPk": transaction.transactionPk.toString(),
      "budgetPk": budget.budgetPk.toString(),
    };
    updateSettings(
      "sendTransactionsToServerQueue",
      currentSendTransactionsToServerQueue,
      pagesNeedingRefresh: [],
      updateGlobalState: false,
    );
    return false;
  }
  return false;
}

Future<bool> sendTransactionAdd(Transaction transaction, Budget budget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  final db = await _noSharedCloudDatabase();
  if (db == null) {
    Map<dynamic, dynamic> currentSendTransactionsToServerQueue =
        appStateSettings["sendTransactionsToServerQueue"];
    currentSendTransactionsToServerQueue[transaction.transactionPk.toString()] =
        {
      "action": "sendTransactionAdd",
      "transactionPk": transaction.transactionPk.toString(),
      "budgetPk": budget.budgetPk.toString(),
    };
    updateSettings(
      "sendTransactionsToServerQueue",
      currentSendTransactionsToServerQueue,
      pagesNeedingRefresh: [],
      updateGlobalState: false,
    );
    return false;
  }
  return false;
}

Future<bool> sendTransactionDelete(
    Transaction transaction, Budget budget) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  final db = await _noSharedCloudDatabase();
  if (db == null) {
    Map<dynamic, dynamic> currentSendTransactionsToServerQueue =
        appStateSettings["sendTransactionsToServerQueue"];
    currentSendTransactionsToServerQueue[transaction.transactionPk.toString()] =
        {
      "action": "sendTransactionDelete",
      "transactionSharedKey": transaction.sharedKey.toString(),
      "budgetPk": budget.budgetPk.toString(),
    };
    updateSettings(
      "sendTransactionsToServerQueue",
      currentSendTransactionsToServerQueue,
      pagesNeedingRefresh: [],
      updateGlobalState: false,
    );
    return false;
  }
  return false;
}

Future<bool> syncPendingQueueOnServer() async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  if (appStateSettings["hasSignedIn"] == false) return false;
  if (errorSigningInDuringCloud == true) return false;
  if (kIsWeb && !entireAppLoaded) return false;
  updateSettings("sendTransactionsToServerQueue", {},
      pagesNeedingRefresh: [], updateGlobalState: false);
  return true;
}

Future<bool> updateTransactionOnServerAfterChangingCategoryInformation(
    TransactionCategory category) async {
  if (appStateSettings["sharedBudgets"] == false) return false;
  loadingIndeterminateKey.currentState?.setVisibility(true);
  List<Transaction> sharedTransactionsInCategory =
      await database.getAllTransactionsSharedInCategory(category.categoryPk);

  List<Future> asyncCalls = [];
  for (Transaction transaction in sharedTransactionsInCategory) {
    if (transaction.sharedReferenceBudgetPk != null) {
      Budget budget = await database
          .getBudgetInstance(transaction.sharedReferenceBudgetPk!);
      asyncCalls.add(sendTransactionSet(transaction, budget));
    }
  }
  await Future.wait(asyncCalls);
  loadingIndeterminateKey.currentState?.setVisibility(false);
  return true;
}
