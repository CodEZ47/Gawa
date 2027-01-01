import 'dart:convert';

import 'package:budget/services/supabase/supabase_gateway.dart';

/// A recorded call to the gateway.
class GatewayCall {
  GatewayCall(this.name, this.params);
  final String name;
  final Map<String, dynamic> params;
  @override
  String toString() => '$name ${jsonEncode(params)}';
}

/// Records every call and answers from [handler] (docs/supabase-design.md
/// §2.4: the privacy test's RecordingGateway).
class FakeGateway implements SupabaseGateway {
  FakeGateway({this.userId = 'user-1', this.handler});

  String? userId;
  Map<String, dynamic> Function(String name, Map<String, dynamic> params)?
      handler;
  final List<GatewayCall> calls = [];
  int pings = 0;
  void Function()? _onPing;

  @override
  String? get currentUserId => userId;

  @override
  Future<Map<String, dynamic>> rpc(
      String name, Map<String, dynamic> params) async {
    checkRpcAllowed(name);
    // Round-trip through JSON, as the network would.
    final Map<String, dynamic> sent = jsonDecode(jsonEncode(params));
    calls.add(GatewayCall(name, sent));
    return handler?.call(name, sent) ?? const {'status': 'ok', 'version': 1};
  }

  @override
  Future<void> insertPlaceholderMember(
      {required String id,
      required String groupId,
      required String displayName}) async {
    calls.add(GatewayCall('group_members.insert',
        {'id': id, 'group_id': groupId, 'display_name': displayName}));
    handler?.call('group_members.insert', {});
  }

  @override
  Future<void> renameMember(
      {required String id, required String displayName}) async {
    calls.add(GatewayCall(
        'group_members.update', {'id': id, 'display_name': displayName}));
  }

  @override
  Future<void> updateGroup(
      {required String id, String? name, bool? simplifyDebts}) async {
    calls.add(GatewayCall('groups.update', {
      'id': id,
      if (name != null) 'name': name,
      if (simplifyDebts != null) 'simplify_debts': simplifyDebts,
    }));
    handler?.call('groups.update', {});
  }

  @override
  GatewaySubscription subscribeToActivity(
      List<String> groupIds, void Function() onPing) {
    calls.add(GatewayCall('realtime.activity', {'group_ids': groupIds}));
    _onPing = onPing;
    return _FakeSubscription();
  }

  void ping() {
    pings++;
    _onPing?.call();
  }
}

class _FakeSubscription implements GatewaySubscription {
  @override
  Future<void> cancel() async {}
}

/// An empty sync_pull page.
Map<String, dynamic> emptyPage({String serverTime = '2027-01-01T10:00:00Z'}) =>
    {
      'server_time': serverTime,
      'memberships': [],
      'groups': [],
      'members': [],
      'expenses': [],
      'settlements': [],
      'activity': [],
      'activity_has_more': false,
      'next': {},
      'has_more': false,
    };
