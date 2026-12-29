import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/currency_utils.dart';

void main() {
  group('CurrencyUtils.formatINR', () {
    test('formats zero, whole rupees, and paise using Indian grouping', () {
      expect(CurrencyUtils.formatINR(0), '₹0');
      expect(CurrencyUtils.formatINR(50000), '₹500');
      expect(CurrencyUtils.formatINR(50000, showDecimals: true), '₹500.00');
      expect(CurrencyUtils.formatINR(12345678), '₹1,23,456.78');
      expect(CurrencyUtils.formatINR(1000000000), '₹1,00,00,000');
    });

    test('handles negative amounts and optional plus sign', () {
      expect(CurrencyUtils.formatINR(-25050), '-₹250.50');
      expect(CurrencyUtils.formatINR(25000, showPlusSign: true), '+₹250');
      expect(CurrencyUtils.formatINR(0, showPlusSign: true), '₹0');
      expect(formatINR(19999), '₹199.99');
    });
  });

  group('CurrencyUtils rounding and parsing', () {
    test('roundToPaise uses safe half-up rounding and guards non-finite input', () {
      expect(CurrencyUtils.roundToPaise(10.005), 1001);
      expect(CurrencyUtils.roundToPaise(10.004), 1000);
      expect(CurrencyUtils.roundToPaise(-10.005), -1001);
      expect(CurrencyUtils.roundToPaise(double.nan), 0);
      expect(CurrencyUtils.roundToPaise(double.infinity), 0);
      expect(CurrencyUtils.formatINRFromRupees(double.nan), '₹0');
    });

    test('roundPaiseToNearestRupee rounds to nearest 100 paise', () {
      expect(CurrencyUtils.roundPaiseToNearestRupee(149), 100);
      expect(CurrencyUtils.roundPaiseToNearestRupee(150), 200);
      expect(CurrencyUtils.roundPaiseToNearestRupee(-150), -200);
    });

    test('parseRupeesToPaise accepts INR symbols, commas, and rejects junk', () {
      expect(CurrencyUtils.parseRupeesToPaise('₹1,250.50'), 125050);
      expect(CurrencyUtils.parseRupeesToPaise('  750 '), 75000);
      expect(CurrencyUtils.parseRupeesToPaise(''), isNull);
      expect(CurrencyUtils.parseRupeesToPaise('abc'), isNull);
      expect(CurrencyUtils.parseRupeesToPaise('NaN'), isNull);
    });
  });
}
