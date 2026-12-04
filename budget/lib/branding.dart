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
