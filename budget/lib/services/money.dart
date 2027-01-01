// Money in shared groups (docs/supabase-design.md §4.1): integer minor units of
// the group's currency, never floating point.

import 'package:intl/intl.dart';

/// Minor units per currency, as in the server's `currencies` table.
const Map<String, int> kMinorUnits = {
  'RWF': 0,
  'UGX': 0,
  'BIF': 0,
  'KES': 2,
  'TZS': 2,
  'USD': 2,
  'EUR': 2,
  'GBP': 2,
};

/// The currencies a group can use (the server accepts exactly these).
List<String> get groupCurrencies => kMinorUnits.keys.toList();

int minorUnitOf(String currency) => kMinorUnits[currency.toUpperCase()] ?? 2;

/// `round_half_away_from_zero(amount × 10^minor_unit)` (§4.1): a 2-decimal RWF
/// wallet value like 1500.40 becomes 1500.
int toMinor(double amount, String currency) {
  final int unit = minorUnitOf(currency);
  final double scaled = amount * _pow10(unit);
  // Nudge by a tiny epsilon so 2.675 * 100 = 267.49999 still rounds to 268.
  final double magnitude = scaled.abs() + 1e-7;
  final int rounded = magnitude.floor() + ((magnitude % 1) >= 0.5 ? 1 : 0);
  return scaled < 0 ? -rounded : rounded;
}

/// The amount as a double in major units (for Cashew's personal transactions).
double fromMinor(int minor, String currency) =>
    minor / _pow10(minorUnitOf(currency));

/// "30,000 RWF", "15.50 USD".
String formatMinor(int minor, String currency, {bool withCode = true}) {
  final int unit = minorUnitOf(currency);
  final NumberFormat format = NumberFormat.decimalPatternDigits(
    locale: 'en_US',
    decimalDigits: unit,
  );
  final String number = format.format(fromMinor(minor, currency));
  return withCode ? '$number ${currency.toUpperCase()}' : number;
}

double _pow10(int n) {
  double result = 1;
  for (int i = 0; i < n; i++) {
    result *= 10;
  }
  return result;
}
