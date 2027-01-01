// "Couldn't sync. Tap to review." (§8.3, §8.4): changes the server refused,
// and conflicts where someone else changed the same expense meanwhile.
// Conflict: Re-apply mine or Keep theirs. Nothing is lost either way (the
// server keeps every version).

import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/services/supabase/supabase_gateway.dart';
import 'package:budget/services/supabase/outbox_service.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SyncProblemsPage extends StatelessWidget {
  const SyncProblemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final GawaGroups? groups = GawaGroups.instance;
    return PageFramework(
      title: "cg-sync-problems".tr(),
      dragDownToDismiss: true,
      horizontalPaddingConstrained: true,
      getExtraHorizontalPadding: (_) => 13,
      listWidgets: [
        if (groups != null)
          StreamBuilder<List<OutboxEntry>>(
            stream: groups.sync.outbox.watchProblems(),
            builder: (context, snapshot) {
              final entries = snapshot.data ?? const [];
              if (snapshot.hasData && entries.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: TextFont(
                    text: "cg-no-sync-problems".tr(),
                    fontSize: 16,
                    textAlign: TextAlign.center,
                    textColor: getColor(context, "textLight"),
                  ),
                );
              }
              return Column(children: [
                for (final e in entries) _ProblemCard(entry: e),
              ]);
            },
          ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.entry});
  final OutboxEntry entry;

  bool get conflict => entry.status == 'conflict';

  /// My change in a few words, from the payload that wasn't accepted.
  String mine() {
    Map<String, dynamic> p;
    try {
      p = (jsonDecode(entry.payloadJson) as Map).cast<String, dynamic>();
    } catch (_) {
      p = const {};
    }
    final String currency = '${p['currency'] ?? ''}';
    switch (entry.op) {
      case OutboxOp.saveExpense:
        return "${p['title'] ?? ''} · ${p['amount_minor'] is int ? money(p['amount_minor'] as int, currency) : ''}";
      case OutboxOp.saveSettlement:
        return p['amount_minor'] is int
            ? money(p['amount_minor'] as int, currency)
            : '';
      case OutboxOp.addPlaceholder:
      case OutboxOp.renameMember:
        return '${p['display_name'] ?? ''}';
      default:
        return "cg-op-${entry.op}".tr();
    }
  }

  Future<String?> theirs() async {
    final db = GawaGroups.instance!.repository.db;
    final CloudExpense? e = await (db.select(db.cloudExpenses)
          ..where((t) => t.id.equals(entry.entityId)))
        .getSingleOrNull();
    if (e != null) {
      return "${e.title} · ${money(e.amountMinor, e.currency)}${e.deletedAt != null ? ' · ${"cg-deleted".tr()}' : ''}";
    }
    final CloudSettlement? s = await (db.select(db.cloudSettlements)
          ..where((t) => t.id.equals(entry.entityId)))
        .getSingleOrNull();
    if (s != null) return money(s.amountMinor, s.currency);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final GawaGroups groups = GawaGroups.instance!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CgCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFont(
              text:
                  conflict ? "cg-conflict-title".tr() : "cg-refused-title".tr(),
              fontSize: 17,
              fontWeight: FontWeight.bold,
              maxLines: 3,
            ),
            const SizedBox(height: 6),
            if (!conflict && entry.lastError != null)
              TextFont(
                text: entry.lastError!,
                fontSize: 15,
                maxLines: 5,
                textColor: getColor(context, "textLight"),
              ),
            const SizedBox(height: 6),
            TextFont(
              text: "cg-your-version".tr(namedArgs: {"what": mine()}),
              fontSize: 15,
              maxLines: 3,
            ),
            if (conflict)
              FutureBuilder<String?>(
                future: theirs(),
                builder: (context, snapshot) => TextFont(
                  text: "cg-their-version"
                      .tr(namedArgs: {"what": snapshot.data ?? "…"}),
                  fontSize: 15,
                  maxLines: 3,
                ),
              ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: Button(
                  label:
                      conflict ? "cg-reapply-mine".tr() : "cg-try-again".tr(),
                  onTap: () => runLocal(() async {
                    await groups.sync.outbox.reapply(entry.id);
                    await groups.sync.sync();
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Button(
                  label: conflict ? "cg-keep-theirs".tr() : "cg-discard".tr(),
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  textColor: Theme.of(context).colorScheme.onSecondaryContainer,
                  onTap: () => runLocal(() async {
                    try {
                      await groups.sync.discard(entry.id);
                    } on GatewayException catch (e) {
                      if (!e.network) rethrow;
                      throw GroupActionException("cg-needs-internet".tr(),
                          offline: true);
                    }
                  }),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
