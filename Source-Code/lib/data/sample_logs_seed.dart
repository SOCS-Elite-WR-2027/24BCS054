import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';

/// Deterministic 10-day sample history for previewing charts and alerts offline.
List<CareLogEntry> buildSampleLogs({DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = AppDateUtils.startOfDay(reference);
  final entries = <CareLogEntry>[];

  // Days 9..3 ago: healthy steady baseline.
  for (var daysAgo = 9; daysAgo >= 3; daysAgo--) {
    final day = today.subtract(Duration(days: daysAgo));
    entries.add(
      CareLogEntry(
        id: 'sample_play_${daysAgo}_1',
        type: CareLogType.play,
        timestamp: DateTime(day.year, day.month, day.day, 18, 15),
        durationMinutes: 25 + (daysAgo % 2) * 5,
        note: 'Wand toy chase before dinner',
      ),
    );
    for (final hour in const <int>[8, 13, 19]) {
      entries.add(
        CareLogEntry(
          id: 'sample_feed_${daysAgo}_$hour',
          type: CareLogType.feeding,
          timestamp: DateTime(day.year, day.month, day.day, hour, 0),
          amountLabel: 'Normal',
          appetiteLevel: AppetiteLevel.normal,
        ),
      );
    }
    for (final hour in const <int>[9, 15, 21]) {
      entries.add(
        CareLogEntry(
          id: 'sample_litter_${daysAgo}_$hour',
          type: CareLogType.litter,
          timestamp: DateTime(day.year, day.month, day.day, hour, 20),
          litterStatus: LitterStatus.normal,
        ),
      );
    }
  }

  // Last 3 days (daysAgo 2..0): noticeable play drop & 2 soft stools to demonstrate alerts.
  for (var daysAgo = 2; daysAgo >= 0; daysAgo--) {
    final day = today.subtract(Duration(days: daysAgo));
    entries.add(
      CareLogEntry(
        id: 'sample_recent_play_$daysAgo',
        type: CareLogType.play,
        timestamp: DateTime(day.year, day.month, day.day, 17, 45),
        durationMinutes: daysAgo == 0 ? 5 : 10,
        note: 'Short session — seemed a bit sleepy',
      ),
    );
    entries.add(
      CareLogEntry(
        id: 'sample_recent_feed_${daysAgo}_8',
        type: CareLogType.feeding,
        timestamp: DateTime(day.year, day.month, day.day, 8, 10),
        amountLabel: 'Normal',
        appetiteLevel: AppetiteLevel.normal,
      ),
    );
    entries.add(
      CareLogEntry(
        id: 'sample_recent_feed_${daysAgo}_19',
        type: CareLogType.feeding,
        timestamp: DateTime(day.year, day.month, day.day, 19, 0),
        amountLabel: 'Small',
        appetiteLevel: daysAgo == 0 ? AppetiteLevel.low : AppetiteLevel.normal,
        note: daysAgo == 0 ? 'Left a few bites in the bowl' : '',
      ),
    );
    entries.add(
      CareLogEntry(
        id: 'sample_recent_litter_${daysAgo}_10',
        type: CareLogType.litter,
        timestamp: DateTime(day.year, day.month, day.day, 10, 15),
        litterStatus: daysAgo < 2 ? LitterStatus.soft : LitterStatus.normal,
        note: daysAgo < 2 ? 'Slightly softer clump than usual' : '',
      ),
    );
    entries.add(
      CareLogEntry(
        id: 'sample_recent_litter_${daysAgo}_20',
        type: CareLogType.litter,
        timestamp: DateTime(day.year, day.month, day.day, 20, 5),
        litterStatus: LitterStatus.normal,
      ),
    );
  }

  entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return entries;
}
