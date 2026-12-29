/// Indian rupee formatting helpers operating strictly on integer paise.
abstract final class CurrencyUtils {
  /// Formats [paise] using Indian grouping, e.g. `₹1,23,456.78`.
  static String formatInr(int paise, {bool showDecimals = false}) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remainder = absPaise % 100;
    final grouped = _formatIndianGrouping(rupees.toString());
    final decimals =
        showDecimals || remainder != 0 ? '.${remainder.toString().padLeft(2, '0')}' : '';
    final sign = isNegative ? '-' : '';
    return '$sign₹$grouped$decimals';
  }

  /// Parses a rupee string into integer paise using half-up rounding.
  static int? parseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll('₹', '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || !value.isFinite) return null;
    return (value * 100).round();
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
