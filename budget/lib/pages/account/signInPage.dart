import 'package:budget/branding.dart';
import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/accountAndBackup.dart' show googleUser;
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Sign-in for Gawa accounts (docs/supabase-design.md, §3.4): the Google
/// button and the Terms / Privacy Policy line. Signing in is optional; it's
/// only needed for groups.
class GawaSignInPanel extends StatefulWidget {
  const GawaSignInPanel({super.key});

  @override
  State<GawaSignInPanel> createState() => _GawaSignInPanelState();
}

class _GawaSignInPanelState extends State<GawaSignInPanel> {
  bool signingIn = false;

  Future<void> signIn() async {
    if (signingIn) return;
    setState(() => signingIn = true);
    try {
      await GawaAuthService.instance.signInWithGoogle(
        // Keep Google's session if Drive backup uses it.
        isGoogleAccountUsedForBackup: () => googleUser != null,
      );
      openSnackbar(SnackbarMessage(
        title: "gawa-signed-in".tr(),
        icon: appStateSettings["outlinedIcons"]
            ? Icons.check_circle_outlined
            : Icons.check_circle_rounded,
      ));
    } on GawaAuthException catch (error) {
      if (!error.cancelled) {
        openSnackbar(SnackbarMessage(
          title: "gawa-sign-in-failed".tr(),
          description: error.message,
          icon: appStateSettings["outlinedIcons"]
              ? Icons.error_outlined
              : Icons.error_rounded,
          timeout: const Duration(seconds: 8),
        ));
      }
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = TextStyle(
      color: getColor(context, "textLight"),
      fontFamily: appStateSettings["font"],
      fontFamilyFallback: const ['Inter'],
      fontSize: 14,
    );
    final TextStyle linkStyle = baseStyle.copyWith(
      color: Theme.of(context).colorScheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: Theme.of(context).colorScheme.primary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
          text: "gawa-sign-in-title".tr(),
          fontSize: 22,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        TextFont(
          text: "gawa-sign-in-explainer".tr(),
          fontSize: 15,
          textAlign: TextAlign.center,
          textColor: getColor(context, "textLight"),
          maxLines: 6,
        ),
        const SizedBox(height: 24),
        Button(
          label: "gawa-continue-with-google".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.login_outlined
              : Icons.login_rounded,
          disabled: signingIn,
          onDisabled: () {},
          onTap: signIn,
        ),
        if (signingIn)
          const Padding(
            padding: EdgeInsetsDirectional.only(top: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 16),
        // §3.4: the standard line, no checkbox, nothing recorded.
        Text.rich(
          TextSpan(style: baseStyle, children: [
            TextSpan(text: "gawa-agree-prefix".tr()),
            TextSpan(
              text: "gawa-terms".tr(),
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => openUrl(GawaBranding.termsUrl),
            ),
            TextSpan(text: "gawa-agree-and".tr()),
            TextSpan(
              text: "gawa-privacy-policy".tr(),
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => openUrl(GawaBranding.privacyPolicyUrl),
            ),
            TextSpan(text: "gawa-agree-suffix".tr()),
          ]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
