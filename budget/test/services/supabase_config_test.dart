import 'package:budget/services/supabase/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const valid = SupabaseConfig(
    url: 'https://abcdefghijklmnop.supabase.co',
    anonKey: 'sb_publishable_example',
    googleWebClientId: '1234-abc.apps.googleusercontent.com',
  );

  test('a complete config has no problems', () {
    expect(valid.problems, isEmpty);
    expect(valid.isConfigured, isTrue);
  });

  test('an empty build (CI, plain flutter run) names every missing key', () {
    const empty = SupabaseConfig(url: '', anonKey: '', googleWebClientId: '');
    expect(empty.isConfigured, isFalse);
    expect(empty.problems, [
      'SUPABASE_URL is missing',
      'SUPABASE_ANON_KEY is missing',
      'GOOGLE_WEB_CLIENT_ID is missing',
    ]);
    expect(
        empty.notConfiguredMessage, contains('--dart-define-from-file=.env'));
  });

  test('.env.example placeholders count as missing', () {
    const placeholders = SupabaseConfig(
      url: 'https://YOUR_PROJECT_REF.supabase.co',
      anonKey: 'YOUR_SUPABASE_ANON_KEY',
      googleWebClientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
    );
    expect(placeholders.problems, hasLength(3));
  });

  test('malformed values are reported', () {
    const bad = SupabaseConfig(
      url: 'http://example.com',
      anonKey: 'key',
      googleWebClientId: 'not-a-client-id',
    );
    expect(bad.problems, [
      'SUPABASE_URL must be an https:// URL',
      'GOOGLE_WEB_CLIENT_ID must end in .apps.googleusercontent.com',
    ]);
  });

  test('plain http is allowed only for a local supabase start', () {
    for (final url in ['http://127.0.0.1:54321', 'http://10.0.2.2:54321']) {
      expect(
          SupabaseConfig(
                  url: url,
                  anonKey: 'k',
                  googleWebClientId: 'x.apps.googleusercontent.com')
              .problems,
          isEmpty);
    }
  });

  test('messages and toString never contain values', () {
    const secretish = SupabaseConfig(
      url: 'https://abcdefghijklmnop.supabase.co',
      anonKey: '',
      googleWebClientId: '1234-abc.apps.googleusercontent.com',
    );
    expect(secretish.notConfiguredMessage, isNot(contains('abcdefghijklmnop')));
    expect(secretish.toString(), isNot(contains('abcdefghijklmnop')));
    expect(valid.toString(), isNot(contains('sb_publishable_example')));
  });
}
