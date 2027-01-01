// Balances (docs/supabase-design.md §6), computed on the device from the cache
// plus unsent changes, so they work offline.
//
// net = Σ paid − Σ owed + Σ settlements made − Σ settlements received.
// Positive: the group owes you. Forgiveness counts like a payment.

/// What the balance functions need from a (live, not deleted) expense.
class BalanceExpense {
  const BalanceExpense({required this.paid, required this.owed});

  /// member id → paid_minor
  final Map<String, int> paid;

  /// member id → owed_minor
  final Map<String, int> owed;
}

/// A payment or forgiveness: [from] (the debtor) to [to] (the creditor).
class BalanceSettlement {
  const BalanceSettlement(
      {required this.from, required this.to, required this.amountMinor});
  final String from;
  final String to;
  final int amountMinor;
}

/// §6.1: each member's net.
Map<String, int> memberNets(
    Iterable<BalanceExpense> expenses, Iterable<BalanceSettlement> settlements) {
  final Map<String, int> nets = {};
  void add(String member, int amount) =>
      nets[member] = (nets[member] ?? 0) + amount;
  for (final BalanceExpense e in expenses) {
    e.paid.forEach(add);
    e.owed.forEach((m, v) => add(m, -v));
  }
  for (final BalanceSettlement s in settlements) {
    add(s.from, s.amountMinor);
    add(s.to, -s.amountMinor);
  }
  return nets;
}

/// A debt between two people: [from] owes [to] [amountMinor].
class Debt {
  const Debt(this.from, this.to, this.amountMinor);
  final String from;
  final String to;
  final int amountMinor;

  @override
  bool operator ==(Object other) =>
      other is Debt &&
      other.from == from &&
      other.to == to &&
      other.amountMinor == amountMinor;

  @override
  int get hashCode => Object.hash(from, to, amountMinor);

  @override
  String toString() => 'Debt($from → $to: $amountMinor)';
}

/// §6.2: direct debts between pairs. Within each expense, whoever paid less
/// than their share owes whoever paid more, in proportion to how much more
/// each paid; settlements reduce the debt between the two people directly.
/// Pair amounts are rounded once at the end (at most 1 minor unit off).
List<Debt> pairDebts(
    Iterable<BalanceExpense> expenses, Iterable<BalanceSettlement> settlements) {
  // key "a|b" with a < b → amount a owes b (negative: b owes a), as a fraction
  // kept exact with a common denominator per flow.
  final Map<String, double> aOwesB = {};
  void flow(String debtor, String creditor, double amount) {
    final bool ordered = debtor.compareTo(creditor) < 0;
    final String key = ordered ? '$debtor|$creditor' : '$creditor|$debtor';
    aOwesB[key] = (aOwesB[key] ?? 0) + (ordered ? amount : -amount);
  }

  for (final BalanceExpense e in expenses) {
    final Map<String, int> net = {};
    e.paid.forEach((m, v) => net[m] = (net[m] ?? 0) + v);
    e.owed.forEach((m, v) => net[m] = (net[m] ?? 0) - v);
    final int totalPositive =
        net.values.where((v) => v > 0).fold(0, (a, b) => a + b);
    if (totalPositive == 0) continue;
    for (final MapEntry<String, int> d in net.entries.where((x) => x.value < 0)) {
      for (final MapEntry<String, int> c
          in net.entries.where((x) => x.value > 0)) {
        flow(d.key, c.key, (-d.value) * c.value / totalPositive);
      }
    }
  }
  for (final BalanceSettlement s in settlements) {
    // A payment from the debtor reduces what they owe: a flow the other way.
    flow(s.to, s.from, s.amountMinor.toDouble());
  }

  final List<Debt> debts = [];
  aOwesB.forEach((key, amount) {
    final int rounded = amount.round();
    if (rounded == 0) return;
    final List<String> pair = key.split('|');
    debts.add(rounded > 0
        ? Debt(pair[0], pair[1], rounded)
        : Debt(pair[1], pair[0], -rounded));
  });
  debts.sort((x, y) {
    final int byFrom = x.from.compareTo(y.from);
    return byFrom != 0 ? byFrom : x.to.compareTo(y.to);
  });
  return debts;
}

/// §6.3: fewest transfers that settle every net (greedy minimum cash flow).
/// The largest debtor pays the largest creditor min(|debt|, credit); ties go
/// to the smaller member id, so every device agrees. At most n − 1 transfers.
List<Debt> simplifyDebts(Map<String, int> nets) {
  final Map<String, int> remaining = Map.of(nets)
    ..removeWhere((_, v) => v == 0);
  final List<Debt> transfers = [];
  while (true) {
    String? debtor;
    String? creditor;
    for (final MapEntry<String, int> e in remaining.entries) {
      if (e.value < 0 &&
          (debtor == null ||
              e.value < remaining[debtor]! ||
              (e.value == remaining[debtor]! && e.key.compareTo(debtor) < 0))) {
        debtor = e.key;
      }
      if (e.value > 0 &&
          (creditor == null ||
              e.value > remaining[creditor]! ||
              (e.value == remaining[creditor]! &&
                  e.key.compareTo(creditor) < 0))) {
        creditor = e.key;
      }
    }
    if (debtor == null || creditor == null) break;
    final int amount = (-remaining[debtor]!) < remaining[creditor]!
        ? -remaining[debtor]!
        : remaining[creditor]!;
    transfers.add(Debt(debtor, creditor, amount));
    remaining[debtor] = remaining[debtor]! + amount;
    remaining[creditor] = remaining[creditor]! - amount;
    remaining.removeWhere((_, v) => v == 0);
  }
  return transfers;
}

/// What [me] owes ([-]) or is owed ([+]) by each other member, for the
/// group's settle-up suggestions: simplified transfers when [simplify] is on,
/// otherwise the direct pair debts (§6.3).
List<Debt> settleUpSuggestions({
  required bool simplify,
  required Iterable<BalanceExpense> expenses,
  required Iterable<BalanceSettlement> settlements,
}) =>
    simplify
        ? simplifyDebts(memberNets(expenses, settlements))
        : pairDebts(expenses, settlements);
