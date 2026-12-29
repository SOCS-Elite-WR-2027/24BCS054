/// Local-calendar date helpers designed to avoid midnight rollover drift.
abstract final class BudgetDateUtils {
  /// Returns [date] normalized to local midnight.
  static DateTime startOfLocalDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Returns a stable `YYYY-MM-DD` key for local calendar grouping.
  static String dayKey(DateTime date) {
    final d = startOfLocalDay(date);
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// Returns inclusive remaining calendar days from [from] to [end], min 1.
  static int remainingDaysInclusive(DateTime from, DateTime end) {
    final start = startOfLocalDay(from);
    final finish = startOfLocalDay(end);
    final diff = finish.difference(start).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  /// Returns a readable label for day headers (Today, Yesterday, or DD/MM/YYYY).
  static String friendlyDayLabel(DateTime date, {DateTime? reference}) {
    final today = startOfLocalDay(reference ?? DateTime.now());
    final target = startOfLocalDay(date);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    final d = target.day.toString().padLeft(2, '0');
    final m = target.month.toString().padLeft(2, '0');
    return '$d/$m/${target.year}';
  }
}
