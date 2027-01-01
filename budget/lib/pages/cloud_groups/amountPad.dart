// The app's number pad (SelectAmount) for amounts in a group's currency, in
// minor units.

import 'package:budget/functions.dart';
import 'package:budget/services/money.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:budget/widgets/openBottomSheet.dart';
import 'package:budget/widgets/selectAmount.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Null when dismissed without a value.
Future<int?> pickAmount(BuildContext context,
    {required String currency,
    int initialMinor = 0,
    String? title,
    bool allowZero = false}) async {
  int? value;
  await openBottomSheet(
    context,
    fullSnap: true,
    PopupFramework(
      title: title ?? "enter-amount".tr(),
      hasPadding: false,
      underTitleSpace: false,
      child: SelectAmount(
        amountPassed: initialMinor == 0
            ? ""
            : fromMinor(initialMinor, currency)
                .toStringAsFixed(minorUnitOf(currency)),
        currencyKey: currency.toLowerCase(),
        decimals: minorUnitOf(currency),
        onlyShowCurrencyIcon: true,
        allowZero: allowZero,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
        setSelectedAmount: (amount, _) =>
            value = toMinor(amount.abs(), currency),
        next: () => popRoute(context),
        nextLabel: "set-amount".tr(),
      ),
    ),
  );
  return value;
}

/// The big tappable amount at the top of a screen or sheet.
class BigAmount extends StatelessWidget {
  const BigAmount(
      {super.key,
      required this.text,
      required this.onTap,
      this.semanticsLabel});
  final String text;
  final VoidCallback onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
