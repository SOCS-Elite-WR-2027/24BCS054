/// Pure local-calendar date helpers designed to avoid midnight rollover drift.
abstract final class BudgetDateUtils {
  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Returns [date] normalized to local midnight (`00:00:00.000`).
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Alias retained for callers explicitly emphasizing local midnight.
  static DateTime startOfLocalDay(DateTime date) => startOfDay(date);

  /// Returns the last calendar day of [date]'s month at local midnight.
  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  /// Returns the number of calendar days remaining in [date]'s month,
  /// including today (always at least `1`).
  ///
  /// Example: on 29 Dec (31-day month), returns `3` (29, 30, 31).
  static int daysLeftInMonth([DateTime? date]) {
    final current = startOfDay(date ?? DateTime.now());
    final lastDay = endOfMonth(current);
    final diff = lastDay.difference(current).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  /// Returns `true` when [date] falls on the same local calendar day as
  /// [reference] (defaults to `DateTime.now()`).
  static bool isToday(DateTime date, {DateTime? reference}) {
    final today = startOfDay(reference ?? DateTime.now());
    final target = startOfDay(date);
    return target.year == today.year &&
        target.month == today.month &&
        target.day == today.day;
  }

  /// Formats [date] as a concise human-readable label such as `'29 Dec'` or
  /// `'29 Dec 2026'` when [includeYear] is `true`.
  static String formatShortDate(DateTime date, {bool includeYear = false}) {
    final local = startOfDay(date);
    final month = _shortMonths[local.month - 1];
    return includeYear
        ? '${local.day} $month ${local.year}'
        : '${local.day} $month';
  }

  /// Returns a stable `YYYY-MM-DD` key for local calendar grouping.
  static String dayKey(DateTime date) {
    final d = startOfDay(date);
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// Returns inclusive remaining calendar days from [from] to [end], minimum `1`.
  static int remainingDaysInclusive(DateTime from, DateTime end) {
    final start = startOfDay(from);
    final finish = startOfDay(end);
    final diff = finish.difference(start).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  /// Returns a friendly day header (`'Today'`, `'Yesterday'`, or short date).
  static String friendlyDayLabel(DateTime date, {DateTime? reference}) {
    final today = startOfDay(reference ?? DateTime.now());
    final target = startOfDay(date);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return formatShortDate(target, includeYear: target.year != today.year);
  }
}

/// Top-level pure convenience wrapper for [BudgetDateUtils.startOfDay].
DateTime startOfDay(DateTime date) => BudgetDateUtils.startOfDay(date);

/// Top-level pure convenience wrapper for [BudgetDateUtils.daysLeftInMonth].
int daysLeftInMonth([DateTime? date]) => BudgetDateUtils.daysLeftInMonth(date);

/// Top-level pure convenience wrapper for [BudgetDateUtils.formatShortDate].
String formatShortDate(DateTime date, {bool includeYear = false}) =>
    BudgetDateUtils.formatShortDate(date, includeYear: includeYear);

/// Top-level pure convenience wrapper for [BudgetDateUtils.isToday].
bool isToday(DateTime date, {DateTime? reference}) =>
    BudgetDateUtils.isToday(date, reference: reference);
