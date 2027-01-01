import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/services/sms_service.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/saveBottomButton.dart';
import 'package:budget/widgets/settingsContainers.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' hide TextInput;

class _RegexPreviewResult {
  const _RegexPreviewResult({
    required this.invalidSyntax,
    required this.matched,
    required this.namedCaptures,
  });

  final bool invalidSyntax;
  final bool matched;
  final Map<String, String> namedCaptures;
}

_RegexPreviewResult _evalSmsRegexPreview(String pattern, String sample) {
  final p = pattern.trim();
  if (p.isEmpty) {
    return const _RegexPreviewResult(
      invalidSyntax: false,
      matched: false,
      namedCaptures: {},
    );
  }
  late final RegExp re;
  try {
    re = RegExp(p);
  } catch (_) {
    return const _RegexPreviewResult(
      invalidSyntax: true,
      matched: false,
      namedCaptures: {},
    );
  }
  final m = re.firstMatch(sample);
  if (m == null) {
    return const _RegexPreviewResult(
      invalidSyntax: false,
      matched: false,
      namedCaptures: {},
    );
  }
  final map = <String, String>{};
  for (final name in m.groupNames) {
    final v = m.namedGroup(name);
    if (v != null) map[name] = v;
  }
  return _RegexPreviewResult(
    invalidSyntax: false,
    matched: true,
    namedCaptures: map,
  );
}

class SmsRuleEditPage extends StatefulWidget {
  const SmsRuleEditPage({super.key});

  @override
  State<SmsRuleEditPage> createState() => _SmsRuleEditPageState();
}

class _SmsRuleEditPageState extends State<SmsRuleEditPage> {
  final TextEditingController _senderController = TextEditingController();
  final TextEditingController _regexController = TextEditingController();
  final TextEditingController _sampleController = TextEditingController();

  String _transactionType = "expense";

  @override
  void dispose() {
    _senderController.dispose();
    _regexController.dispose();
    _sampleController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _senderController.text.trim().isNotEmpty &&
      _regexController.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_canSave) return;
    final preview = _evalSmsRegexPreview(
      _regexController.text,
      _sampleController.text,
    );
    final captureJson = jsonEncode(
      preview.matched ? preview.namedCaptures : <String, String>{},
    );
    await database.into(database.smsRules).insert(
          SmsRulesCompanion.insert(
            senderName: _senderController.text.trim(),
            regexPattern: _regexController.text.trim(),
            captureMapJson: captureJson,
            transactionType: _transactionType,
          ),
        );
    // The first rule turns SMS parsing on: start date + RECEIVE_SMS.
    await SmsService.instance.smsParsingTurnedOn();
    if (appStateSettings["savingHapticFeedback"] == true) {
      HapticFeedback.lightImpact();
    }
    if (mounted) popRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _evalSmsRegexPreview(
      _regexController.text,
      _sampleController.text,
    );
    final scheme = Theme.of(context).colorScheme;

    return PageFramework(
      horizontalPaddingConstrained: true,
      resizeToAvoidBottomInset: true,
      dragDownToDismiss: true,
      title: "sms-new-rule".tr(),
      onBackButton: () => popRoute(context),
      onDragDownToDismiss: () => popRoute(context),
      staticOverlay: Align(
        alignment: AlignmentDirectional.bottomCenter,
        child: SaveBottomButton(
          label: "save".tr(),
          onTap: _save,
          disabled: !_canSave,
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextInput(
                controller: _senderController,
                labelText: "sms-rule-sender".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.person_outlined
                    : Icons.person_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
              ),
              const SizedBox(height: 12),
              TextInput(
                controller: _regexController,
                labelText: "sms-rule-regex".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.code_outlined
                    : Icons.code_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
              ),
              const SizedBox(height: 12),
              TextInput(
                controller: _sampleController,
                labelText: "sms-rule-sample".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.sms_outlined
                    : Icons.sms_rounded,
                onChanged: (_) => setState(() {}),
                padding: EdgeInsetsDirectional.zero,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              TextFont(
                text: "sms-rule-preview".tr(),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.all(14),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withOpacity(0.7),
                  borderRadius: BorderRadiusDirectional.circular(
                    getPlatform() == PlatformOS.isIOS ? 10 : 15,
                  ),
                ),
                child: _buildPreviewBody(context, preview),
              ),
              const SizedBox(height: 16),
              SettingsContainerDropdown(
                title: "sms-rule-transaction-type".tr(),
                icon: appStateSettings["outlinedIcons"]
                    ? Icons.swap_vert_outlined
                    : Icons.swap_vert_rounded,
                enableBorderRadius: true,
                initial: _transactionType,
                items: const ["expense", "income"],
                getLabel: (item) =>
                    item == "income" ? "income".tr() : "expense".tr(),
                onChanged: (item) {
                  setState(() {
                    _transactionType = item;
                  });
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewBody(BuildContext context, _RegexPreviewResult preview) {
    if (preview.invalidSyntax) {
      return TextFont(
        text: "sms-invalid-regex".tr(),
        fontSize: 14,
        textColor: Theme.of(context).colorScheme.error,
        maxLines: 6,
      );
    }
    if (!preview.matched) {
      return TextFont(
        text: "sms-no-match".tr(),
        fontSize: 14,
        textColor: Theme.of(context).colorScheme.error,
      );
    }
    if (preview.namedCaptures.isEmpty) {
      return TextFont(
        text: "sms-pattern-matched-no-named-groups".tr(),
        fontSize: 14,
        textColor: getColor(context, "textLight"),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: preview.namedCaptures.entries.map((e) {
        return Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 6),
          child: TextFont(
            text: "${e.key}: ${e.value}",
            fontSize: 14,
            textColor: Colors.green.shade700,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }
}
