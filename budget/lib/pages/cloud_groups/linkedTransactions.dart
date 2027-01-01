// Personal transactions linked to a group (docs/supabase-design.md §9.3,
// §9.7): the "Shared · group" chip, read-only amounts, and what deleting one
// means (Delete for everyone, or Hide from my ledger).

export 'package:budget/services/linked_transaction_index.dart';

import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/addSharedExpensePage.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:budget/services/linked_transaction_index.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Opens what a linked transaction came from: the shared expense editor, or
/// the group (for payments).
Future<void> openLinkedSource(BuildContext context, LinkedInfo link) async {
  if (link.sourceType == 'expense') {
    await openEditSharedExpense(context,
        groupId: link.groupId, expenseId: link.sourceId);
  } else {
    showMessage("cg-linked-payment".tr(namedArgs: {"group": link.groupName}));
  }
}

/// Deleting a linked transaction (§9.7). null: not linked (delete it as
/// usual); true: handled here; false: cancelled.
Future<bool?> deleteLinkedTransaction(
    BuildContext context, String transactionPk) async {
  final GawaGroups? groups = GawaGroups.instance;
  if (groups == null) return null;
  final LinkedInfo? link =
      (await LinkedTransactionIndex.load(groups.repository.db))[transactionPk];
  if (link == null) return null;
  final SharedLedgerService ledger = groups.repository.ledger;
  if (!link.amountFollowsGroup) {
    // The personal part of a bill, or a line of a deleted expense: an
    // ordinary transaction once unlinked.
    await (groups.repository.db.delete(groups.repository.db.sharedLedgerLinks)
          ..where((t) => t.transactionPk.equals(transactionPk)))
        .go();
    return null;
  }
  if (!context.mounted) return false;
  final dynamic answer = await openPopup(
    context,
    title: "cg-delete-linked-question".tr(),
    description:
        "cg-delete-linked-description".tr(namedArgs: {"group": link.groupName}),
    icon: icon(Icons.delete_rounded, Icons.delete_outline),
    onSubmitLabel: link.sourceType == 'expense'
        ? "cg-delete-for-everyone".tr()
        : "cg-delete-payment-for-everyone".tr(),
    onSubmit: () => popRoute(context, 'everyone'),
    onExtraLabel: "cg-hide-from-my-ledger".tr(),
    onExtra: () => popRoute(context, 'hide'),
    onCancelLabel: "cancel".tr(),
    onCancel: () => popRoute(context),
  );
  if (answer != 'hide' && answer != 'everyone') return false;
  if (answer == 'hide') {
    await runLocal(() => ledger.hide(transactionPk));
  } else {
    final bool ok = await runLocal(() => link.sourceType == 'expense'
        ? groups.repository.deleteExpense(link.sourceId)
        : groups.repository.deleteSettlement(link.sourceId));
    if (ok && link.sourceType == 'expense') {
      showMessage("cg-expense-deleted-short".tr(),
          description: "cg-tap-to-undo".tr(),
          onTap: () =>
              runLocal(() => groups.repository.restoreExpense(link.sourceId)));
    }
  }
  return true;
}

/// Several selected transactions: linked ones are hidden from my ledger (not
/// deleted for everyone); returns the pks left to delete normally.
Future<List<String>> hideLinkedAmong(List<String> transactionPks) async {
  final GawaGroups? groups = GawaGroups.instance;
  if (groups == null) return transactionPks;
  final Map<String, LinkedInfo> links =
      await LinkedTransactionIndex.load(groups.repository.db);
  final List<String> rest = [];
  int hidden = 0;
  for (final String pk in transactionPks) {
    final LinkedInfo? l = links[pk];
    if (l == null) {
      rest.add(pk);
    } else if (!l.amountFollowsGroup) {
      await (groups.repository.db.delete(groups.repository.db.sharedLedgerLinks)
            ..where((t) => t.transactionPk.equals(pk)))
          .go();
      rest.add(pk);
    } else {
      await groups.repository.ledger.hide(pk);
      hidden++;
    }
  }
  if (hidden > 0) {
    showMessage("cg-linked-hidden".tr(namedArgs: {"count": "$hidden"}));
  }
  return rest;
}
