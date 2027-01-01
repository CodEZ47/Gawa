import 'package:flutter/foundation.dart';

/// Gawa's Supabase and Google sign-in settings, compiled in at build time
/// (docs/supabase-design.md, §10.2 and §11.1):
///
///     cd budget
///     flutter run --dart-define-from-file=.env
///     flutter build apk --release --dart-define-from-file=.env
///
/// `.env` is gitignored; `.env.example` lists the keys. Only public values
/// belong here (the project URL, the anon/publishable key and the Google Web
/// client ID): everything in it ends up inside the APK.
///
/// A build without them (CI, or a plain `flutter run`) still works fully for
/// personal use: only Gawa accounts are unavailable, and the account screen
/// says which keys are missing.
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.anonKey,
    required this.googleWebClientId,
  });

  /// The values this build was compiled with.
  static const SupabaseConfig fromEnvironment = SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleWebClientId: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
  );

  final String url;
  final String anonKey;
  final String googleWebClientId;

  /// Keys that are empty, still the `.env.example` placeholder, or malformed.
  List<String> get problems {
    final List<String> problems = [];
    if (_isUnset(url)) {
      problems.add('SUPABASE_URL is missing');
    } else {
      final Uri? uri = Uri.tryParse(url);
      final bool local =
          const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(uri?.host);
      if (uri == null ||
          uri.host.isEmpty ||
          !(uri.scheme == 'https' || (uri.scheme == 'http' && local))) {
        // http only for a local `supabase start` (10.0.2.2 is the emulator's host).
        problems.add('SUPABASE_URL must be an https:// URL');
      }
    }
    if (_isUnset(anonKey)) problems.add('SUPABASE_ANON_KEY is missing');
    if (_isUnset(googleWebClientId)) {
      problems.add('GOOGLE_WEB_CLIENT_ID is missing');
    } else if (!googleWebClientId.endsWith('.apps.googleusercontent.com')) {
      problems
          .add('GOOGLE_WEB_CLIENT_ID must end in .apps.googleusercontent.com');
    }
    return problems;
  }

  bool get isConfigured => problems.isEmpty;

  /// Shown on the account screen and logged at startup. Names keys only,
  /// never values.
  String get notConfiguredMessage =>
      'Gawa accounts are not set up in this build: ${problems.join('; ')}. '
      'Build from budget/ with --dart-define-from-file=.env '
      '(see budget/.env.example).';

  static bool _isUnset(String value) =>
      value.trim().isEmpty || value.contains('YOUR_');

  @override
  String toString() =>
      'SupabaseConfig(configured: $isConfigured)'; // never print the values
}

/// Logs (once, at startup) why accounts are off, without printing any value.
void logSupabaseConfigProblems(SupabaseConfig config) {
  if (!config.isConfigured)
    debugPrint('[GawaAuth] ${config.notConfiguredMessage}');
}
