// An invite code (§7): shown once, to share by message. For a placeholder,
// the code is single-use and whoever accepts takes over that person's place.

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/joinGroupSheet.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

Future<void> openInviteSheet(BuildContext context,
    {required GroupView view, CloudGroupMember? placeholder}) async {
  final Map<String, dynamic>? answer = await runOnline(
      context,
      () => groupsRepo!
          .createInvite(view.group.id, placeholderMemberId: placeholder?.id));
  final String? code = answer?['code'] as String?;
  if (code == null || !context.mounted) return;
  final DateTime? expires = DateTime.tryParse('${answer?['expires_at']}');
  final String shown = formatInviteCode(code);
  final String expiry =
      expires == null ? '' : DateFormat.MMMd().format(expires.toLocal());
  final String message = "cg-invite-message".tr(namedArgs: {
    "group": view.group.name,
    "code": shown,
    "date": expiry,
  });
  await openBottomSheet(
    context,
    PopupFramework(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFont(
            text: placeholder == null
                ? "cg-invite-to".tr(namedArgs: {"group": view.group.name})
                : "cg-invite-placeholder"
                    .tr(namedArgs: {"name": placeholder.displayName}),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          Semantics(
            label: shown.split('').join(' '),
            child: SelectableText(
              shown,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          const SizedBox(height: 8),
          TextFont(
            text: [
              if (expiry.isNotEmpty)
                "cg-invite-expires".tr(namedArgs: {"date": expiry}),
              placeholder == null
                  ? "cg-invite-anyone".tr()
                  : "cg-invite-single-use".tr(),
              "cg-invite-shown-once".tr(),
            ].join(' '),
            fontSize: 14,
            maxLines: 6,
            textAlign: TextAlign.center,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 16),
          Button(
            label: "cg-share-invite".tr(),
            icon: icon(Icons.share_rounded, Icons.share_outlined),
            onTap: () => Share.share(message),
          ),
          const SizedBox(height: 10),
          Button(
            label: "cg-copy-code".tr(),
            color: Theme.of(context).colorScheme.secondaryContainer,
            textColor: Theme.of(context).colorScheme.onSecondaryContainer,
            onTap: () => copyToClipboard(shown),
          ),
        ],
      ),
    ),
  );
}
