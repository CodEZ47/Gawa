// Join with a code (§7): type the code → see which group it is → your name
// → join. The same "invalid" answer for unknown, expired or used-up codes.

import 'package:budget/colors.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/cloudGroupPage.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Future<void> openJoinGroupSheet(BuildContext context) async {
  final String? id = await openBottomSheet(
    context,
    PopupFramework(child: const _JoinGroup()),
    popupWithKeyboard: true,
  );
  if (id != null && context.mounted) {
    pushRoute(context, CloudGroupPage(groupId: id));
  }
}

/// Upper case, no spaces or dashes, Crockford look-alikes (§7). Shown back
/// as XXXXX-XXXXX.
String normaliseInviteCode(String raw) {
  final String s = raw
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '')
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1');
  return s;
}

String formatInviteCode(String code) {
  final String s = normaliseInviteCode(code);
  return s.length == 10 ? '${s.substring(0, 5)}-${s.substring(5)}' : s;
}

class _JoinGroup extends StatefulWidget {
  const _JoinGroup();

  @override
  State<_JoinGroup> createState() => _JoinGroupState();
}

class _JoinGroupState extends State<_JoinGroup> {
  String code = '';
  Map<String, dynamic>? preview;
  String myName = '';
  final TextEditingController nameController = TextEditingController();

  bool get codeComplete => normaliseInviteCode(code).length == 10;

  @override
  void initState() {
    super.initState();
    GawaAuthService.instance.fetchMyDisplayName().then((value) {
      if (!mounted || value == null || myName.isNotEmpty) return;
      setState(() {
        myName = value;
        nameController.text = value;
      });
    });
  }

  Future<void> check() async {
    final answer = await runOnline(
        context, () => groupsRepo!.previewInvite(normaliseInviteCode(code)));
    if (answer == null || !mounted) return;
    switch (answer['status']) {
      case 'ok':
        setState(() => preview = answer);
      case 'rate_limited':
        showMessage("cg-invite-rate-limited".tr());
      default:
        showMessage("cg-invite-invalid".tr());
    }
  }

  Future<void> join() async {
    final answer = await runOnline(context,
        () => groupsRepo!.acceptInvite(normaliseInviteCode(code), myName));
    if (answer == null || !mounted) return;
    switch (answer['status']) {
      case 'joined':
      case 'already_member':
        popRoute(context, answer['group_id'] as String?);
      case 'rate_limited':
        showMessage("cg-invite-rate-limited".tr());
      default:
        showMessage("cg-invite-invalid".tr());
        setState(() => preview = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? p = preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFont(
          text: "cg-join-group".tr(),
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        const SizedBox(height: 14),
        if (p == null) ...[
          TextInput(
            labelText: "cg-invite-code-hint".tr(),
            autoFocus: true,
            padding: EdgeInsetsDirectional.zero,
            textCapitalization: TextCapitalization.characters,
            fontSize: 22,
            onChanged: (v) => setState(() => code = v),
            onSubmitted: (_) {
              if (codeComplete) check();
            },
          ),
          const SizedBox(height: 8),
          TextFont(
            text: "cg-invite-code-help".tr(),
            fontSize: 14,
            maxLines: 3,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 16),
          Button(
            label:
                codeComplete ? "cg-next".tr() : "cg-enter-10-characters".tr(),
            disabled: !codeComplete,
            onTap: check,
          ),
        ] else ...[
          CgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFont(
                  text: "${p['group_name'] ?? ''}",
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  maxLines: 2,
                ),
                const SizedBox(height: 4),
                TextFont(
                  text: "cg-invite-preview".tr(namedArgs: {
                    "inviter": "${p['inviter_display_name'] ?? ''}",
                    "count": "${p['member_count'] ?? ''}",
                  }),
                  fontSize: 15,
                  maxLines: 3,
                  textColor: getColor(context, "textLight"),
                ),
                if (p['placeholder_name'] != null) ...[
                  const SizedBox(height: 6),
                  TextFont(
                    text: "cg-invite-as-placeholder"
                        .tr(namedArgs: {"name": "${p['placeholder_name']}"}),
                    fontSize: 15,
                    maxLines: 3,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextInput(
            labelText: "cg-your-name-in-group".tr(),
            controller: nameController,
            padding: EdgeInsetsDirectional.zero,
            textCapitalization: TextCapitalization.words,
            onChanged: (v) => setState(() => myName = v),
          ),
          const SizedBox(height: 16),
          Button(
            label: myName.trim().isEmpty
                ? "cg-add-your-name".tr()
                : "cg-join".tr(),
            disabled: myName.trim().isEmpty,
            onTap: join,
          ),
        ],
      ],
    );
  }
}
