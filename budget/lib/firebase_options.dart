// Generated from the former `android/app/google-services.json` (project gawa-2fe0e).
// Android-only; other platforms are not configured for Firebase in this app.
//
// LEGACY: the Firebase project was deleted, and the google-services Gradle plugin
// and google-services.json were removed (P0). These options are unused while
// `kLegacyFirebaseSyncEnabled` (lib/main.dart) is false. This file and the rest
// of the Firebase code are removed in P4 (docs/supabase-design.md, §10.1).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not configured for web — use Firebase web setup.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android in this build.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBvwa08ckW3ENHLoHZWjIP73aOb4y9KEXU',
    appId: '1:915044211000:android:f3865db437d0d2581d09cd',
    messagingSenderId: '915044211000',
    projectId: 'gawa-2fe0e',
    storageBucket: 'gawa-2fe0e.firebasestorage.app',
  );
}
