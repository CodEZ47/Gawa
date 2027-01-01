// SMS options above the rules: "Track messages from", the catch-up scan,
// and "Import past messages" (preview the count, then create drafts).

import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/services/sms_import.dart';
import 'package:budget/services/sms_service.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/settingsContainers.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

String _day(DateTime d) => DateFormat.yMMMd().format(d);

class SmsOptions extends StatefulWidget {
  const SmsOptions({super.key});

  @override
  State<SmsOptions> createState() => _SmsOptionsState();
}

class _SmsOptionsState extends State<SmsOptions> {
  final SmsService sms = SmsService.instance;

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: sms.trackFrom.isAfter(now) ? now : sms.trackFrom,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      helpText: "sms-track-from".tr(),
    );
    if (picked == null) return;
    await sms.setTrackFrom(picked);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SettingsContainer(
        title: "sms-track-from".tr(),
        description: "sms-track-from-description"
            .tr(namedArgs: {"date": _day(sms.trackFrom)}),
        icon: Icons.event_rounded,
        onTap: _pickDate,
      ),
      SettingsContainerSwitch(
        title: "sms-catch-up".tr(),
        description: "sms-catch-up-description".tr(),
        icon: Icons.sync_rounded,
        initialValue: appStateSettings["smsCatchUp"] == true,
        onSwitched: (bool value) async {
          if (value && !await sms.requestPermission(SmsPermission.read)) {
            openSnackbar(SnackbarMessage(
                title: "sms-read-permission-needed".tr(),
                icon: Icons.sms_failed_rounded));
            return false;
          }
          await updateSettings("smsCatchUp", value, updateGlobalState: false);
          if (value) {
            final int made = await sms.catchUp();
            if (made > 0) {
              openSnackbar(SnackbarMessage(
                  title: "sms-drafts-created"
                      .plural(made, namedArgs: {"count": "$made"}),
                  icon: Icons.check_rounded));
            }
          }
          return true;
        },
      ),
      SettingsContainer(
        title: "sms-import-past".tr(),
        description: "sms-import-past-description".tr(),
        icon: Icons.move_to_inbox_rounded,
        onTap: () => pushRoute(context, const SmsImportPage()),
      ),
    ]);
  }
}

class SmsImportPage extends StatefulWidget {
  const SmsImportPage({super.key});

  @override
  State<SmsImportPage> createState() => _SmsImportPageState();
}

class _SmsImportPageState extends State<SmsImportPage> {
  final SmsService sms = SmsService.instance;
  bool? allowed;
  List<String> senders = [];
  final Set<String> chosen = {};
  List<SmsCandidate>? found;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // READ_SMS is asked for here, when the user opens this, and nowhere else.
    final bool ok = await sms.requestPermission(SmsPermission.read);
    final List<SmsRule> rules = await sms.importer().activeRules();
    final List<String> names = {
      for (final r in rules) r.senderName.toLowerCase().trim()
    }.toList()
      ..sort();
    if (!mounted) return;
    setState(() {
      allowed = ok;
      senders = names;
      chosen.addAll(names);
    });
  }

  Future<void> _find() async {
    setState(() {
      busy = true;
      found = null;
    });
    try {
      final List<SmsCandidate> c = await sms.previewImport(chosen);
      if (mounted) setState(() => found = c);
    } catch (e) {
      openSnackbar(SnackbarMessage(
          title: "sms-import-failed".tr(), icon: Icons.error_rounded));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _import() async {
    final List<SmsCandidate>? c = found;
    if (c == null || c.isEmpty) return;
    setState(() => busy = true);
    final int made = await sms.runImport(c);
    if (!mounted) return;
    openSnackbar(SnackbarMessage(
        title: "sms-drafts-created".plural(made, namedArgs: {"count": "$made"}),
        icon: Icons.check_rounded));
    popRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final List<SmsCandidate>? c = found;
    return PageFramework(
      title: "sms-import-past".tr(),
      dragDownToDismiss: true,
      horizontalPaddingConstrained: true,
      listWidgets: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: TextFont(
            text: "sms-import-explainer"
                .tr(namedArgs: {"date": _day(sms.trackFrom)}),
            fontSize: 15,
            maxLines: 6,
            textColor: getColor(context, "textLight"),
          ),
        ),
        if (allowed == false)
          Padding(
            padding: const EdgeInsets.all(18),
            child: TextFont(
                text: "sms-read-permission-needed".tr(),
                fontSize: 16,
                maxLines: 4),
          ),
        if (allowed == true) ...[
          for (final String s in senders)
            CheckboxListTile(
              value: chosen.contains(s),
              title: Text(s.toUpperCase()),
              onChanged: (v) => setState(() {
                found = null;
                v == true ? chosen.add(s) : chosen.remove(s);
              }),
            ),
          const SizedBox(height: 12),
          if (c == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Button(
                label: "sms-find-messages".tr(),
                onTap: chosen.isEmpty || busy ? () {} : _find,
                disabled: chosen.isEmpty || busy,
              ),
            ),
          if (c != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: TextFont(
                text: "sms-messages-found"
                    .plural(c.length, namedArgs: {"count": "${c.length}"}),
                fontSize: 22,
                fontWeight: FontWeight.bold,
                maxLines: 2,
              ),
            ),
            for (final SmsCandidate x in c.take(50))
              ListTile(
                dense: true,
                title: Text(SmsImporter.titleFor(x)),
                subtitle: Text(_day(x.sms.date)),
                trailing: Text(
                    "${x.isIncome ? '+' : '−'}${x.amount.toStringAsFixed(x.amount % 1 == 0 ? 0 : 2)}"),
              ),
            if (c.length > 50)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: TextFont(
                    text: "sms-and-more"
                        .tr(namedArgs: {"count": "${c.length - 50}"}),
                    fontSize: 14),
              ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Button(
                label: c.isEmpty
                    ? "sms-nothing-new".tr()
                    : "sms-create-drafts"
                        .plural(c.length, namedArgs: {"count": "${c.length}"}),
                onTap: c.isEmpty || busy ? () {} : _import,
                disabled: c.isEmpty || busy,
              ),
            ),
          ],
        ],
        const SizedBox(height: 40),
      ],
    );
  }
}
