// The one door between the app and Gawa's server (docs/supabase-design.md §2.3).
//
// Every request goes through [SupabaseGateway]. Payloads are built field by
// field (payloads.dart); nothing here serialises a local row. The privacy test
// swaps in a recording gateway and checks every call (§2.4).

/// RPCs the app may call. Anything else is refused before it leaves the phone.
const Set<String> kAllowedRpcs = {
  'create_group',
  'save_expense',
  'delete_expense',
  'restore_expense',
  'revert_expense',
  'save_settlement',
  'delete_settlement',
  'leave_group',
  'remove_member',
  'set_member_role',
  'archive_group',
  'unarchive_group',
  'create_invite',
  'preview_invite',
  'accept_invite',
  'revoke_invite',
  'sync_pull',
  'sync_pull_group',
};

/// The only direct table writes: adding and renaming a placeholder member
/// (RLS: members may add placeholders, §5.4), and an admin's group settings
/// (RLS groups_update + the column grant). Everything else is an RPC.
const Set<String> kAllowedTableWrites = {
  'group_members.insert(id, group_id, display_name)',
  'group_members.update(display_name)',
  'groups.update(name, simplify_debts)',
};

/// A server or network error. [code] is the Postgres error code when the
/// server answered (e.g. 42501, 23514, 22023, 54000).
class GatewayException implements Exception {
  const GatewayException(this.message,
      {this.code, this.hint, this.details, this.network = false});

  final String message;
  final String? code;
  final String? hint;
  final String? details;

  /// No answer from the server (offline, timeout, 5xx): retry later.
  final bool network;

  /// The session expired or was revoked: sign in again.
  bool get sessionExpired =>
      code == 'PGRST301' || code == 'PGRST303' || code == '401';

  /// The server refused the change itself; retrying won't help.
  bool get permanent =>
      !network &&
      !sessionExpired &&
      const {'42501', '23514', '22023', '23503', '54000', 'P0001', '22P02'}
          .contains(code);

  @override
  String toString() => 'GatewayException($code: $message)';
}

abstract class GatewaySubscription {
  Future<void> cancel();
}

abstract class SupabaseGateway {
  /// The signed-in user's id, or null.
  String? get currentUserId;

  /// Calls an allowlisted RPC; returns its JSON object answer.
  Future<Map<String, dynamic>> rpc(String name, Map<String, dynamic> params);

  Future<void> insertPlaceholderMember({
    required String id,
    required String groupId,
    required String displayName,
  });

  Future<void> renameMember({required String id, required String displayName});

  /// An admin's group settings: the name and "simplify debts" (§6.3). Throws
  /// GatewayException 42501 when nothing was updated (not an admin).
  Future<void> updateGroup(
      {required String id, String? name, bool? simplifyDebts});

  /// Realtime as a ping only (§8.2): [onPing] runs when activity is added in
  /// one of [groupIds]. The payload is never read.
  GatewaySubscription subscribeToActivity(
      List<String> groupIds, void Function() onPing);
}

/// Refuses a call that isn't on the allowlist.
void checkRpcAllowed(String name) {
  if (!kAllowedRpcs.contains(name)) {
    throw ArgumentError.value(name, 'name', 'RPC is not on the allowlist');
  }
}
