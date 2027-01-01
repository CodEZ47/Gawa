// Small shared pieces for the group screens (docs/supabase-design.md §9.9):
// plain words, amounts in large type, semantics labels on avatars and amounts.

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/money.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

GroupsRepository? get groupsRepo => GawaGroups.instance?.repository;

String money(int minor, String currency) => formatMinor(minor, currency);

/// "You" for me, otherwise the member's name.
String memberName(GroupView view, String? memberId) {
  if (memberId == null) return "cg-someone".tr();
  if (memberId == view.myId) return "cg-you".tr();
  return view.member(memberId)?.displayName ?? "cg-someone".tr();
}

bool isPlaceholder(CloudGroupMember m) =>
    m.userId == null && m.status == 'active';

IconData icon(IconData rounded, IconData outlined) =>
    appStateSettings["outlinedIcons"] == true ? outlined : rounded;

/// A member's initial in a circle. [label] is read by screen readers.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar(this.name, {super.key, this.size = 36, this.me = false});
  final String name;
  final double size;
  final bool me;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;
    final String initial =
        name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: me ? c.primaryContainer : c.secondaryContainer,
        ),
        child: TextFont(
          text: initial,
          fontSize: size * 0.42,
          fontWeight: FontWeight.bold,
          textColor: me ? c.onPrimaryContainer : c.onSecondaryContainer,
        ),
      ),
    );
  }
}

/// My balance in a group in plain words, with its colour.
(String, Color) balanceWords(BuildContext context, int net, String currency) {
  if (net > 0) {
    return (
      "cg-you-get-back".tr(namedArgs: {"amount": money(net, currency)}),
      getColor(context, "incomeAmount")
    );
  }
  if (net < 0) {
    return (
      "cg-you-owe".tr(namedArgs: {"amount": money(-net, currency)}),
      getColor(context, "expenseAmount")
    );
  }
  return ("cg-settled-up".tr(), getColor(context, "textLight"));
}

/// The clock shown on anything not yet on the server (§8.5).
class PendingIcon extends StatelessWidget {
  const PendingIcon({super.key, this.problem = false});
  final bool problem;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: problem ? "cg-sync-problem".tr() : "cg-pending".tr(),
      child: Icon(
        problem
            ? icon(Icons.error_rounded, Icons.error_outline)
            : icon(Icons.schedule_rounded, Icons.schedule_outlined),
        size: 16,
        color: problem
            ? Theme.of(context).colorScheme.error
            : getColor(context, "textLight"),
      ),
    );
  }
}

/// A rounded card like the rest of the app.
class CgCard extends StatelessWidget {
  const CgCard({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: getColor(context, "standardContainerColor"),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(top: 18, bottom: 8, start: 4),
        child: TextFont(
          text: text,
          fontSize: 15,
          fontWeight: FontWeight.bold,
          textColor: getColor(context, "textLight"),
        ),
      );
}

void showMessage(String title, {String? description, VoidCallback? onTap}) {
  openSnackbar(SnackbarMessage(
    title: title,
    description: description,
    onTap: onTap,
    icon: icon(Icons.info_rounded, Icons.info_outline),
    timeout: Duration(milliseconds: onTap == null ? 3500 : 6000),
  ));
}

/// Runs an online action with a loading popup; failures become a snackbar in
/// plain words. Returns null when it failed.
Future<T?> runOnline<T>(
    BuildContext context, Future<T> Function() action) async {
  openLoadingPopup(context);
  try {
    final T result = await action();
    if (context.mounted) popRoute(context);
    return result;
  } on GroupActionException catch (e) {
    if (context.mounted) popRoute(context);
    showMessage(e.offline ? "cg-needs-internet".tr() : e.message);
  } catch (e) {
    if (context.mounted) popRoute(context);
    showMessage("cg-something-went-wrong".tr(), description: e.toString());
  }
  return null;
}

/// A local-first action (works offline); failures become a snackbar.
Future<bool> runLocal(Future<void> Function() action) async {
  try {
    await action();
    return true;
  } on GroupActionException catch (e) {
    showMessage(e.message);
  } catch (e) {
    showMessage("cg-something-went-wrong".tr(), description: e.toString());
  }
  return false;
}

/// A yes/no question; true when confirmed.
Future<bool> confirm(BuildContext context,
    {required String title,
    String? description,
    required String yes,
    IconData? iconData}) async {
  final result = await openPopup(
    context,
    title: title,
    description: description,
    icon: iconData,
    onCancel: () => popRoute(context, false),
    onCancelLabel: "cancel".tr(),
    onSubmit: () => popRoute(context, true),
    onSubmitLabel: yes,
  );
  return result == true;
}

/// Asks for a short text (a name). Null when cancelled.
Future<String?> askText(BuildContext context,
    {required String title,
    String initial = '',
    String? hint,
    int maxLength = 60}) async {
  final TextEditingController controller = TextEditingController(text: initial);
  final String? result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("cancel".tr())),
        TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text("cg-ok".tr())),
      ],
    ),
  );
  if (result == null || result.isEmpty) return null;
  return result;
}

/// "today", "yesterday", or a short date.
String shortDate(DateTime t) {
  final DateTime now = DateTime.now();
  final DateTime d = DateTime(t.year, t.month, t.day);
  final int days = DateTime(now.year, now.month, now.day).difference(d).inDays;
  if (days == 0) return "today".tr();
  if (days == 1) return "yesterday".tr();
  return DateFormat.MMMd().format(t);
}

/// Shared category key → label.
String categoryKeyLabel(String key) => "cg-category-$key".tr();

const List<String> kCommonGroupCurrencies = [
  'RWF',
  'USD',
  'EUR',
  'KES',
  'UGX',
  'TZS',
  'GBP',
];
