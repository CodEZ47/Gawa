import 'package:budget/colors.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/models/transaction_item.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/widgets/animatedExpanded.dart';
import 'package:budget/widgets/textWidgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Compact hint + expandable list of transaction line items.
class TransactionEntryLineItems extends StatefulWidget {
  const TransactionEntryLineItems({
    super.key,
    required this.transaction,
    required this.fontSize,
  });

  final Transaction transaction;
  final double fontSize;

  @override
  State<TransactionEntryLineItems> createState() =>
      _TransactionEntryLineItemsState();
}

class _TransactionEntryLineItemsState extends State<TransactionEntryLineItems> {
  bool _open = false;

  String _money(BuildContext context, double v) {
    final wallets = Provider.of<AllWallets>(context, listen: false);
    final pk = appStateSettings["selectedWalletPk"] as String? ?? '';
    return convertToMoney(
      wallets,
      v,
      currencyKey: wallets.indexedByPk[pk]?.currency,
      decimals: wallets.indexedByPk[pk]?.decimals,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = parseTransactionItemsJson(widget.transaction.itemsJson);
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Row(
              children: [
                Icon(
                  appStateSettings["outlinedIcons"]
                      ? Icons.list_alt_outlined
                      : Icons.list_alt_rounded,
                  size: widget.fontSize - 2,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextFont(
                    text: "transaction-items-count-hint".tr(
                      namedArgs: {'count': '${items.length}'},
                    ),
                    fontSize: widget.fontSize - 4,
                    textColor: getColor(context, "textLight").withOpacity(0.9),
                  ),
                ),
                Icon(
                  _open
                      ? (appStateSettings["outlinedIcons"]
                          ? Icons.expand_less_outlined
                          : Icons.expand_less_rounded)
                      : (appStateSettings["outlinedIcons"]
                          ? Icons.expand_more_outlined
                          : Icons.expand_more_rounded),
                  size: widget.fontSize - 2,
                  color: getColor(context, "textLight"),
                ),
              ],
            ),
          ),
          AnimatedExpanded(
            axis: Axis.vertical,
            expand: _open,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 22, top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final it in items)
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.only(bottom: 4),
                      child: TextFont(
                        text:
                            "• ${it.name} — ${_money(context, it.amount)}${it.isGroupItem ? " (${"transaction-items-flag-group".tr()})" : ""}",
                        fontSize: widget.fontSize - 5,
                        maxLines: 3,
                        textColor:
                            getColor(context, "textLight").withOpacity(0.85),
                      ),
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
