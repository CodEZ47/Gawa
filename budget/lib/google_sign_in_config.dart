/// OAuth client ID for Google Sign-In on iOS (used for Google Drive backup).
///
/// TODO_GAWA_GOOGLE_IOS_CLIENT_ID: create an iOS OAuth client in Gawa's own
/// Google Cloud project and put its ID here (and its reversed form in
/// `ios/Runner/Info.plist` → CFBundleURLSchemes). The previous value belonged
/// to upstream Cashew's project and was removed. Until this is set, Google
/// Sign-In / Drive backup will not work on iOS.
const String kGoogleSignInIosClientId = 'TODO_GAWA_GOOGLE_IOS_CLIENT_ID';
