import 'dart:async';
import 'dart:io';

import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SupabaseGateway] backed by the real Supabase client. Only usable once
/// GawaAuthService has started Supabase, unless a [client] is given (the
/// end-to-end tests run several signed-in users against a local stack).
class SupabaseClientGateway implements SupabaseGateway {
  SupabaseClientGateway({SupabaseClient? client}) : _given = client;

  final SupabaseClient? _given;
  SupabaseClient get _client => _given ?? Supabase.instance.client;

  static const Duration _timeout = Duration(seconds: 30);

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<Map<String, dynamic>> rpc(
      String name, Map<String, dynamic> params) async {
    checkRpcAllowed(name);
    final dynamic result =
        await _guard(() => _client.rpc(name, params: params));
    if (result is Map<String, dynamic>) return result;
    if (result is Map) return Map<String, dynamic>.from(result);
    return <String, dynamic>{'value': result};
  }

  @override
  Future<void> insertPlaceholderMember({
    required String id,
    required String groupId,
    required String displayName,
  }) =>
      _guard(() => _client.from('group_members').insert(
          {'id': id, 'group_id': groupId, 'display_name': displayName}));

  @override
  Future<void> renameMember(
          {required String id, required String displayName}) =>
      _guard(() => _client
          .from('group_members')
          .update({'display_name': displayName}).eq('id', id));

  @override
  Future<void> updateGroup(
      {required String id, String? name, bool? simplifyDebts}) async {
    final Map<String, dynamic> changes = {
      if (name != null) 'name': name,
      if (simplifyDebts != null) 'simplify_debts': simplifyDebts,
    };
    if (changes.isEmpty) return;
    final List<dynamic> rows = await _guard(
        () => _client.from('groups').update(changes).eq('id', id).select('id'));
    if (rows.isEmpty) {
      // RLS hides the row from non-admins and archived groups.
      throw const GatewayException('not allowed', code: '42501');
    }
  }

  @override
  GatewaySubscription subscribeToActivity(
      List<String> groupIds, void Function() onPing) {
    final RealtimeChannel channel = _client.channel('gawa-activity');
    if (groupIds.isNotEmpty) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'activity',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.inFilter,
          column: 'group_id',
          value: groupIds,
        ),
        // The payload is ignored on purpose: it's only a ping (§8.2).
        callback: (_) => onPing(),
      );
    }
    channel.subscribe();
    return _ChannelSubscription(_client, channel);
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call().timeout(_timeout);
    } on PostgrestException catch (e) {
      final int? status = int.tryParse(e.code ?? '');
      throw GatewayException(
        e.message,
        code: e.code,
        hint: e.hint?.toString(),
        details: e.details?.toString(),
        network: status != null && status >= 500,
      );
    } on AuthException catch (e) {
      throw GatewayException(e.message, code: e.statusCode ?? '401');
    } on SocketException catch (e) {
      throw GatewayException(e.message, network: true);
    } on http.ClientException catch (e) {
      throw GatewayException(e.message, network: true);
    } on TimeoutException {
      throw const GatewayException('timed out', network: true);
    } catch (e) {
      debugPrint('[GawaSync] unexpected gateway error: ${e.runtimeType}');
      throw GatewayException(e.runtimeType.toString(), network: true);
    }
  }
}

class _ChannelSubscription implements GatewaySubscription {
  _ChannelSubscription(this._client, this._channel);
  final SupabaseClient _client;
  final RealtimeChannel _channel;

  @override
  Future<void> cancel() async {
    try {
      await _client.removeChannel(_channel);
    } catch (_) {}
  }
}
