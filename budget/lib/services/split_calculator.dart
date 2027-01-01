// How shares are computed (docs/supabase-design.md §4.7). The server runs the
// same algorithm in private.compute_expense_shares and rejects a save whose
// shares differ, so this preview and the stored split always agree.
//
// Largest remainder, ties to the smaller member id (D23). No floating point:
// weights are scaled to integers (× 10⁴) and the arithmetic uses BigInt.

/// A split input can't be computed; [message] says why in plain words.
class SplitException implements Exception {
  const SplitException(this.message);
  final String message;
  @override
  String toString() => 'SplitException($message)';
}

/// A weight (portions, percent) as an integer scaled by 10⁴, the way the
/// server rounds it: `round(weight * 10000)`.
int scaleWeight(num weight) => (weight * 10000).round();

/// Parses a decimal string with at most 4 decimals exactly ("1.5" → 15000).
int scaleWeightString(String weight) {
  final List<String> parts = weight.trim().split('.');
  final String whole = parts[0].isEmpty ? '0' : parts[0];
  final String fraction =
      (parts.length > 1 ? parts[1] : '').padRight(4, '0').substring(0, 4);
  return int.parse(whole) * 10000 + int.parse(fraction);
}

/// Divides [amount] (≥ 0) among members by scaled integer [weights] (> 0).
/// Member ids compare as lowercase canonical UUID strings, the same as
/// Postgres's uuid order.
Map<String, int> allocate(int amount, Map<String, int> weights) {
  if (weights.isEmpty) throw const SplitException('Nobody to split between.');
  if (weights.values.any((w) => w <= 0)) {
    throw const SplitException('Every weight must be more than 0.');
  }
  final BigInt a = BigInt.from(amount);
  final BigInt total =
      weights.values.fold(BigInt.zero, (sum, w) => sum + BigInt.from(w));
  final List<_Part> parts = [
    for (final MapEntry<String, int> entry in weights.entries)
      _Part(
        entry.key,
        (a * BigInt.from(entry.value)) ~/ total,
        (a * BigInt.from(entry.value)).remainder(total),
      ),
  ];
  BigInt leftOver = a - parts.fold(BigInt.zero, (sum, p) => sum + p.base);
  final List<_Part> byRemainder = [...parts]..sort((x, y) {
      final int byRem = y.remainder.compareTo(x.remainder);
      return byRem != 0
          ? byRem
          : x.memberId.toLowerCase().compareTo(y.memberId.toLowerCase());
    });
  final Map<String, int> result = {
    for (final _Part p in parts) p.memberId: p.base.toInt()
  };
  for (final _Part p in byRemainder) {
    if (leftOver <= BigInt.zero) break;
    result[p.memberId] = result[p.memberId]! + 1;
    leftOver -= BigInt.one;
  }
  return result;
}

class _Part {
  _Part(this.memberId, this.base, this.remainder);
  final String memberId;
  final BigInt base;
  final BigInt remainder;
}

/// equal | exact | percent | shares
enum SplitMethod { equal, exact, percent, shares, itemized }

SplitMethod splitMethodFromName(String name) =>
    SplitMethod.values.firstWhere((m) => m.name == name,
        orElse: () => SplitMethod.equal);

/// One person in a whole-bill split. [shareInput] is the percent (0–100) or
/// the portions weight; [exactMinor] the amount for an exact split.
class SplitParticipant {
  const SplitParticipant(this.memberId, {this.shareInput, this.exactMinor});
  final String memberId;
  final double? shareInput;
  final int? exactMinor;
}

/// A whole-bill split (not itemized): each member's owed amount.
Map<String, int> computeWholeBillShares(
  SplitMethod method,
  int amountMinor,
  List<SplitParticipant> participants,
) {
  if (participants.isEmpty) {
    throw const SplitException('Choose who is in.');
  }
  switch (method) {
    case SplitMethod.equal:
      return allocate(amountMinor, {for (final p in participants) p.memberId: 10000});
    case SplitMethod.exact:
      final int sum =
          participants.fold(0, (total, p) => total + (p.exactMinor ?? 0));
      if (participants.any((p) => p.exactMinor == null || p.exactMinor! < 0)) {
        throw const SplitException('Enter an amount for everyone.');
      }
      if (sum != amountMinor) {
        throw SplitException(sum < amountMinor
            ? '${amountMinor - sum} left to assign'
            : '${sum - amountMinor} over the total');
      }
      return {for (final p in participants) p.memberId: p.exactMinor!};
    case SplitMethod.percent:
    case SplitMethod.shares:
      if (participants.any((p) => (p.shareInput ?? 0) <= 0)) {
        throw const SplitException('Everyone needs more than 0.');
      }
      if (method == SplitMethod.percent) {
        final int total = participants.fold(
            0, (sum, p) => sum + scaleWeight(p.shareInput!));
        if (total != 100 * 10000) {
          throw const SplitException('Percentages must add up to 100.');
        }
      }
      return allocate(amountMinor,
          {for (final p in participants) p.memberId: scaleWeight(p.shareInput!)});
    case SplitMethod.itemized:
      throw const SplitException('Use computeItemizedShares for items.');
  }
}

/// item | tax | tip | service | discount
enum LineKind { item, tax, tip, service, discount }

/// equal | shares | exact | proportional
enum LineSplit { equal, shares, exact, proportional }

class LineShare {
  const LineShare(this.memberId, {this.weight, this.exactMinor});
  final String memberId;

  /// Portions, for a `shares` line only.
  final double? weight;

  /// For an `exact` line only.
  final int? exactMinor;
}

/// One line of an itemized bill: an item or an adjustment (tax, tip, service,
/// discount).
class SplitLine {
  const SplitLine({
    required this.id,
    required this.kind,
    required this.split,
    required this.name,
    required this.amountMinor,
    required this.shares,
    this.position = 0,
    this.categoryKey,
  });
  final String id;
  final LineKind kind;
  final LineSplit split;
  final String name;
  final int amountMinor;
  final List<LineShare> shares;
  final int position;
  final String? categoryKey;
}

class ItemizedResult {
  const ItemizedResult(this.lineOwed, this.totals);

  /// line id → member id → owed.
  final Map<String, Map<String, int>> lineOwed;

  /// member id → total owed (items + tax/tip/service − discount).
  final Map<String, int> totals;

  /// The expense amount these lines make up.
  int get amountMinor => totals.values.fold(0, (a, b) => a + b);
}

/// An itemized split, exactly as the server computes it (§4.7): items first,
/// then adjustment lines in position order; proportional lines follow the
/// participants' item subtotals.
///
/// With [onlyPayerId] (the expense's only payer), a line where nobody but that
/// payer owes anything is personal-only and is rejected (D24): such lines stay
/// on the phone and must never be sent.
ItemizedResult computeItemizedShares(List<SplitLine> lines,
    {String? onlyPayerId}) {
  if (!lines.any((l) => l.kind == LineKind.item)) {
    throw const SplitException('Add at least one item.');
  }
  final List<SplitLine> ordered = [...lines]..sort((a, b) {
      final int byKind = (a.kind == LineKind.item ? 0 : 1)
          .compareTo(b.kind == LineKind.item ? 0 : 1);
      if (byKind != 0) return byKind;
      final int byPos = a.position.compareTo(b.position);
      return byPos != 0 ? byPos : a.id.compareTo(b.id);
    });
  final Map<String, Map<String, int>> lineOwed = {};
  final Map<String, int> subtotals = {};

  for (final SplitLine line in ordered) {
    if (line.shares.isEmpty) {
      throw SplitException('Choose who is in for "${line.name}".');
    }
    if (line.kind == LineKind.item && line.split == LineSplit.proportional) {
      throw const SplitException(
          'Only tax, tip, service and discounts can follow what each person had.');
    }
    final Map<String, int> owed;
    switch (line.split) {
      case LineSplit.exact:
        if (line.shares.any((s) => s.exactMinor == null || s.exactMinor! < 0)) {
          throw SplitException('Enter an amount for everyone in "${line.name}".');
        }
        final int sum =
            line.shares.fold(0, (total, s) => total + s.exactMinor!);
        if (sum != line.amountMinor) {
          throw SplitException(
              'The amounts for "${line.name}" must add up to its price.');
        }
        owed = {for (final s in line.shares) s.memberId: s.exactMinor!};
      case LineSplit.equal:
        owed = allocate(line.amountMinor,
            {for (final s in line.shares) s.memberId: 10000});
      case LineSplit.shares:
        if (line.shares.any((s) => (s.weight ?? 0) <= 0)) {
          throw SplitException(
              'Everyone in "${line.name}" needs more than 0 portions.');
        }
        owed = allocate(line.amountMinor,
            {for (final s in line.shares) s.memberId: scaleWeight(s.weight!)});
      case LineSplit.proportional:
        final Map<String, int> weights = {
          for (final s in line.shares)
            if ((subtotals[s.memberId] ?? 0) > 0)
              s.memberId: subtotals[s.memberId]!,
        };
        if (weights.isEmpty) {
          throw SplitException(
              '"${line.name}" follows what each person had, but they had nothing.');
        }
        // Weights are whole minor units, scaled like the server's numeric.
        owed = {
          for (final s in line.shares) s.memberId: 0,
          ...allocate(line.amountMinor,
              {for (final e in weights.entries) e.key: e.value * 10000}),
        };
    }
    lineOwed[line.id] = owed;
    if (line.kind == LineKind.item) {
      owed.forEach((member, amount) =>
          subtotals[member] = (subtotals[member] ?? 0) + amount);
    }
  }

  if (onlyPayerId != null) {
    for (final SplitLine line in lines) {
      final bool someoneElseOwes = lineOwed[line.id]!
          .entries
          .any((e) => e.value > 0 && e.key != onlyPayerId);
      if (!someoneElseOwes) {
        throw SplitException(
            '"${line.name}" is only yours, so it stays on your phone.');
      }
    }
  }

  final Map<String, int> totals = {};
  for (final SplitLine line in lines) {
    final int sign = line.kind == LineKind.discount ? -1 : 1;
    lineOwed[line.id]!.forEach((member, amount) =>
        totals[member] = (totals[member] ?? 0) + sign * amount);
  }
  if (totals.values.any((t) => t < 0)) {
    throw const SplitException("A discount can't be more than what someone had.");
  }
  return ItemizedResult(lineOwed, totals);
}

/// Splits a whole-bill adjustment (tax, tip, discount) between the personal
/// and shared parts of a bill, in proportion to their item totals (§9.8). On a
/// tie the shared part gets the extra unit. Returns (personal, shared).
(int, int) splitAdjustmentPersonalShared(
    int amountMinor, int personalItemsMinor, int sharedItemsMinor) {
  if (personalItemsMinor <= 0) return (0, amountMinor);
  if (sharedItemsMinor <= 0) return (amountMinor, 0);
  // "0…" sorts before "1…", so the shared part wins ties.
  final Map<String, int> parts = allocate(amountMinor, {
    '0-shared': sharedItemsMinor * 10000,
    '1-personal': personalItemsMinor * 10000,
  });
  return (parts['1-personal']!, parts['0-shared']!);
}
