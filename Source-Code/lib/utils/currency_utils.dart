/// Pure Indian rupee (INR) formatting and safe rounding helpers.
///
/// Money inside BudgetFlow is stored as integer paise (`₹1 = 100 paise`) to
/// prevent binary floating-point drift across repeated additions and splits.
abstract final class CurrencyUtils {
  /// Formats integer [paise] using Indian numbering with the `₹` symbol.
  ///
  /// Examples:
  /// - `formatINR(12345678)` -> `'₹1,23,456.78'`
  /// - `formatINR(50000)` -> `'₹500'`
  /// - `formatINR(-25050)` -> `'-₹250.50'`
  /// - `formatINR(50000, showDecimals: true)` -> `'₹500.00'`
  static String formatINR(
    int paise, {
    bool showDecimals = false,
    bool showPlusSign = false,
  }) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remainder = absPaise % 100;
    final grouped = _formatIndianGrouping(rupees.toString());
    final decimals = showDecimals || remainder != 0
        ? '.${remainder.toString().padLeft(2, '0')}'
        : '';
    final sign = isNegative
        ? '-'
        : (showPlusSign && paise > 0 ? '+' : '');
    return '$sign₹$grouped$decimals';
  }

  /// Alias retained for callers using camelCase naming.
  static String formatInr(
    int paise, {
    bool showDecimals = false,
    bool showPlusSign = false,
  }) =>
      formatINR(paise, showDecimals: showDecimals, showPlusSign: showPlusSign);

  /// Formats a rupee [amount] safely by rounding half-up to the nearest paisa.
  ///
  /// Non-finite values (`NaN`, `Infinity`) safely fall back to `'₹0'`.
  static String formatINRFromRupees(
    num amount, {
    bool showDecimals = false,
    bool showPlusSign = false,
  }) =>
      formatINR(
        roundToPaise(amount),
        showDecimals: showDecimals,
        showPlusSign: showPlusSign,
      );

  /// Converts a rupee [amount] into integer paise using safe half-up rounding.
  ///
  /// Returns `0` for non-finite values (`NaN` or `Infinity`).
  static int roundToPaise(num amount) {
    final value = amount.toDouble();
    if (!value.isFinite) return 0;
    final scaled = value * 100;
    if (scaled >= 0) {
      return (scaled + 0.5 + 1e-9).floor();
    }
    return (scaled - 0.5 - 1e-9).ceil();
  }

  /// Safely rounds [paise] to the nearest whole rupee (returned in paise).
  static int roundPaiseToNearestRupee(int paise) {
    final sign = paise < 0 ? -1 : 1;
    final absPaise = paise.abs();
    return sign * (((absPaise + 50) ~/ 100) * 100);
  }

  /// Parses a user-entered rupee string into integer paise, or `null` if invalid.
  ///
  /// Accepts optional `₹` symbol, commas, whitespace, and leading sign.
  static int? parseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll('₹', '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || !value.isFinite) return null;
    return roundToPaise(value);
  }

  static String _formatIndianGrouping(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final chunks = <String>[];
    var i = rest.length;
    while (i > 2) {
      chunks.insert(0, rest.substring(i - 2, i));
      i -= 2;
    }
    if (i > 0) {
      chunks.insert(0, rest.substring(0, i));
    }
    return '${chunks.join(',')},$lastThree';
  }
}

/// Top-level pure convenience wrapper matching `formatINR` naming.
String formatINR(
  int paise, {
  bool showDecimals = false,
  bool showPlusSign = false,
}) =>
    CurrencyUtils.formatINR(
      paise,
      showDecimals: showDecimals,
      showPlusSign: showPlusSign,
    );
