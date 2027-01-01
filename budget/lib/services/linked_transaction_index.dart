// Which personal transactions are linked to a group, kept current from the
// cache (docs/supabase-design.md §9.3): for the "Shared · group" chip and the
// read-only amount.

import 'dart:async';

import 'package:budget/database/tables.dart';
import 'package:budget/services/shared_ledger_service.dart';
import 'package:flutter/foundation.dart';

class LinkedInfo {
  const LinkedInfo({
    required this.transactionPk,
    required this.role,
    required this.sourceType,
    required this.sourceId,
    required this.groupId,
    required this.groupName,
  });
  final String transactionPk;
  final String role;
  final String sourceType; // expense | settlement
  final String sourceId;
  final String groupId;
  final String groupName;

  /// Share, clearing, settlement and forgiveness lines follow the group; only
  /// the personal part of a bill is an ordinary expense of mine.
  bool get amountFollowsGroup => role != LedgerRole.personalPart;
}

/// transaction pk → link, kept current from the cache (for the chips).
class LinkedTransactionIndex {
  LinkedTransactionIndex._();
  static final LinkedTransactionIndex instance = LinkedTransactionIndex._();

  final ValueNotifier<Map<String, LinkedInfo>> links = ValueNotifier(const {});
  StreamSubscription<void>? _sub;

  void start(FinanceDatabase db) {
    _sub ??= db
        .customSelect('SELECT 1', readsFrom: {
          db.sharedLedgerLinks,
          db.cloudExpenses,
          db.cloudSettlements,
          db.cloudGroups,
        })
        .watch()
        .asyncMap((_) => load(db))
        .listen((value) => links.value = value);
  }

  static Future<Map<String, LinkedInfo>> load(FinanceDatabase db) async {
    final List<SharedLedgerLink> rows =
        await db.select(db.sharedLedgerLinks).get();
    if (rows.isEmpty) return const {};
    final Map<String, String> groupOfExpense = {
      for (final e in await db.select(db.cloudExpenses).get()) e.id: e.groupId
    };
    final Map<String, String> groupOfSettlement = {
      for (final s in await db.select(db.cloudSettlements).get())
        s.id: s.groupId
    };
    final Map<String, String> groupName = {
      for (final g in await db.select(db.cloudGroups).get()) g.id: g.name
    };
    final Map<String, LinkedInfo> out = {};
    for (final SharedLedgerLink l in rows) {
      if (l.hiddenByUser) continue;
      final String? groupId = l.sourceType == 'settlement'
          ? groupOfSettlement[l.sourceId]
          : groupOfExpense[l.sourceId];
      if (groupId == null) continue;
      out[l.transactionPk] = LinkedInfo(
        transactionPk: l.transactionPk,
        role: l.role,
        sourceType: l.sourceType,
        sourceId: l.sourceId,
        groupId: groupId,
        groupName: groupName[groupId] ?? '',
      );
    }
    return out;
  }

  LinkedInfo? of(String transactionPk) => links.value[transactionPk];
}
