import 'dart:convert';

import 'package:budget/database/tables.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:drift/drift.dart';

/// Parses [SharedExpense.splitsJson] and computes balances using a gross owed
/// matrix with per-pair netting (supports any member as payer).
class GroupBalanceLogic {
  GroupBalanceLogic._();

  static const double eps = 0.009;

  static bool splitSettled(Map<dynamic, dynamic> e) {
    final s = e['settled'];
    if (s == true || s == 1) return true;
    return false;
  }

  /// `gross[debtor][creditor]` = total unsettled amount **debtor** owes **creditor**
  /// from all [groupExpenses] (each non-payer line → payer).
  static Map<String, Map<String, double>> buildGrossOwedMatrix(
    Iterable<SharedExpense> groupExpenses,
  ) {
    final gross = <String, Map<String, double>>{};
    void addOwed(String debtor, String creditor, double amt) {
      if (amt <= eps) return;
      gross.putIfAbsent(debtor, () => {});
      final m = gross[debtor]!;
      m[creditor] = (m[creditor] ?? 0) + amt;
    }

    for (final se in groupExpenses) {
      final payerId = se.payerId;
      List<dynamic> splits;
      try {
        splits = json.decode(se.splitsJson) as List<dynamic>;
      } catch (_) {
        continue;
      }
      for (final raw in splits) {
        if (raw is! Map) continue;
        if (splitSettled(raw)) continue;
        final memberId = raw['memberId']?.toString();
        if (memberId == null || memberId == payerId) continue;
        final amount = (raw['amount'] as num?)?.toDouble() ?? 0;
        addOwed(memberId, payerId, amount);
      }
    }
    return gross;
  }

  /// After netting reciprocal A↔B flows: **positive** ⇒ [other] owes [me] net.
  static double netVersus(
    String me,
    String other,
    Map<String, Map<String, double>> gross,
  ) {
    if (me == other) return 0;
    final iOweOther = gross[me]?[other] ?? 0;
    final otherOwesMe = gross[other]?[me] ?? 0;
    return otherOwesMe - iOweOther;
  }

  /// Sum of [memberId]'s unsettled split lines (any payer), across all lines.
  static double totalUnsettledForMemberInGroup(
    String memberId,
    Iterable<SharedExpense> groupExpenses,
  ) {
    double sum = 0;
    for (final se in groupExpenses) {
      List<dynamic> splits;
      try {
        splits = json.decode(se.splitsJson) as List<dynamic>;
      } catch (_) {
        continue;
      }
      for (final raw in splits) {
        if (raw is! Map) continue;
        if (raw['memberId']?.toString() != memberId) continue;
        if (splitSettled(raw)) continue;
        sum += (raw['amount'] as num?)?.toDouble() ?? 0;
      }
    }
    return sum;
  }

  static double reimbursableOwedToMe({
    required String me,
    required Iterable<GroupMember> membersInGroup,
    required Iterable<SharedExpense> groupExpenses,
  }) {
    final gross = buildGrossOwedMatrix(groupExpenses);
    double t = 0;
    for (final m in membersInGroup) {
      if (m.id == me) continue;
      final n = netVersus(me, m.id, gross);
      if (n > eps) t += n;
    }
    return t;
  }

  static double totalYouOweOthers({
    required String me,
    required Iterable<GroupMember> membersInGroup,
    required Iterable<SharedExpense> groupExpenses,
  }) {
    final gross = buildGrossOwedMatrix(groupExpenses);
    double t = 0;
    for (final m in membersInGroup) {
      if (m.id == me) continue;
      final n = netVersus(me, m.id, gross);
      if (n < -eps) t += -n;
    }
    return t;
  }

  /// True when no member is owed money and no member owes money (same bar as the
  /// per-member balance cards, applied to everyone).
  static bool isGroupFullySettledForSoftDisable({
    required Iterable<GroupMember> members,
    required Iterable<SharedExpense> groupExpenses,
  }) {
    for (final m in members) {
      if (reimbursableOwedToMe(
            me: m.id,
            membersInGroup: members,
            groupExpenses: groupExpenses,
          ) >
          eps) {
        return false;
      }
      if (totalYouOweOthers(
            me: m.id,
            membersInGroup: members,
            groupExpenses: groupExpenses,
          ) >
          eps) {
        return false;
      }
    }
    return true;
  }

  /// Applies a **partial or full** payment for [memberId]'s unsettled shares in [groupId]:
  /// each unsettled line is multiplied by `(1 - pay/totalUnsettled)`; lines that reach
  /// ~0 are marked `settled: true`. Inserts a settlement [Transaction] with [categoryFk].
  static Future<void> applyMemberSettlement({
    required String groupId,
    required String memberId,
    required double paymentAmount,
    required String categoryFk,
    required String settlementTitle,
    required String settlementNote,
    required bool income,
  }) async {
    final groupRow = await (database.select(database.groups)
          ..where((g) => g.id.equals(groupId)))
        .getSingleOrNull();
    if (groupRow?.disabledAt != null) return;

    final expenses = await database.getSharedExpensesForGroupId(groupId);
    final totalUnsettled = totalUnsettledForMemberInGroup(memberId, expenses);
    if (totalUnsettled <= eps) return;

    final pay = paymentAmount.clamp(0.0, totalUnsettled);
    if (pay <= eps) return;

    final factor = 1.0 - (pay / totalUnsettled);
    final nowIso = DateTime.now().toUtc().toIso8601String();

    for (final se in expenses) {
      List<dynamic> rawList;
      try {
        rawList = json.decode(se.splitsJson) as List<dynamic>;
      } catch (_) {
        continue;
      }
      var changed = false;
      final next = <Map<String, dynamic>>[];
      for (final e in rawList) {
        if (e is! Map) continue;
        final map = Map<String, dynamic>.from(
            e.map((k, v) => MapEntry(k.toString(), v)));
        final mid = map['memberId']?.toString();
        if (mid != memberId || splitSettled(map)) {
          next.add(map);
          continue;
        }
        final a = (map['amount'] as num?)?.toDouble() ?? 0;
        if (a <= eps) {
          next.add(map);
          continue;
        }
        final newA = a * factor;
        if (newA <= eps) {
          map['amount'] = 0.0;
          map['settled'] = true;
          map['settledAt'] = nowIso;
        } else {
          map['amount'] = newA;
        }
        changed = true;
        next.add(map);
      }
      if (changed) {
        await (database.update(database.sharedExpenses)
              ..where((t) => t.id.equals(se.id)))
            .write(
          SharedExpensesCompanion(
            splitsJson: Value(json.encode(next)),
            dateTimeModified: Value(DateTime.now()),
          ),
        );
      }
    }

    final walletPk = appStateSettings["selectedWalletPk"] as String? ?? '';
    final signedAmount = income ? pay : -pay;

    final tx = Transaction(
      transactionPk: '-1',
      name: settlementTitle,
      amount: signedAmount,
      note: settlementNote,
      categoryFk: categoryFk,
      walletFk: walletPk,
      dateCreated: DateTime.now(),
      dateTimeModified: null,
      income: income,
      periodLength: 1,
      reoccurrence: BudgetReoccurence.monthly,
      upcomingTransactionNotification: null,
      type: null,
      paid: true,
      createdAnotherFutureTransaction: false,
      skipPaid: true,
      transactionOwnerEmail: appStateSettings["currentUserEmail"],
    );

    await database.createOrUpdateTransaction(
      tx,
      insert: true,
      updateSharedEntry: false,
    );
  }
}
