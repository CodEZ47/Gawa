// Plain-words labels shared by the Add expense screens (§9.9).

import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:easy_localization/easy_localization.dart';

/// The primary button's label when it's disabled: what's missing (§9.9).
String issueLabel(EditorIssue issue, String currency) {
  final String amount = money(issue.amountMinor.abs(), currency);
  return switch (issue.kind) {
    IssueKind.noAmount => "cg-enter-an-amount".tr(),
    IssueKind.currencyMismatch =>
      "cg-currency-mismatch".tr(namedArgs: {"currency": currency}),
    IssueKind.noTitle => "cg-add-a-title".tr(),
    IssueKind.nobodyIn => "cg-choose-whos-in".tr(),
    IssueKind.leftToAssign =>
      "cg-left-to-assign".tr(namedArgs: {"amount": amount}),
    IssueKind.overAssigned =>
      "cg-over-the-total".tr(namedArgs: {"amount": amount}),
    IssueKind.percentNot100 => "cg-percent-must-be-100".tr(),
    IssueKind.portionsMissing => "cg-portions-missing".tr(),
    IssueKind.payersLeft =>
      "cg-left-to-assign".tr(namedArgs: {"amount": amount}),
    IssueKind.payersOver =>
      "cg-over-the-total".tr(namedArgs: {"amount": amount}),
    IssueKind.itemsLeft =>
      "cg-left-to-assign".tr(namedArgs: {"amount": amount}),
    IssueKind.itemsOver =>
      "cg-over-the-total".tr(namedArgs: {"amount": amount}),
    IssueKind.noItems => "cg-add-an-item".tr(),
    IssueKind.allPersonal => "cg-all-items-yours".tr(),
    IssueKind.titleNotAllowed => "cg-title-not-allowed".tr(),
    IssueKind.other => issue.message ?? "",
  };
}

/// The summary bar: what this expense means for me, in one sentence.
String summaryLine(ExpenseEditor e, GroupView v) {
  if (e.built == null) return "";
  final int net = e.myNet;
  final String c = e.currency;
  if (net > 0)
    return "cg-you-get-back".tr(namedArgs: {"amount": money(net, c)});
  if (net < 0) {
    if (!e.severalPayers && e.payerId != e.myId) {
      return "cg-you-owe-person".tr(namedArgs: {
        "name": memberName(v, e.payerId),
        "amount": money(-net, c)
      });
    }
    return "cg-you-owe".tr(namedArgs: {"amount": money(-net, c)});
  }
  if (e.myShare == 0) return "cg-you-are-not-in-this".tr();
  return "cg-your-share".tr(namedArgs: {"amount": money(e.myShare, c)});
}
