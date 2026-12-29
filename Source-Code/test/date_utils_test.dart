import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/date_utils.dart';

void main() {
  group('BudgetDateUtils', () {
    test('startOfDay strips hours, minutes, seconds, and milliseconds', () {
      final raw = DateTime(2026, 12, 29, 23, 59, 58, 999);
      expect(BudgetDateUtils.startOfDay(raw), DateTime(2026, 12, 29));
      expect(startOfDay(raw), DateTime(2026, 12, 29));
    });

    test('endOfMonth handles leap years and 30/31-day months', () {
      expect(BudgetDateUtils.endOfMonth(DateTime(2024, 2, 10)), DateTime(2024, 2, 29));
      expect(BudgetDateUtils.endOfMonth(DateTime(2026, 2, 10)), DateTime(2026, 2, 28));
      expect(BudgetDateUtils.endOfMonth(DateTime(2026, 4, 1)), DateTime(2026, 4, 30));
      expect(BudgetDateUtils.endOfMonth(DateTime(2026, 12, 29)), DateTime(2026, 12, 31));
    });

    test('daysLeftInMonth is inclusive and always at least 1', () {
      expect(daysLeftInMonth(DateTime(2026, 12, 29)), 3); // 29, 30, 31
      expect(daysLeftInMonth(DateTime(2026, 12, 31, 23, 55)), 1);
      expect(daysLeftInMonth(DateTime(2024, 2, 28)), 2); // 28, 29
    });

    test('remainingDaysInclusive clamps past end dates to 1', () {
      expect(
        BudgetDateUtils.remainingDaysInclusive(
          DateTime(2026, 12, 29),
          DateTime(2026, 12, 31),
        ),
        3,
      );
      expect(
        BudgetDateUtils.remainingDaysInclusive(
          DateTime(2026, 12, 29),
          DateTime(2026, 12, 20),
        ),
        1,
      );
    });

    test('isToday, dayKey, formatShortDate, and friendlyDayLabel use local day', () {
      final ref = DateTime(2026, 12, 29, 10, 0);
      expect(isToday(DateTime(2026, 12, 29, 23, 59), reference: ref), isTrue);
      expect(isToday(DateTime(2026, 12, 30, 0, 1), reference: ref), isFalse);
      expect(BudgetDateUtils.dayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(formatShortDate(DateTime(2026, 12, 29)), '29 Dec');
      expect(formatShortDate(DateTime(2026, 12, 29), includeYear: true), '29 Dec 2026');
      expect(BudgetDateUtils.friendlyDayLabel(DateTime(2026, 12, 29), reference: ref), 'Today');
      expect(BudgetDateUtils.friendlyDayLabel(DateTime(2026, 12, 28), reference: ref), 'Yesterday');
      expect(BudgetDateUtils.friendlyDayLabel(DateTime(2026, 12, 20), reference: ref), '20 Dec');
      expect(BudgetDateUtils.friendlyDayLabel(DateTime(2025, 12, 20), reference: ref), '20 Dec 2025');
    });
  });
}
