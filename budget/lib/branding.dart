import 'package:flutter/material.dart';

/// Gawa visual identity: single asset path and brand colors (aligned with app icon).
abstract final class GawaBranding {
  static const String logoAsset = 'assets/branding/gawa_logo.png';

  /// Support / contact email shown in About and Settings.
  ///
  /// PLACEHOLDER: `support@gawa` is not a real mailbox (there is no `gawa`
  /// mail domain), so mail sent to it will NOT be received. Replace it with
  /// Gawa's real support address before release. (The upstream Cashew
  /// developer's address was removed on purpose.)
  static const String supportEmail = 'support@gawa';

  /// Linked from the sign-in screen ("By continuing you agree to the Terms
  /// and Privacy Policy", docs/supabase-design.md §3.4).
  ///
  /// DRAFT: these pages don't exist yet. Gawa's own Terms and Privacy Policy
  /// are a launch blocker (§13, L6); during the friends phase the links may
  /// point to draft pages. Replace both before release.
  static const String termsUrl =
      'https://github.com/CodEZ47/Gawa/blob/main/docs/legal/terms.md';
  static const String privacyPolicyUrl =
      'https://github.com/CodEZ47/Gawa/blob/main/docs/legal/privacy-policy.md';

  static const Color primary = Color(0xFFB3522E);
  static const Color primaryDeep = Color(0xFF482319);
  static const Color accentGold = Color(0xFFFFC145);
  static const Color accentMustard = Color(0xFFE6962A);
  static const Color onBrandLight = Color(0xFFFFFFFF);

  /// Rounded square app mark for headers, about screen, etc.
  static Widget logo({double height = 56, double? borderRadius}) {
    final r = borderRadius ?? height * 0.22;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: Image.asset(
        logoAsset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
