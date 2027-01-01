import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/services/supabase/supabase_config.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('delete-account answers', () {
    test('200 deleted (first time, or a retry after success)', () {
      expect(
          interpretDeleteAccountResponse(
              200, {'status': 'deleted', 'archived_groups': 0}),
          DeleteAccountOutcome.deleted);
    });

    test('401 means the session must be renewed, not retried', () {
      expect(interpretDeleteAccountResponse(401, {'error': 'not_signed_in'}),
          DeleteAccountOutcome.sessionExpired);
    });

    test('server errors are retried', () {
      for (final error in [
        'cleanup_failed',
        'delete_failed',
        'misconfigured'
      ]) {
        expect(interpretDeleteAccountResponse(500, {'error': error}),
            DeleteAccountOutcome.retry);
      }
    });

    test('a 200 without status deleted is not taken as success', () {
      expect(interpretDeleteAccountResponse(200, 'ok'),
          DeleteAccountOutcome.retry);
      expect(interpretDeleteAccountResponse(200, {'status': 'pending'}),
          DeleteAccountOutcome.retry);
    });
  });

  group('Google sign-in errors', () {
    GawaAuthException describe(String code, String message) =>
        describeGoogleSignInError(
            PlatformException(code: code, message: message));

    test('error 10 points at the SHA-1 registration', () {
      final error = describe('sign_in_failed',
          'com.google.android.gms.common.api.ApiException: 10: ');
      expect(error.message, contains('SHA-1'));
      expect(error.cancelled, isFalse);
    });

    test('12501 and sign_in_canceled are cancellations', () {
      expect(
          describe('sign_in_failed',
                  'com.google.android.gms.common.api.ApiException: 12501: ')
              .cancelled,
          isTrue);
      expect(describe('sign_in_canceled', '').cancelled, isTrue);
    });

    test('network errors ask for a connection', () {
      expect(describe('network_error', '').message, contains('connection'));
      expect(
          describe('sign_in_failed',
                  'com.google.android.gms.common.api.ApiException: 7: ')
              .message,
          contains('connection'));
    });
  });

  test('a wrong audience points at the Supabase Google provider settings', () {
    final error = describeSupabaseSignInError(
        const AuthException('Unacceptable audience in id_token: [x]'));
    expect(error.message, contains('Providers'));
  });

  test(
      'an unconfigured build starts as notConfigured and never touches Supabase',
      () async {
    final service = GawaAuthService(
        const SupabaseConfig(url: '', anonKey: '', googleWebClientId: ''));
    expect(service.state.value.status, GawaAuthStatus.notConfigured);
    await service.initialize(); // must not throw or call Supabase.initialize
    expect(service.state.value.status, GawaAuthStatus.notConfigured);
    expect(service.state.value.message, contains('SUPABASE_URL is missing'));
    expect(() => service.signInWithGoogle(), throwsA(isA<GawaAuthException>()));
  });
}
