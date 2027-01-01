// Screen 1: Add expense (docs/supabase-design.md §9.9).
// The common case is fast: amount, title, Save. "Who paid?" and "Split" are
// one row each; date, category and itemizing sit under "More options".

import 'package:budget/colors.dart';
import 'package:budget/database/cloud_tables.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/cloud_groups/amountPad.dart';
import 'package:budget/pages/cloud_groups/cg_common.dart';
import 'package:budget/pages/cloud_groups/expense/expense_labels.dart';
import 'package:budget/pages/cloud_groups/expense/itemsPage.dart';
import 'package:budget/pages/cloud_groups/expense/reviewPage.dart';
import 'package:budget/pages/cloud_groups/expense/splitSheet.dart';
import 'package:budget/pages/cloud_groups/expense/whoPaidSheet.dart';
import 'package:budget/services/expense_editor.dart';
import 'package:budget/services/groups_repository.dart';
import 'package:budget/services/money.dart';
import 'package:budget/services/split_calculator.dart';
import 'package:budget/services/supabase/payloads.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/pageFramework.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectChips.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/widgets/util/showDatePicker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

const String _lastGroupSetting = "gawaLastGroupId";

List<EditorMember> editorMembers(GroupView v,
        {Set<String> alsoInclude = const {}}) =>
    [
      for (final m in v.members)
        if (m.status == 'active' || alsoInclude.contains(m.id))
          EditorMember(m.id, memberName(v, m.id), isMe: m.id == v.myId),
    ];

/// What a transaction brings to "Split with group" (§9.6): amount, date,
/// category and the editable title (its name, never its note or SMS text).
class SplitPrefill {
  const SplitPrefill({
    required this.amountAbs,
    required this.title,
    required this.date,
    required this.categoryPk,
    required this.currency,
    this.note,
    this.linkTransactionPk,
  });
  final double amountAbs;
  final String title;
  final DateTime date;
  final String? categoryPk;

  /// The wallet's currency: it must be the group's.
  final String? currency;
  final String? note;

  /// A saved transaction becomes my share (or the personal part).
  final String? linkTransactionPk;
}

/// From a group's ➕, or from a transaction's "Split with group". True when
/// an expense was saved.
Future<bool> openAddSharedExpense(BuildContext context,
    {String? groupId, SplitPrefill? prefill}) async {
  final GroupsRepository? repo = groupsRepo;
  if (repo == null) return false;
  final String? id = groupId ?? await _defaultGroupId(repo);
  if (id == null) {
    showMessage("cg-no-group-to-split".tr());
    return false;
  }
  final GroupView? v = await repo.loadGroup(id);
  if (v == null || v.myId == null || !context.mounted) return false;
  final ExpenseEditor editor = await _newEditor(v, prefill: prefill);
  if (!context.mounted) return false;
  final dynamic saved =
      await pushRoute(context, AddSharedExpensePage(editor: editor, view: v));
  return saved == true;
}

Future<ExpenseEditor> _newEditor(GroupView v,
    {SplitPrefill? prefill, ExpenseEditor? carry}) async {
  final SplitPrefill? t = prefill;
  return ExpenseEditor(
    groupId: v.group.id,
    currency: v.group.currency,
    members: editorMembers(v),
    myId: v.myId!,
    amountMinor: carry?.amountMinor ??
        (t == null ? 0 : toMinor(t.amountAbs, v.group.currency)),
    title: carry?.title ?? t?.title ?? '',
    spentAt: carry?.spentAt ?? t?.date,
    categoryKey: carry?.categoryKey ??
        (t?.categoryPk == null
            ? 'other'
            : await _categoryKeyFor(t!.categoryPk!)),
    linkTransactionPk: carry?.linkTransactionPk ?? t?.linkTransactionPk,
    localNote: carry?.localNote ?? t?.note,
    sourceCurrency: carry?.sourceCurrency ?? t?.currency,
  );
}

/// The shared key for a local category: the user's mapping, the defaults,
/// else "other" (§4.2).
Future<String> _categoryKeyFor(String categoryPk) async {
  final mapped = await (database.select(database.sharedCategoryMap)
        ..where((t) => t.localCategoryPk.equals(categoryPk)))
      .get();
  if (mapped.isNotEmpty) return mapped.first.categoryKey;
  for (final e in kDefaultSharedCategoryPks.entries) {
    if (e.value == categoryPk) return e.key;
  }
  return 'other';
}

Future<String?> _defaultGroupId(GroupsRepository repo) async {
  final List<CloudGroup> groups = (await repo.watchGroups().first)
      .where((g) => g.archivedAt == null && g.myStatus == 'active')
      .toList();
  if (groups.isEmpty) return null;
  final String? last = appStateSettings[_lastGroupSetting] as String?;
  return groups.any((g) => g.id == last) ? last : groups.first.id;
}

/// Edit a saved expense: the shared part from the cache and my personal
/// items from this phone.
Future<void> openEditSharedExpense(BuildContext context,
    {required String groupId, required String expenseId}) async {
  final GroupsRepository repo = groupsRepo!;
  final GroupView? v = await repo.loadGroup(groupId);
  if (v == null || v.myId == null) return;
  final ExpenseWithSplit? e =
      v.expenses.where((x) => x.expense.id == expenseId).firstOrNull;
  if (e == null) return;
  final shares = await (repo.db.select(repo.db.cloudExpenseShares)
        ..where((t) => t.expenseId.equals(expenseId)))
      .get();
  final ExpenseEditor editor = ExpenseEditor.fromSaved(
    expense: e.expense,
    payers: e.payers,
    shares: shares,
    items: e.items,
    personal: await repo.personalItemsOf(expenseId),
    members:
        editorMembers(v, alsoInclude: {...e.payers.keys, ...e.shares.keys}),
    myId: v.myId!,
  );
  if (!context.mounted) return;
  await pushRoute(context, AddSharedExpensePage(editor: editor, view: v));
}

/// Saves through the repository (cache + outbox, works offline).
Future<bool> saveEditor(ExpenseEditor e) async {
  final built = e.built;
  if (built == null) return false;
  final bool ok = await runLocal(() =>
      groupsRepo!.saveExpense(built, linkTransactionPk: e.linkTransactionPk));
  if (ok) {
    await updateSettings(_lastGroupSetting, e.groupId,
        updateGlobalState: false);
    showMessage(
        e.editing ? "cg-expense-updated".tr() : "cg-expense-added".tr());
  }
  return ok;
}

class AddSharedExpensePage extends StatefulWidget {
  const AddSharedExpensePage(
      {super.key, required this.editor, required this.view});
  final ExpenseEditor editor;
  final GroupView view;

  @override
  State<AddSharedExpensePage> createState() => _AddSharedExpensePageState();
}

class _AddSharedExpensePageState extends State<AddSharedExpensePage> {
  late ExpenseEditor e = widget.editor;
  late GroupView view = widget.view;
  late final TextEditingController titleController =
      TextEditingController(text: e.title);
  bool moreOptions = false;

  @override
  void initState() {
    super.initState();
    // A new expense starts on the number pad.
    if (!e.editing && e.amountMinor == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickAmount());
    }
  }

  Future<void> _pickAmount() async {
    final int? v = await pickAmount(context,
        currency: e.currency, initialMinor: e.amountMinor);
    if (v != null) e.update(() => e.amountMinor = v);
  }

  Future<void> _switchGroup() async {
    final List<CloudGroup> groups = (await groupsRepo!.watchGroups().first)
        .where((g) => g.archivedAt == null && g.myStatus == 'active')
        .toList();
    if (!mounted || groups.length < 2) return;
    final CloudGroup? picked = await openBottomSheet(
      context,
      PopupFramework(
        title: "cg-which-group".tr(),
        child: Column(children: [
          for (final g in groups)
            ListTile(
              title: Text(g.name),
              subtitle: Text(g.currency),
              selected: g.id == e.groupId,
              onTap: () => popRoute(context, g),
            ),
        ]),
      ),
    );
    if (picked == null || picked.id == e.groupId) return;
    final GroupView? v = await groupsRepo!.loadGroup(picked.id);
    if (v == null || v.myId == null) return;
    final ExpenseEditor next = await _newEditor(v, carry: e);
    setState(() {
      view = v;
      e = next;
    });
  }

  /// Items → Review → Save closes this screen too.
  Future<void> _openItems() async {
    final dynamic saved =
        await pushRoute(context, ItemsPage(editor: e, view: view));
    if (saved == true && mounted) popRoute(context, true);
  }

  Future<void> _primary() async {
    if (e.needsReview) {
      final bool? saved =
          await pushRoute(context, ReviewPage(editor: e, view: view));
      if (saved == true && mounted) popRoute(context, true);
      return;
    }
    if (await saveEditor(e) && mounted) popRoute(context, true);
  }

  String get splitValue {
    if (e.itemized) {
      return "cg-itemized-n".tr(namedArgs: {"count": "${e.items.length}"});
    }
    final String who = e.everyone
        ? "cg-everyone-n".tr(namedArgs: {"count": "${e.participants.length}"})
        : "${e.participants.length}";
    final String how = switch (e.method) {
      SplitMethod.shares => "cg-portions".tr(),
      SplitMethod.exact => "cg-exact-amounts".tr(),
      SplitMethod.percent => "cg-percent".tr(),
      _ => "cg-equally".tr(),
    };
    return "$how · $who";
  }

  String get payerValue =>
      e.severalPayers ? "cg-several-people".tr() : memberName(view, e.payerId);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: e,
      builder: (context, _) {
        final EditorIssue? issue = e.issue;
        final String summary = summaryLine(e, view);
        return PageFramework(
          title: e.editing ? "cg-edit-expense".tr() : "cg-add-expense".tr(),
          dragDownToDismiss: true,
          horizontalPaddingConstrained: true,
          getExtraHorizontalPadding: (_) => 13,
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ActionChip(
                label: Text(view.group.name),
                avatar: e.editing
                    ? null
                    : const Icon(Icons.arrow_drop_down_rounded),
                onPressed: e.editing ? null : _switchGroup,
              ),
            ),
          ],
          staticOverlay: Align(
            alignment: Alignment.bottomCenter,
            child: _BottomBar(
              summary: summary,
              label: issue != null
                  ? issueLabel(issue, e.currency)
                  : e.needsReview
                      ? "cg-next".tr()
                      : "cg-save".tr(),
              disabled: issue != null,
              onTap: _primary,
            ),
          ),
          listWidgets: [
            BigAmount(
              text: money(e.amountMinor, e.currency),
              semanticsLabel: "cg-amount-tap-to-change".tr(),
              onTap: _pickAmount,
            ),
            TextInput(
              labelText: "cg-title-hint".tr(),
              controller: titleController,
              padding: EdgeInsetsDirectional.zero,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => e.update(() => e.title = v),
            ),
            const SizedBox(height: 12),
            _Row(
              label: "cg-who-paid".tr(),
              value: payerValue,
              onTap: () => openWhoPaidSheet(context, editor: e, view: view),
            ),
            _Row(
              label: "cg-split".tr(),
              value: splitValue,
              onTap: () async {
                if (e.itemized) {
                  await _openItems();
                } else if (await openSplitSheet(context,
                    editor: e, view: view)) {
                  await _openItems();
                }
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => moreOptions = !moreOptions),
                icon: Icon(moreOptions
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded),
                label: Text(moreOptions
                    ? "cg-fewer-options".tr()
                    : "cg-more-options".tr()),
              ),
            ),
            AnimatedExpanded(
              expand: moreOptions,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Row(
                    label: "cg-date".tr(),
                    value: DateFormat.yMMMd().format(e.spentAt),
                    onTap: () async {
                      final DateTime? d =
                          await showCustomDatePicker(context, e.spentAt);
                      if (d != null) {
                        e.update(() => e.spentAt = DateTime(d.year, d.month,
                            d.day, e.spentAt.hour, e.spentAt.minute));
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: TextFont(
                      text: "cg-category".tr(),
                      fontSize: 15,
                      textColor: getColor(context, "textLight"),
                    ),
                  ),
                  SelectChips<String>(
                    items: kSharedCategoryKeys,
                    getSelected: (k) => k == e.categoryKey,
                    onSelected: (k) => e.update(() => e.categoryKey = k),
                    getLabel: categoryKeyLabel,
                    padding: EdgeInsetsDirectional.zero,
                  ),
                  if (!e.itemized)
                    _Row(
                      label: "cg-itemize-the-bill".tr(),
                      value: "",
                      onTap: () {
                        e.startItemizing();
                        _openItems();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 160),
          ],
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      borderRadius: 14,
      color: Colors.transparent,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              TextFont(text: label, fontSize: 16),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                  child: TextFont(
                    text: value,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    maxLines: 2,
                  ),
                ),
                Icon(
                    icon(Icons.chevron_right_rounded,
                        Icons.chevron_right_outlined),
                    color: getColor(context, "textLight")),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// One persistent summary bar and one primary button (§9.9).
class _BottomBar extends StatelessWidget {
  const _BottomBar(
      {required this.summary,
      required this.label,
      required this.disabled,
      required this.onTap});
  final String summary;
  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (summary.isNotEmpty)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextFont(
                      text: summary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ),
                ),
              Button(label: label, disabled: disabled, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}
