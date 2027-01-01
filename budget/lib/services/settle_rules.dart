// Who may record which settlement, and for how much (docs/supabase-design.md
// §4.6 save_settlement, §5.4). The server enforces the same rules; the app
// checks first so the button can say why instead of failing.

import 'package:budget/database/tables.dart';
import 'package:budget/services/group_balances.dart';
import 'package:budget/services/groups_repository.dart';

CloudGroupMember? _member(GroupView v, String id) => v.member(id);

bool _isPlaceholder(GroupView v, String id) {
  final CloudGroupMember? m = _member(v, id);
  return m != null && m.userId == null;
}

/// A payment from [from] to [to]: the payer, the receiver, or an admin.
bool canRecordPayment(GroupView v, String from, String to) =>
    v.canWrite && (v.isAdmin || v.myId == from || v.myId == to);

/// A forgiveness: only the creditor, or the owner/an admin on behalf of a
/// placeholder creditor, never for their own debt (D19).
bool canForgive(GroupView v,
    {required String debtor, required String creditor}) {
  if (!v.canWrite) return false;
  if (creditor == v.myId) return true;
  return v.isAdmin && _isPlaceholder(v, creditor) && debtor != v.myId;
}

int _direct(GroupView v, String from, String to) {
  for (final Debt d in v.directDebts) {
    if (d.from == from && d.to == to) return d.amountMinor;
  }
  return 0;
}

/// The most a payment from [from] to [to] can be (§4.6): the direct debt, or
/// with simplified debts also min(what [from] owes overall, what [to] is owed
/// overall).
int maxPayment(GroupView v, String from, String to) {
  final int pair = _direct(v, from, to);
  if (!v.group.simplifyDebts) return pair;
  final Map<String, int> nets = v.nets;
  final int owes = -(nets[from] ?? 0);
  final int owed = nets[to] ?? 0;
  final int simplified = owes > 0 && owed > 0 ? (owes < owed ? owes : owed) : 0;
  return pair > simplified ? pair : simplified;
}

/// Forgiveness only clears a direct debt.
int maxForgiveness(GroupView v, String debtor, String creditor) =>
    _direct(v, debtor, creditor);

/// Debts I can record a payment for (the settle-up suggestions).
List<Debt> payableDebts(GroupView v) => [
      for (final Debt d in v.suggestions)
        if (canRecordPayment(v, d.from, d.to)) d
    ];

/// Direct debts I can forgive.
List<Debt> forgivableDebts(GroupView v) => [
      for (final Debt d in v.directDebts)
        if (canForgive(v, debtor: d.from, creditor: d.to)) d
    ];

/// Leaving or removal is blocked until the member's net is 0 (D7).
bool canLeaveWithBalance(GroupView v, String memberId) =>
    (v.nets[memberId] ?? 0) == 0;
