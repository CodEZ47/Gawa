import 'dart:convert';

import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/models/transaction_item.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectAmount.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Persisted split configuration for a transaction (before DB row exists).
class SplitExpenseDraft {
  SplitExpenseDraft({
    required this.groupId,
    required this.groupName,
    required this.payerMemberId,
    required this.payerMemberName,
    required this.splitsJson,
    required this.totalAmount,
    this.removeSplit = false,
  });

  final String groupId;
  final String groupName;
  final String payerMemberId;
  final String payerMemberName;
  final String splitsJson;
  final double totalAmount;
  final bool removeSplit;

  static Future<SplitExpenseDraft?> fromSharedExpense(SharedExpense se) async {
    final group = await (database.select(database.groups)
          ..where((t) => t.id.equals(se.groupId)))
        .getSingleOrNull();
    final payer = await (database.select(database.groupMembers)
          ..where((t) => t.id.equals(se.payerId)))
        .getSingleOrNull();
    if (group == null || payer == null) return null;
    return SplitExpenseDraft(
      groupId: se.groupId,
      groupName: group.name,
      payerMemberId: se.payerId,
      payerMemberName: payer.name,
      splitsJson: se.splitsJson,
      totalAmount: se.totalAmount,
    );
  }
}

List<double> _splitEqualCents(double total, int n) {
  if (n <= 0) return [];
  final cents = (total * 100).round();
  final base = cents ~/ n;
  final rem = cents % n;
  return List.generate(n, (i) => (base + (i < rem ? 1 : 0)) / 100.0);
}

class SplitExpenseSheet extends StatefulWidget {
  const SplitExpenseSheet({
    super.key,
    required this.totalAmountAbs,
    required this.walletPk,
    this.initialDraft,
    this.transactionLineItems,
    this.onTransactionLineItemsChanged,
  });

  final double totalAmountAbs;
  final String walletPk;
  final SplitExpenseDraft? initialDraft;
  /// When non-null, user can tag each line as group vs personal for future sync.
  final List<TransactionItem>? transactionLineItems;
  final ValueChanged<List<TransactionItem>>? onTransactionLineItemsChanged;

  @override
  State<SplitExpenseSheet> createState() => _SplitExpenseSheetState();
}

class _SplitExpenseSheetState extends State<SplitExpenseSheet> {
  List<Group> _groups = [];
  Group? _selectedGroup;
  List<GroupMember> _members = [];
  final Set<String> _includedMemberIds = {};
  String? _payerMemberId;
  bool _equalSplit = true;
  final Map<String, double> _customAmounts = {};
  bool _loading = true;
  late List<TransactionItem> _lineItems;

  static const double _splitEpsilon = 0.009;

  /// Amount split among members: sum of group-tagged line items when applicable.
  double get _splitTotal {
    if (_lineItems.isEmpty) return widget.totalAmountAbs;
    final groupSum = sumGroupTaggedItemAmounts(_lineItems);
    if (groupSum <= _splitEpsilon) return widget.totalAmountAbs;
    return groupSum;
  }

  bool get _selectedGroupIsDisabled =>
      _selectedGroup?.disabledAt != null;

  @override
  void initState() {
    super.initState();
    _lineItems = List<TransactionItem>.from(
      widget.transactionLineItems ?? const [],
    );
    _load();
  }

  @override
  void didUpdateWidget(covariant SplitExpenseSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transactionLineItems != oldWidget.transactionLineItems) {
      _lineItems = List<TransactionItem>.from(
        widget.transactionLineItems ?? const [],
      );
    }
  }

  Future<void> _load() async {
    final all = await (database.select(database.groups)
          ..orderBy([(t) => OrderingTerm.desc(t.dateCreated)]))
        .get();
    final active = all.where((g) => g.disabledAt == null).toList();
    final initialId = widget.initialDraft?.groupId;
    Group? frozenInitial;
    if (initialId != null) {
      for (final g in all) {
        if (g.id == initialId && g.disabledAt != null) {
          frozenInitial = g;
          break;
        }
      }
    }
    final merged = <Group>[
      if (frozenInitial != null) frozenInitial,
      ...active.where((g) => g.id != frozenInitial?.id),
    ];
    if (!mounted) return;
    setState(() {
      _groups = merged;
      _loading = false;
    });
    if (widget.initialDraft != null) {
      Group? found;
      for (final g in merged) {
        if (g.id == widget.initialDraft!.groupId) {
          found = g;
          break;
        }
      }
      if (found != null) {
        await _selectGroup(found);
        if (widget.initialDraft!.splitsJson.isNotEmpty) {
          _applyInitialDraft(widget.initialDraft!);
        }
      }
    }
  }

  void _applyInitialDraft(SplitExpenseDraft d) {
    try {
      final List<dynamic> raw = json.decode(d.splitsJson) as List<dynamic>;
      _includedMemberIds.clear();
      _customAmounts.clear();
      for (final e in raw) {
        if (e is! Map) continue;
        final id = e['memberId']?.toString();
        if (id == null) continue;
        _includedMemberIds.add(id);
        final amt = (e['amount'] as num?)?.toDouble() ?? 0;
        _customAmounts[id] = amt;
      }
      _payerMemberId = d.payerMemberId;
      _equalSplit = false;
    } catch (_) {}
    setState(() {});
  }

  Future<void> _selectGroup(Group g) async {
    final members = await (database.select(database.groupMembers)
          ..where((t) => t.groupId.equals(g.id)))
        .get();
    if (!mounted) return;
    setState(() {
      _selectedGroup = g;
      _members = members;
      _includedMemberIds.clear();
      _customAmounts.clear();
      for (final m in members) {
        _includedMemberIds.add(m.id);
      }
      GroupMember? payerMember;
      for (final m in members) {
        if (m.isCurrentDevice == true) {
          payerMember = m;
          break;
        }
      }
      _payerMemberId =
          payerMember?.id ?? (members.isNotEmpty ? members.first.id : null);
      _redistributeEqual();
    });
  }

  List<GroupMember> get _includedMembers =>
      _members.where((m) => _includedMemberIds.contains(m.id)).toList();

  void _redistributeEqual() {
    if (!_equalSplit) return;
    final list = _includedMembers;
    if (list.isEmpty) return;
    final parts = _splitEqualCents(_splitTotal, list.length);
    for (var i = 0; i < list.length; i++) {
      _customAmounts[list[i].id] = parts[i];
    }
    setState(() {});
  }

  double _sumIncluded() {
    double s = 0;
    for (final m in _includedMembers) {
      s += _customAmounts[m.id] ?? 0;
    }
    return s;
  }

  String _money(BuildContext context, double v) {
    return convertToMoney(
      Provider.of<AllWallets>(context, listen: false),
      v,
      currencyKey: Provider.of<AllWallets>(context, listen: false)
          .indexedByPk[widget.walletPk]
          ?.currency,
      decimals: Provider.of<AllWallets>(context, listen: false)
          .indexedByPk[widget.walletPk]
          ?.decimals,
    );
  }

  Future<void> _editAmount(BuildContext context, GroupMember m) async {
    final current = _customAmounts[m.id] ?? 0;
    final picked = await openBottomSheet(
      context,
      popupWithKeyboard: true,
      PopupFramework(
        title: "set-amount".tr(),
        underTitleSpace: false,
        child: SelectAmount(
          setSelectedAmount: (_, __) {},
          amountPassed: current == 0 ? "" : current.toString(),
          popWithAmount: true,
          walletPkForCurrency: widget.walletPk,
          nextLabel: "set-amount".tr(),
        ),
      ),
    );
    if (picked is! num) return;
    setState(() {
      _customAmounts[m.id] = picked.toDouble().abs();
      _equalSplit = false;
    });
  }

  /// Returns a [SplitExpenseDraft] to the opener; the parent persists the split
  /// when saving the transaction and then mirrors the row to Firestore from
  /// `addTransactionPage.dart` (not from this sheet).
  void _confirm(BuildContext context) {
    if (_selectedGroup == null || _payerMemberId == null) return;
    final included = _includedMembers;
    if (included.isEmpty) return;
    if ((_sumIncluded() - _splitTotal).abs() > 0.009) return;

    final payer = _members.cast<GroupMember?>().firstWhere(
          (m) => m?.id == _payerMemberId,
          orElse: () => null,
        );
    if (payer == null) return;

    final splits = <Map<String, dynamic>>[];
    for (final m in _members) {
      final amt = _includedMemberIds.contains(m.id)
          ? (_customAmounts[m.id] ?? 0)
          : 0.0;
      splits.add({
        'memberId': m.id,
        'amount': amt,
        'settled': false,
        'settledAt': null,
      });
    }

    Navigator.of(context).pop(
      SplitExpenseDraft(
        groupId: _selectedGroup!.id,
        groupName: _selectedGroup!.name,
        payerMemberId: payer.id,
        payerMemberName: payer.name,
        splitsJson: json.encode(splits),
        totalAmount: _splitTotal,
      ),
    );
  }

  void _removeSplit(BuildContext context) {
    Navigator.of(context).pop(
      SplitExpenseDraft(
        groupId: '',
        groupName: '',
        payerMemberId: '',
        payerMemberName: '',
        splitsJson: '[]',
        totalAmount: 0,
        removeSplit: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsetsDirectional.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.initialDraft != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Button(
              label: "split-expense-remove".tr(),
              onTap: () => _removeSplit(context),
              color: Theme.of(context).colorScheme.errorContainer,
              textColor: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        TextFont(
          text: "split-expense-total".tr() +
              ": ${_money(context, _splitTotal)}",
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        if ((_splitTotal - widget.totalAmountAbs).abs() > _splitEpsilon) ...[
          const SizedBox(height: 4),
          TextFont(
            text: "split-expense-transaction-total-hint".tr(namedArgs: {
              'amount': _money(context, widget.totalAmountAbs),
            }),
            fontSize: 12,
            textColor: getColor(context, "textLight"),
          ),
        ],
        if (_lineItems.isNotEmpty) ...[
          const SizedBox(height: 12),
          TextFont(
            text: "split-expense-line-items-title".tr(),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 4),
          TextFont(
            text: "split-expense-line-items-group-sum".tr(namedArgs: {
              'amount': _money(context, sumGroupTaggedItemAmounts(_lineItems)),
            }),
            fontSize: 12,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 6),
          ...List.generate(_lineItems.length, (i) {
            final it = _lineItems[i];
            return SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: TextFont(
                text: "${it.name} · ${_money(context, it.amount)}",
                fontSize: 13,
                maxLines: 2,
              ),
              subtitle: TextFont(
                text: it.isGroupItem
                    ? "transaction-items-flag-group".tr()
                    : "transaction-items-flag-personal".tr(),
                fontSize: 11,
                textColor: getColor(context, "textLight"),
              ),
              value: it.isGroupItem,
              onChanged: (bool? v) {
                setState(() {
                  _lineItems[i] = it.copyWith(isGroupItem: v ?? false);
                });
                widget.onTransactionLineItemsChanged
                    ?.call(List<TransactionItem>.from(_lineItems));
                if (mounted && _equalSplit) {
                  _redistributeEqual();
                }
              },
            );
          }),
        ],
        const SizedBox(height: 12),
        TextFont(
          text: "split-expense-pick-group".tr(),
          fontSize: 13,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 6),
        if (_groups.isEmpty)
          TextFont(
            text: "split-expense-no-groups".tr(),
            fontSize: 14,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _groups.map((g) {
              final sel = _selectedGroup?.id == g.id;
              return Tappable(
                onTap: () {
                  if (g.disabledAt != null &&
                      g.id != widget.initialDraft?.groupId) {
                    return;
                  }
                  _selectGroup(g);
                },
                borderRadius: 20,
                color: sel
                    ? Theme.of(context).colorScheme.primaryContainer
                    : getColor(context, "lightDarkAccentHeavyLight"),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12, vertical: 8),
                  child: TextFont(text: g.name, fontSize: 14),
                ),
              );
            }).toList(),
          ),
        if (_selectedGroup != null) ...[
          if (_selectedGroupIsDisabled)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: TextFont(
                text: 'gawa-group-disabled'.tr(),
                fontSize: 13,
                textColor: getColor(context, 'textLight'),
                maxLines: 4,
              ),
            ),
          const SizedBox(height: 16),
          TextFont(
            text: "split-expense-mode".tr(),
            fontSize: 13,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Tappable(
                  onTap: _selectedGroupIsDisabled
                      ? () {}
                      : () {
                    setState(() {
                      _equalSplit = true;
                      _redistributeEqual();
                    });
                  },
                  borderRadius: 12,
                  color: _equalSplit
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : getColor(context, "lightDarkAccentHeavyLight"),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
                    child: Center(
                      child: TextFont(text: "split-expense-equal".tr()),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Tappable(
                  onTap: _selectedGroupIsDisabled
                      ? () {}
                      : () {
                    setState(() {
                      _equalSplit = false;
                    });
                  },
                  borderRadius: 12,
                  color: !_equalSplit
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : getColor(context, "lightDarkAccentHeavyLight"),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
                    child: Center(
                      child: TextFont(text: "split-expense-custom".tr()),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFont(
            text: "split-expense-payer".tr(),
            fontSize: 13,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 4),
          ..._includedMembers.map((m) {
            return RadioListTile<String>(
              dense: true,
              value: m.id,
              groupValue: _payerMemberId,
              onChanged: _selectedGroupIsDisabled
                  ? null
                  : (v) {
                if (v != null) setState(() => _payerMemberId = v);
              },
              title: TextFont(text: m.name, fontSize: 14),
            );
          }),
          const SizedBox(height: 8),
          TextFont(
            text: "split-expense-members".tr(),
            fontSize: 13,
            textColor: getColor(context, "textLight"),
          ),
          const SizedBox(height: 4),
          ..._members.map((m) {
            final included = _includedMemberIds.contains(m.id);
            final amt = _customAmounts[m.id] ?? 0;
            return Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 6),
              child: Row(
                children: [
                  Checkbox(
                    value: included,
                    onChanged: _selectedGroupIsDisabled
                        ? null
                        : (v) {
                      setState(() {
                        if (v == true) {
                          _includedMemberIds.add(m.id);
                        } else {
                          _includedMemberIds.remove(m.id);
                          if (_payerMemberId == m.id) {
                            _payerMemberId = _includedMembers.isNotEmpty
                                ? _includedMembers.first.id
                                : null;
                          }
                        }
                        if (_equalSplit) {
                          _redistributeEqual();
                        }
                      });
                    },
                  ),
                  Expanded(child: TextFont(text: m.name, fontSize: 14)),
                  Tappable(
                    onTap: included && !_selectedGroupIsDisabled
                        ? () => _editAmount(context, m)
                        : () {},
                    borderRadius: 8,
                    color: included
                        ? getColor(context, "lightDarkAccentHeavyLight")
                        : Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 10, vertical: 6),
                      child: TextFont(
                        text: included ? _money(context, amt) : "—",
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          TextFont(
            text: "split-expense-running".tr() +
                ": ${_money(context, _sumIncluded())}",
            fontSize: 14,
            textColor: (_sumIncluded() - _splitTotal).abs() <= _splitEpsilon
                ? getColor(context, "incomeAmount")
                : Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Button(
            label: "confirm".tr(),
            disabled: _selectedGroup == null ||
                _selectedGroupIsDisabled ||
                _payerMemberId == null ||
                _includedMembers.isEmpty ||
                (_sumIncluded() - _splitTotal).abs() > _splitEpsilon,
            onTap: () => _confirm(context),
          ),
        ],
      ],
    );
  }
}

Future<SplitExpenseDraft?> openSplitExpenseSheet(
  BuildContext context, {
  required double totalAmountAbs,
  required String walletPk,
  SplitExpenseDraft? initialDraft,
  List<TransactionItem>? transactionLineItems,
  ValueChanged<List<TransactionItem>>? onTransactionLineItemsChanged,
}) async {
  final result = await openBottomSheet(
    context,
    PopupFramework(
      title: "split-expense-title".tr(),
      child: SplitExpenseSheet(
        totalAmountAbs: totalAmountAbs,
        walletPk: walletPk,
        initialDraft: initialDraft,
        transactionLineItems: transactionLineItems,
        onTransactionLineItemsChanged: onTransactionLineItemsChanged,
      ),
    ),
  );
  if (result is SplitExpenseDraft) return result;
  return null;
}

/// One-line summary for list rows (e.g. largest non-payer share).
Future<String> describeSharedExpenseSummary(
    BuildContext context, SharedExpense se) async {
  final group = await (database.select(database.groups)
        ..where((t) => t.id.equals(se.groupId)))
      .getSingleOrNull();
  if (group == null) return '';
  final members = await (database.select(database.groupMembers)
        ..where((t) => t.groupId.equals(se.groupId)))
      .get();
  final Map<String, String> nameById = {
    for (final m in members) m.id: m.name,
  };
  try {
    final raw = json.decode(se.splitsJson) as List<dynamic>;
    String? topName;
    double topAmt = 0;
    for (final e in raw) {
      if (e is! Map) continue;
      final id = e['memberId']?.toString();
      if (id == null || id == se.payerId) continue;
      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
      if (amt > 0.009 && amt >= topAmt) {
        topAmt = amt;
        topName = nameById[id] ?? id;
      }
    }
    final wallets = Provider.of<AllWallets>(context, listen: false);
    final walletPk = appStateSettings["selectedWalletPk"] as String? ?? '';
    final currency = wallets.indexedByPk[walletPk]?.currency;
    final decimals = wallets.indexedByPk[walletPk]?.decimals;
    if (topName != null && topAmt > 0.009) {
      final amtStr = convertToMoney(
        wallets,
        topAmt,
        currencyKey: currency,
        decimals: decimals,
      );
      return 'split-expense-line'.tr(namedArgs: {
        'group': group.name,
        'name': topName,
        'amount': amtStr,
      });
    }
  } catch (_) {}
  return 'split-expense-line-group-only'
      .tr(namedArgs: {'group': group.name});
}
