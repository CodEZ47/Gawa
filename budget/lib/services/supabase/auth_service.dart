import 'dart:async';

import 'package:budget/services/supabase/supabase_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Gawa accounts (docs/supabase-design.md, §3 and §11.3).
///
/// Accounts are optional. Every personal feature works signed out and
/// offline; nothing personal is uploaded. An account is only for groups.
///
/// Starting is never awaited by `main()`: [initialize] runs in the background
/// and the UI follows [state].
enum GawaAuthStatus {
  /// This build has no Supabase/Google config (see [SupabaseConfig]).
  notConfigured,
  starting,

  /// The Supabase client couldn't start; [GawaAuthState.message] says why.
  unavailable,
  signedOut,
  signedIn,
}

@immutable
class GawaAuthState {
  const GawaAuthState(this.status, {this.email, this.userId, this.message});

  final GawaAuthStatus status;

  /// The signed-in user's email, shown only on this device's account page.
  final String? email;
  final String? userId;

  /// Why accounts are unavailable ([GawaAuthStatus.notConfigured] or
  /// [GawaAuthStatus.unavailable]).
  final String? message;

  bool get isSignedIn => status == GawaAuthStatus.signedIn;
}

/// A sign-in or account action failed; [message] is safe to show to the user.
class GawaAuthException implements Exception {
  const GawaAuthException(this.message, {this.cancelled = false});
  final String message;

  /// The user closed the Google account picker: not an error to show.
  final bool cancelled;

  @override
  String toString() => 'GawaAuthException($message)';
}

class GawaAuthService {
  GawaAuthService(this.config);

  static final GawaAuthService instance =
      GawaAuthService(SupabaseConfig.fromEnvironment);

  final SupabaseConfig config;

  late final ValueNotifier<GawaAuthState> state = ValueNotifier(
    config.isConfigured
        ? const GawaAuthState(GawaAuthStatus.starting)
        : GawaAuthState(GawaAuthStatus.notConfigured,
            message: config.notConfiguredMessage),
  );

  /// Run after this device signs out or deletes the account, e.g. clearing
  /// the group cache (§3.5). Errors are logged, never thrown.
  final List<Future<void> Function()> onSignedOut = [];

  Future<void>? _starting;
  StreamSubscription<AuthState>? _authSubscription;

  SupabaseClient get _client => Supabase.instance.client;

  bool get isReady =>
      state.value.status == GawaAuthStatus.signedIn ||
      state.value.status == GawaAuthStatus.signedOut;

  /// Starts the Supabase client and restores a saved session. Never throws:
  /// a failure only makes accounts unavailable.
  Future<void> initialize() => _starting ??= _initialize();

  Future<void> _initialize() async {
    if (!config.isConfigured) {
      logSupabaseConfigProblems(config);
      return;
    }
    try {
      await Supabase.initialize(
        url: config.url,
        publishableKey: config.anonKey,
        authOptions: const FlutterAuthClientOptions(
          // Sign-in uses ID tokens, not redirects, and the app handles its own
          // links (widgets/util/appLinks.dart).
          detectSessionInUri: false,
        ),
        debug: false,
      );
      _setFromSession(_client.auth.currentSession);
      _authSubscription = _client.auth.onAuthStateChange.listen(
        (AuthState change) => _setFromSession(change.session),
        onError: (Object error) =>
            debugPrint('[GawaAuth] auth state error: ${error.runtimeType}'),
      );
    } catch (error) {
      debugPrint('[GawaAuth] Supabase client failed to start: $error');
      state.value = const GawaAuthState(
        GawaAuthStatus.unavailable,
        message: 'Gawa accounts could not start. Personal features still '
            'work; restart the app to try again.',
      );
    }
  }

  void _setFromSession(Session? session) {
    final User? user = session?.user;
    state.value = user == null
        ? const GawaAuthState(GawaAuthStatus.signedOut)
        : GawaAuthState(GawaAuthStatus.signedIn,
            email: user.email, userId: user.id);
  }

  void _requireReady() {
    if (!isReady) {
      throw GawaAuthException(state.value.message ??
          'Gawa accounts are still starting. Try again in a moment.');
    }
  }

  /// Google sign-in, native flow: google_sign_in gives an ID token for the
  /// Web client ([SupabaseConfig.googleWebClientId]), and Supabase exchanges
  /// it for a session (§3.1).
  Future<void> signInWithGoogle({
    bool Function()? isGoogleAccountUsedForBackup,
  }) async {
    _requireReady();
    final GoogleSignIn google = GoogleSignIn(
      serverClientId: config.googleWebClientId,
      scopes: const ['email'],
    );
    final GoogleSignInAccount? account;
    final String? idToken;
    final String? accessToken;
    try {
      account = await google.signIn();
      if (account == null) {
        throw const GawaAuthException('Sign-in cancelled.', cancelled: true);
      }
      final GoogleSignInAuthentication tokens = await account.authentication;
      idToken = tokens.idToken;
      accessToken = tokens.accessToken;
    } on PlatformException catch (error) {
      throw describeGoogleSignInError(error);
    }
    if (idToken == null) {
      throw const GawaAuthException(
          'Google did not return an ID token. Check that GOOGLE_WEB_CLIENT_ID '
          'is the Web client ID from the Gawa Google Cloud project.');
    }

    try {
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } on AuthException catch (error) {
      debugPrint('[GawaAuth] signInWithIdToken failed: '
          '${error.statusCode} ${error.code}');
      throw describeSupabaseSignInError(error);
    } on Exception catch (error) {
      debugPrint('[GawaAuth] signInWithIdToken failed: ${error.runtimeType}');
      throw const GawaAuthException(
          "Couldn't reach Gawa's server. Check your connection and try again.");
    } finally {
      // Google's own session isn't needed after the token exchange. Leaving it
      // would make the next sign-in skip the account picker. If the same
      // Google session is used by Drive backup, keep it.
      if (isGoogleAccountUsedForBackup?.call() != true) {
        unawaited(google.signOut().then((_) {}, onError: (_) {}));
      }
    }
  }

  /// The signed-in user's own `profiles.display_name`, which the server
  /// creates with the account (§3.3). Reading it goes through the session,
  /// the grants and RLS, so it also shows sign-in worked end to end.
  /// Null when offline or not signed in.
  Future<String?> fetchMyDisplayName() async {
    final String? userId = state.value.userId;
    if (!state.value.isSignedIn || userId == null) return null;
    try {
      final Map<String, dynamic>? row = await _client
          .from('profiles')
          .select('display_name')
          .eq('id', userId)
          .maybeSingle();
      return row?['display_name'] as String?;
    } catch (error) {
      debugPrint('[GawaAuth] profile read failed: ${error.runtimeType}');
      return null;
    }
  }

  /// Signs out of Gawa on this device. Personal data is untouched. Works
  /// offline: the session is removed locally first.
  Future<void> signOut() async {
    _requireReady();
    try {
      await _client.auth.signOut();
    } catch (error) {
      // The local session is already gone; only the server-side revoke failed
      // (e.g. offline). The refresh token expires on its own.
      debugPrint('[GawaAuth] sign-out revoke failed: ${error.runtimeType}');
    }
    _setFromSession(null);
    await _runSignedOutHooks();
  }

  Future<void> _runSignedOutHooks() async {
    for (final Future<void> Function() hook in onSignedOut) {
      try {
        await hook();
      } catch (error) {
        debugPrint('[GawaAuth] sign-out cleanup failed: $error');
      }
    }
  }

  /// Deletes the Gawa account through the `delete-account` Edge Function
  /// (§11.3): the function takes the user only from the access token.
  /// Retries a few times on server or network errors; the function is safe
  /// to call again until it answers `deleted`. Personal data on this device
  /// is not touched.
  Future<void> deleteAccount() async {
    _requireReady();
    if (!state.value.isSignedIn) {
      throw const GawaAuthException('You are not signed in.');
    }
    const List<Duration> backoff = [
      Duration(seconds: 1),
      Duration(seconds: 3),
    ];
    for (int attempt = 0;; attempt++) {
      final DeleteAccountOutcome outcome = await _callDeleteAccount();
      if (outcome == DeleteAccountOutcome.deleted) break;
      if (outcome == DeleteAccountOutcome.sessionExpired) {
        throw const GawaAuthException(
            'Your session has expired. Sign in again, then delete the account.');
      }
      if (attempt >= backoff.length) {
        throw const GawaAuthException(
            "Couldn't delete the account right now. Check your connection "
            'and try again; nothing is lost by retrying.');
      }
      await Future<void>.delayed(backoff[attempt]);
    }
    try {
      // The auth user no longer exists, so only the local session is cleared.
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    _setFromSession(null);
    await _runSignedOutHooks();
  }

  Future<DeleteAccountOutcome> _callDeleteAccount() async {
    try {
      final FunctionResponse response = await _client.functions.invoke(
        'delete-account',
        method: HttpMethod.post,
      );
      return interpretDeleteAccountResponse(response.status, response.data);
    } on FunctionException catch (error) {
      debugPrint('[GawaAuth] delete-account answered ${error.status}');
      return interpretDeleteAccountResponse(error.status, error.details);
    } catch (error) {
      debugPrint('[GawaAuth] delete-account failed: ${error.runtimeType}');
      return DeleteAccountOutcome.retry;
    }
  }

  @visibleForTesting
  Future<void> dispose() async {
    await _authSubscription?.cancel();
  }
}

enum DeleteAccountOutcome { deleted, sessionExpired, retry }

/// How the app reads the `delete-account` Edge Function's answer
/// (supabase/functions/delete-account/index.ts).
DeleteAccountOutcome interpretDeleteAccountResponse(int status, Object? body) {
  if (status == 200 && body is Map && body['status'] == 'deleted') {
    return DeleteAccountOutcome.deleted;
  }
  if (status == 401) return DeleteAccountOutcome.sessionExpired;
  return DeleteAccountOutcome.retry;
}

/// google_sign_in (Android) reports failures as PlatformException codes, with
/// the Play services ApiException status inside the message.
GawaAuthException describeGoogleSignInError(PlatformException error) {
  final String details = '${error.code} ${error.message ?? ''}';
  debugPrint('[GawaAuth] Google sign-in failed: ${error.code}');
  if (error.code == 'sign_in_canceled' || details.contains('12501')) {
    return const GawaAuthException('Sign-in cancelled.', cancelled: true);
  }
  if (error.code == 'network_error' || RegExp(r'\b7:').hasMatch(details)) {
    return const GawaAuthException(
        'No connection. Connect to the internet to sign in.');
  }
  if (RegExp(r'\b10:').hasMatch(details)) {
    // DEVELOPER_ERROR: package name + signing SHA-1 don't match an Android
    // OAuth client, or serverClientId isn't a Web client of the same project.
    return const GawaAuthException(
        "Google doesn't recognise this build of Gawa (error 10). Its signing "
        'SHA-1 must be registered as an Android OAuth client in the Gawa '
        'Google Cloud project.');
  }
  return GawaAuthException('Google sign-in failed (${error.code}).');
}

GawaAuthException describeSupabaseSignInError(AuthException error) {
  final String message = error.message.toLowerCase();
  if (message.contains('audience')) {
    return const GawaAuthException(
        "Gawa's server doesn't accept this Google client yet: add the Web "
        'client ID under Supabase → Authentication → Providers → Google.');
  }
  if (message.contains('provider is not enabled') ||
      message.contains('unsupported provider')) {
    return const GawaAuthException(
        'Google sign-in is not enabled on Gawa\'s server.');
  }
  return GawaAuthException('Sign-in failed: ${error.message}');
}
