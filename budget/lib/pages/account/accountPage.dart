import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/account/signInPage.dart';
import 'package:budget/pages/account/syncDebugPage.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Settings → Gawa → Account (docs/supabase-design.md, §3 and §11.3):
/// sign in, see who you're signed in as, sign out, delete the account.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      dragDownToDismiss: true,
      title: "gawa-account".tr(),
      horizontalPaddingConstrained: true,
      listWidgets: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 20, vertical: 10),
          child: ValueListenableBuilder<GawaAuthState>(
            valueListenable: GawaAuthService.instance.state,
            builder: (context, state, _) {
              switch (state.status) {
                case GawaAuthStatus.notConfigured:
                case GawaAuthStatus.unavailable:
                  return _Message(
                    title: "gawa-accounts-unavailable".tr(),
                    description: state.message ?? "",
                  );
                case GawaAuthStatus.starting:
                  return const Padding(
                    padding: EdgeInsetsDirectional.only(top: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                case GawaAuthStatus.signedOut:
                  return const GawaSignInPanel();
                case GawaAuthStatus.signedIn:
                  return _SignedInView(
                      key: ValueKey(state.userId), state: state);
              }
            },
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.description});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
            text: title,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            maxLines: 3),
        const SizedBox(height: 8),
        TextFont(
          text: description,
          fontSize: 15,
          maxLines: 10,
          textColor: getColor(context, "textLight"),
        ),
      ],
    );
  }
}

class _SignedInView extends StatefulWidget {
  const _SignedInView({super.key, required this.state});
  final GawaAuthState state;

  @override
  State<_SignedInView> createState() => _SignedInViewState();
}

class _SignedInViewState extends State<_SignedInView> {
  late final Future<String?> displayName =
      GawaAuthService.instance.fetchMyDisplayName();

  Future<void> signOut() async {
    // Group changes not yet sent are lost on sign-out (the cache is cleared):
    // try once more, then say how many are left.
    final GawaGroups? groups = GawaGroups.instance;
    int unsent = 0;
    if (groups != null) {
      unsent = await groups.sync.outbox.pendingCount();
      if (unsent > 0) {
        await groups.sync.sync();
        unsent = await groups.sync.outbox.pendingCount();
      }
    }
    if (!mounted) return;
    final result = await openPopup(
      context,
      title: "gawa-sign-out-question".tr(),
      description: unsent > 0
          ? "gawa-sign-out-unsent".tr(namedArgs: {"count": unsent.toString()})
          : "gawa-sign-out-description".tr(),
      icon: appStateSettings["outlinedIcons"]
          ? Icons.logout_outlined
          : Icons.logout_rounded,
      onCancel: () => popRoute(context, false),
      onCancelLabel: "cancel".tr(),
      onSubmit: () => popRoute(context, true),
      onSubmitLabel: "gawa-sign-out".tr(),
    );
    if (result != true) return;
    await GawaAuthService.instance.signOut();
    openSnackbar(SnackbarMessage(
      title: "gawa-signed-out".tr(),
      icon: appStateSettings["outlinedIcons"]
          ? Icons.logout_outlined
          : Icons.logout_rounded,
    ));
  }

  Future<void> deleteAccount() async {
    final DeletePopupAction? action = await openDeletePopup(
      context,
      title: "gawa-delete-account-question".tr(),
      description: "gawa-delete-account-description".tr(),
    );
    if (action != DeletePopupAction.Delete) return;
    openLoadingPopup(context);
    String? error;
    try {
      await GawaAuthService.instance.deleteAccount();
    } on GawaAuthException catch (e) {
      error = e.message;
    }
    if (mounted) popRoute(context); // the loading popup
    openSnackbar(error == null
        ? SnackbarMessage(
            title: "gawa-account-deleted".tr(),
            icon: appStateSettings["outlinedIcons"]
                ? Icons.check_circle_outlined
                : Icons.check_circle_rounded,
          )
        : SnackbarMessage(
            title: "gawa-delete-account-failed".tr(),
            description: error,
            icon: appStateSettings["outlinedIcons"]
                ? Icons.error_outlined
                : Icons.error_rounded,
            timeout: const Duration(seconds: 8),
          ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
          text: "gawa-signed-in-as".tr(),
          fontSize: 14,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          // Hidden: the sync test screen.
          onLongPress: () => pushRoute(context, const SyncDebugPage()),
          child: FutureBuilder<String?>(
            future: displayName,
            builder: (context, snapshot) => TextFont(
              // Display name from the server profile; falls back to the email
              // (only shown on this device) while offline.
              text: snapshot.data ?? widget.state.email ?? "",
              fontSize: 22,
              fontWeight: FontWeight.bold,
              maxLines: 2,
            ),
          ),
        ),
        if (widget.state.email != null)
          TextFont(
            text: widget.state.email!,
            fontSize: 15,
            textColor: getColor(context, "textLight"),
            maxLines: 2,
          ),
        const SizedBox(height: 12),
        TextFont(
          text: "gawa-account-explainer".tr(),
          fontSize: 14,
          maxLines: 6,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 24),
        Button(
          label: "gawa-sign-out".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.logout_outlined
              : Icons.logout_rounded,
          onTap: signOut,
        ),
        const SizedBox(height: 12),
        Button(
          label: "gawa-delete-account".tr(),
          icon: appStateSettings["outlinedIcons"]
              ? Icons.delete_outlined
              : Icons.delete_rounded,
          color: Theme.of(context).colorScheme.errorContainer,
          textColor: Theme.of(context).colorScheme.onErrorContainer,
          iconColor: Theme.of(context).colorScheme.onErrorContainer,
          onTap: deleteAccount,
        ),
      ],
    );
  }
}
