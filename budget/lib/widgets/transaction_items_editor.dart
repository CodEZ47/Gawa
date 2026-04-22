import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/models/transaction_item.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/button.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/openSnackbar.dart';
import 'package:budget/widgets/textInput.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:budget/widgets/tappable.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Expandable line-item editor for [AddTransactionPage].
class TransactionItemsEditor extends StatefulWidget {
  const TransactionItemsEditor({
    super.key,
    required this.items,
    required this.onItemsChanged,
    required this.transactionTotalAbs,
    required this.walletPk,
  });

  final List<TransactionItem> items;
  final ValueChanged<List<TransactionItem>> onItemsChanged;
  final double transactionTotalAbs;
  final String walletPk;

  @override
  State<TransactionItemsEditor> createState() =>
      _TransactionItemsEditorState();
}

class _TransactionItemsEditorState extends State<TransactionItemsEditor> {
  bool _expanded = false;

  static const double _totalEpsilon = 0.009;

  String _money(double v) {
    final wallets = Provider.of<AllWallets>(context, listen: false);
    return convertToMoney(
      wallets,
      v,
      currencyKey: wallets.indexedByPk[widget.walletPk]?.currency,
      decimals: wallets.indexedByPk[widget.walletPk]?.decimals,
    );
  }

  Future<void> _openAddItemSheet() async {
    final dynamic raw = await openBottomSheet(
      context,
      PopupFramework(
        title: "transaction-items-add-title".tr(),
        child: const _AddTransactionItemSheet(),
      ),
      popupWithKeyboard: true,
    );
    final TransactionItem? item = raw is TransactionItem ? raw : null;
    if (item == null || !mounted) return;
    if (item.name.trim().isEmpty || item.amount <= 0) {
      openSnackbar(SnackbarMessage(
        title: "transaction-items-add-invalid".tr(),
        icon: appStateSettings["outlinedIcons"]
            ? Icons.warning_amber_outlined
            : Icons.warning_amber_rounded,
      ));
      return;
    }
    widget.onItemsChanged([...widget.items, item]);
  }

  void _removeAt(int i) {
    widget.onItemsChanged(List<TransactionItem>.from(widget.items)..removeAt(i));
  }

  @override
  Widget build(BuildContext context) {
    final itemized = sumTransactionItemAmounts(widget.items);
    final unalloc = (widget.transactionTotalAbs - itemized)
        .clamp(0.0, double.infinity);
    final itemsOverCap =
        itemized > widget.transactionTotalAbs + _totalEpsilon;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tappable(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: 12,
            color: getColor(context, "standardContainerColor"),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    appStateSettings["outlinedIcons"]
                        ? Icons.receipt_long_outlined
                        : Icons.receipt_long_rounded,
                    size: 22,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFont(
                          text: "transaction-items-section-title".tr(),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 2),
                        TextFont(
                          text: widget.items.isEmpty
                              ? "transaction-items-section-hint".tr()
                              : "transaction-items-summary".tr(namedArgs: {
                                  'count': '${widget.items.length}',
                                  'itemized': _money(itemized),
                                  'unalloc': _money(unalloc),
                                }),
                          fontSize: 12,
                          textColor: getColor(context, "textLight"),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? (appStateSettings["outlinedIcons"]
                            ? Icons.expand_less_outlined
                            : Icons.expand_less_rounded)
                        : (appStateSettings["outlinedIcons"]
                            ? Icons.expand_more_outlined
                            : Icons.expand_more_rounded),
                    color: getColor(context, "textLight"),
                  ),
                ],
              ),
            ),
          ),
          AnimatedExpanded(
            axis: Axis.vertical,
            expand: _expanded,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.items.isEmpty)
                    TextFont(
                      text: "transaction-items-empty".tr(),
                      fontSize: 13,
                      textColor: getColor(context, "textLight"),
                    )
                  else
                    ...List.generate(widget.items.length, (i) {
                      final it = widget.items[i];
                      return Padding(
                        padding:
                            const EdgeInsetsDirectional.only(bottom: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: getColor(
                                context, "standardContainerColor"),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextFont(
                                        text: it.name,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      TextFont(
                                        text:
                                            "${_money(it.amount)} · ${it.isGroupItem ? "transaction-items-flag-group".tr() : "transaction-items-flag-personal".tr()}",
                                        fontSize: 12,
                                        textColor:
                                            getColor(context, "textLight"),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: "delete".tr(),
                                  icon: Icon(
                                    appStateSettings["outlinedIcons"]
                                        ? Icons.delete_outline
                                        : Icons.delete_rounded,
                                    size: 22,
                                  ),
                                  onPressed: () => _removeAt(i),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  if (itemsOverCap)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 10),
                      child: TextFont(
                        text: "transaction-items-exceed-total".tr(namedArgs: {
                          'itemsTotal': _money(itemized),
                          'txTotal': _money(widget.transactionTotalAbs),
                        }),
                        fontSize: 13,
                        textColor: Theme.of(context).colorScheme.error,
                        maxLines: 5,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Button(
                    label: "transaction-items-add".tr(),
                    disabled: itemsOverCap,
                    onTap: _openAddItemSheet,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTransactionItemSheet extends StatefulWidget {
  const _AddTransactionItemSheet();

  @override
  State<_AddTransactionItemSheet> createState() =>
      _AddTransactionItemSheetState();
}

class _AddTransactionItemSheetState extends State<_AddTransactionItemSheet> {
  late final TextEditingController _name;
  late final TextEditingController _amt;
  String? _categoryId;
  bool _group = false;
  List<TransactionCategory> _categories = [];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _amt = TextEditingController();
    _loadCats();
  }

  @override
  void dispose() {
    _name.dispose();
    _amt.dispose();
    super.dispose();
  }

  Future<void> _loadCats() async {
    final cats = await database.getAllCategories();
    if (!mounted) return;
    setState(() => _categories = cats);
  }

  void _save() {
    final name = _name.text.trim();
    final amt = double.tryParse(
          _amt.text.trim().replaceAll(',', '.'),
        ) ??
        0;
    if (name.isEmpty || amt <= 0) {
      openSnackbar(SnackbarMessage(
        title: "transaction-items-add-invalid".tr(),
        icon: appStateSettings["outlinedIcons"]
            ? Icons.warning_amber_outlined
            : Icons.warning_amber_rounded,
      ));
      return;
    }
    popRoute(
      context,
      TransactionItem(
        name: name,
        amount: amt,
        categoryId: _categoryId,
        isGroupItem: _group,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextInput(
          labelText: "transaction-items-field-name".tr(),
          controller: _name,
        ),
        const SizedBox(height: 10),
        TextInput(
          labelText: "transaction-items-field-amount".tr(),
          controller: _amt,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 8),
        TextFont(
          text: "transaction-items-field-category".tr(),
          fontSize: 13,
          textColor: getColor(context, "textLight"),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String?>(
          value: _categoryId,
          decoration: InputDecoration(
            filled: true,
            fillColor: getColor(context, "standardContainerColor"),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12, vertical: 8),
          ),
          hint: Text("transaction-items-category-none".tr()),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text("transaction-items-category-none".tr()),
            ),
            ..._categories.map(
              (c) => DropdownMenuItem<String?>(
                value: c.categoryPk,
                child: Text(
                  c.name,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          ],
          onChanged: (v) => setState(() => _categoryId = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: TextFont(
            text: "transaction-items-field-group".tr(),
            fontSize: 14,
          ),
          value: _group,
          onChanged: (bool? v) => setState(() => _group = v ?? false),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Button(
                label: "cancel".tr(),
                color: Theme.of(context).colorScheme.secondaryContainer,
                textColor:
                    Theme.of(context).colorScheme.onSecondaryContainer,
                onTap: () => popRoute(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Button(
                label: "add".tr(),
                onTap: _save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
