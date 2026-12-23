class AppDateUtils {
  const AppDateUtils._();

  static const List<String> _shortWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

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

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String shortWeekday(DateTime date) =>
      _shortWeekdays[date.weekday - 1];

  static String formatShortDate(DateTime date) =>
      '${shortWeekday(date)}, ${_shortMonths[date.month - 1]} ${date.day}';

  static String relativeDayLabel(DateTime date, {DateTime? now}) {
    final today = startOfDay(now ?? DateTime.now());
    final target = startOfDay(date);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == -1) return 'Yesterday';
    if (diff == 1) return 'Tomorrow';
    return formatShortDate(date);
  }

  static String formatTime(DateTime date) {
    final hour24 = date.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  static List<DateTime> lastNDays(int count, {DateTime? endDate}) {
    final end = startOfDay(endDate ?? DateTime.now());
    return List<DateTime>.generate(
      count,
      (index) => end.subtract(Duration(days: count - 1 - index)),
    );
  }
}
