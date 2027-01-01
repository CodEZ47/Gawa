// What the user entered on the Add expense screens (docs/supabase-design.md
// §9.9), and how it becomes the server payload plus the personal-only items
// that stay on the phone (D24, §9.8). Pure: the review screen shows exactly
// what [buildExpense] returns, and the repository sends exactly its payload.

import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/payloads.dart';

/// One line of an itemized bill as entered. For an adjustment (tax, tip,
/// service, discount) with [LineSplit.proportional], [shares] lists who it
/// applies to (usually everyone with items).
class DraftLine {
  const DraftLine({
    required this.id,
    required this.kind,
    required this.split,
    required this.name,
    required this.amountMinor,
    required this.shares,
    this.categoryKey,
    this.localCategoryFk,
  });
  final String id;
  final LineKind kind;
  final LineSplit split;
  final String name;
  final int amountMinor;
  final List<LineShare> shares;
  final String? categoryKey;

  /// For a personal-only item: the local category it's recorded under.
  final String? localCategoryFk;

  DraftLine copyWith({
    String? name,
    int? amountMinor,
    List<LineShare>? shares,
    LineSplit? split,
    String? localCategoryFk,
  }) =>
      DraftLine(
        id: id,
        kind: kind,
        split: split ?? this.split,
        name: name ?? this.name,
        amountMinor: amountMinor ?? this.amountMinor,
        shares: shares ?? this.shares,
        categoryKey: categoryKey,
        localCategoryFk: localCategoryFk ?? this.localCategoryFk,
      );
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.id,
    required this.groupId,
    required this.title,
    required this.currency,
    required this.categoryKey,
    required this.spentAt,
    required this.payers,
    required this.method,
    this.totalMinor = 0,
    this.participants = const [],
    this.lines = const [],
    this.localNote,
  });

  final String id;
  final String groupId;
  final String title;
  final String currency;
  final String categoryKey;
  final DateTime spentAt;

  /// member id → paid. One payer who paid everything: {me: totalMinor}.
  final Map<String, int> payers;
  final SplitMethod method;

  /// The bill total (whole-bill methods).
  final int totalMinor;

  /// Whole-bill split: who's in.
  final List<SplitParticipant> participants;

  /// Itemized split: every line, personal-only ones included.
  final List<DraftLine> lines;

  /// The linked transaction's local note (SMS drafts): never sent, only used
  /// by the title guard.
  final String? localNote;

  bool get itemized => method == SplitMethod.itemized;
}

/// A personal-only item with its share of tax, tip and discount.
class PersonalItem {
  const PersonalItem(
      this.id, this.name, this.amountMinor, this.categoryFk, this.position,
      {int? baseAmountMinor})
      : baseAmountMinor = baseAmountMinor ?? amountMinor;
  final String id;
  final String name;

  /// Including its share of tax, tip and discount.
  final int amountMinor;

  /// As entered.
  final int baseAmountMinor;
  final String? categoryFk;
  final int position;
}

class BuiltExpense {
  const BuiltExpense(this.payload, this.personalItems, this.lineOwed,
      {this.personalAdjustments = const {}});
  final SharedExpensePayload payload;
  final List<PersonalItem> personalItems;

  /// Adjustment line id → (kind, the personal part, negative for a discount).
  /// Kept on the phone so editing rebuilds the bill exactly (§9.8).
  final Map<String, (LineKind, int)> personalAdjustments;

  /// line id → member id → owed (shared lines only), for the cache.
  final Map<String, Map<String, int>> lineOwed;

  int get personalTotal => personalItems.fold(0, (a, p) => a + p.amountMinor);

  /// What the whole bill cost, personal items included.
  int get billTotal => payload.amountMinor + personalTotal;
}

/// Builds the payload. [myMemberId] decides what's personal-only: an item
/// whose only participant is me, when I'm the only payer.
BuiltExpense buildExpense(ExpenseDraft draft, {required String myMemberId}) {
  if (draft.payers.isEmpty || draft.payers.values.any((v) => v <= 0)) {
    throw const SplitException('Choose who paid.');
  }
  final String? onlyPayer =
      draft.payers.length == 1 ? draft.payers.keys.single : null;

  if (!draft.itemized) {
    final Map<String, int> owed = computeWholeBillShares(
        draft.method, draft.totalMinor, draft.participants);
    final int paid = draft.payers.values.fold(0, (a, b) => a + b);
    if (paid != draft.totalMinor) {
      throw SplitException(paid < draft.totalMinor
          ? '${draft.totalMinor - paid} of the bill has no payer'
          : 'Payers add up to more than the bill');
    }
    final bool usesInput = draft.method == SplitMethod.percent ||
        draft.method == SplitMethod.shares;
    return BuiltExpense(
      SharedExpensePayload(
        id: draft.id,
        groupId: draft.groupId,
        title: draft.title.trim(),
        amountMinor: draft.totalMinor,
        currency: draft.currency,
        categoryKey: draft.categoryKey,
        spentAt: draft.spentAt,
        splitMethod: draft.method,
        payers: [
          for (final e in draft.payers.entries) PayloadPayer(e.key, e.value)
        ],
        shares: [
          for (final p in draft.participants)
            PayloadShare(p.memberId, owed[p.memberId]!,
                shareInput: usesInput ? p.shareInput : null),
        ],
        localNote: draft.localNote,
      ),
      const [],
      const {},
    );
  }

  // ---- itemized ----
  bool isPersonal(DraftLine l) =>
      l.kind == LineKind.item &&
      onlyPayer == myMemberId &&
      l.shares.length == 1 &&
      l.shares.single.memberId == myMemberId;

  final List<DraftLine> personalLines = draft.lines.where(isPersonal).toList();
  final List<DraftLine> sharedItems = draft.lines
      .where((l) => l.kind == LineKind.item && !isPersonal(l))
      .toList();
  if (sharedItems.isEmpty) {
    throw const SplitException(
        'Every item is just yours. Record it as a personal expense instead.');
  }
  final int personalItemsTotal =
      personalLines.fold(0, (a, l) => a + l.amountMinor);
  final int sharedItemsTotal = sharedItems.fold(0, (a, l) => a + l.amountMinor);

  // Adjustments: a proportional one is split between the personal and the
  // shared part (§9.8); only the shared part is sent.
  final List<SplitLine> sent = [];
  final Map<String, int> personalAdjustment =
      {}; // sign-adjusted, per adjustment
  final Map<String, LineKind> adjustmentKind = {};
  int position = 0;
  for (final DraftLine l in draft.lines) {
    if (isPersonal(l)) continue;
    int amount = l.amountMinor;
    if (l.kind != LineKind.item && l.split == LineSplit.proportional) {
      final (int personal, int shared) = splitAdjustmentPersonalShared(
          l.amountMinor, personalItemsTotal, sharedItemsTotal);
      personalAdjustment[l.id] =
          l.kind == LineKind.discount ? -personal : personal;
      adjustmentKind[l.id] = l.kind;
      amount = shared;
    }
    if (amount <= 0) continue;
    sent.add(SplitLine(
      id: l.id,
      kind: l.kind,
      split: l.split,
      name: l.name.trim(),
      amountMinor: amount,
      shares: l.shares,
      position: position++,
      categoryKey:
          l.kind == LineKind.item ? (l.categoryKey ?? draft.categoryKey) : null,
    ));
  }

  final ItemizedResult result =
      computeItemizedShares(sent, onlyPayerId: onlyPayer);

  // The personal part of each adjustment goes onto the personal items, in
  // proportion to their amounts.
  final Map<String, int> extra = {for (final l in personalLines) l.id: 0};
  if (personalLines.isNotEmpty) {
    for (final int part in personalAdjustment.values) {
      if (part == 0) continue;
      final Map<String, int> split = allocate(part.abs(),
          {for (final l in personalLines) l.id: l.amountMinor * 10000});
      split.forEach((id, v) => extra[id] = extra[id]! + (part < 0 ? -v : v));
    }
  }

  final Map<String, int> payers = onlyPayer != null
      ? {onlyPayer: result.amountMinor} // personal items aren't on the server
      : draft.payers;
  final int paid = payers.values.fold(0, (a, b) => a + b);
  if (paid != result.amountMinor) {
    throw SplitException(paid < result.amountMinor
        ? '${result.amountMinor - paid} of the bill has no payer'
        : 'Payers add up to more than the bill');
  }

  return BuiltExpense(
    SharedExpensePayload(
      id: draft.id,
      groupId: draft.groupId,
      title: draft.title.trim(),
      amountMinor: result.amountMinor,
      currency: draft.currency,
      categoryKey: draft.categoryKey,
      spentAt: draft.spentAt,
      splitMethod: SplitMethod.itemized,
      payers: [for (final e in payers.entries) PayloadPayer(e.key, e.value)],
      shares: [
        for (final e
            in (result.totals.entries.toList()
              ..sort((a, b) => a.key.compareTo(b.key))))
          PayloadShare(e.key, e.value),
      ],
      items: sent,
      localNote: draft.localNote,
    ),
    [
      for (final (int i, DraftLine l) in personalLines.indexed)
        PersonalItem(l.id, l.name.trim(), l.amountMinor + extra[l.id]!,
            l.localCategoryFk, i,
            baseAmountMinor: l.amountMinor),
    ],
    result.lineOwed,
    personalAdjustments: personalLines.isEmpty
        ? const {}
        : {
            for (final e in personalAdjustment.entries)
              if (e.value != 0) e.key: (adjustmentKind[e.key]!, e.value)
          },
  );
}
