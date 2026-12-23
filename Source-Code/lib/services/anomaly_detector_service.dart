import '../core/utils/date_utils.dart';
import '../models/care_log_entry.dart';
import '../models/cat_profile.dart';
import '../models/wellness_alert.dart';

/// Deterministic, non-diagnostic wellness pattern analyzer.
class AnomalyDetectorService {
  const AnomalyDetectorService._();

  static List<WellnessAlert> analyze({
    required List<CareLogEntry> logs,
    required CatProfile profile,
    required Set<String> acknowledgedIds,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final today = AppDateUtils.startOfDay(referenceNow);
    final alerts = <WellnessAlert>[];

    final sortedLogs = <CareLogEntry>[...logs]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final distinctDays = sortedLogs
        .map((entry) => AppDateUtils.startOfDay(entry.timestamp))
        .toSet();

    final hasEstablishedHistory = sortedLogs.any(
      (entry) => referenceNow.difference(entry.timestamp).inHours >= 48,
    );

    // --- 1. Urgent symptom flags (last 48 hours) ---
    final recent48h = sortedLogs.where(
      (entry) => referenceNow.difference(entry.timestamp).inHours <= 48,
    );
    for (final entry in recent48h) {
      if (entry.type == CareLogType.litter &&
          (entry.litterStatus?.isUrgent ?? false)) {
        final isStraining = entry.litterStatus == LitterStatus.straining;
        final id =
            'urgent_litter_${entry.litterStatus!.name}_${entry.timestamp.year}_${entry.timestamp.month}_${entry.timestamp.day}';
        if (!alerts.any((a) => a.id == id)) {
          alerts.add(
            WellnessAlert(
              id: id,
              metricType: AlertMetricType.symptom,
              severity: AlertSeverity.urgent,
              title: isStraining
                  ? 'Litter-box straining logged'
                  : 'Blood or unusual litter sign logged',
              explanation: isStraining
                  ? 'You recorded straining in the litter box within the past 48 hours. Repeated straining with little urine can signal a painful blockage.'
                  : 'You noted blood or an unusual change in the litter box within the past 48 hours. This can reflect bladder irritation, infection, or crystals.',
              baselineLabel: 'Normal visits',
              recentLabel: entry.litterStatus!.label,
              recommendedStep: isStraining
                  ? 'Check right away whether urine clumps are appearing. If little or no urine is passing, contact a veterinarian immediately.'
                  : 'Keep note of when this occurred and call your veterinarian promptly for guidance — same day if paired with straining or low energy.',
              detectedAt: entry.timestamp,
            ),
          );
        }
      }
    }

    // --- 2. Urgent missed feeding (24h) or litter (36h) once history exists ---
    if (hasEstablishedHistory) {
      final hasFeeding24h = sortedLogs.any(
        (entry) =>
            entry.type == CareLogType.feeding &&
            referenceNow.difference(entry.timestamp).inHours <= 24,
      );
      if (!hasFeeding24h) {
        alerts.add(
          WellnessAlert(
            id: 'urgent_no_feeding_24h_${today.year}_${today.month}_${today.day}',
            metricType: AlertMetricType.feeding,
            severity: AlertSeverity.urgent,
            title: 'No meals logged in the last 24 hours',
            explanation:
                'If your cat has truly skipped eating for a full day, a sudden loss of appetite is an important wellness signal to check early.',
            baselineLabel: '${profile.targetMealsPerDay} meals/day',
            recentLabel: '0 in 24h',
            recommendedStep:
                'Offer a favorite wet food quietly and verify bowls are fresh. If your cat has not eaten (not just missed logging), contact your vet.',
            detectedAt: referenceNow,
          ),
        );
      }

      final hasLitter36h = sortedLogs.any(
        (entry) =>
            entry.type == CareLogType.litter &&
            referenceNow.difference(entry.timestamp).inHours <= 36,
      );
      if (!hasLitter36h) {
        alerts.add(
          WellnessAlert(
            id: 'urgent_no_litter_36h_${today.year}_${today.month}_${today.day}',
            metricType: AlertMetricType.litter,
            severity: AlertSeverity.urgent,
            title: 'No litter visits logged in 36 hours',
            explanation:
                'Going 36 hours without urinating can indicate dehydration or a urinary blockage — though it can also happen if visits simply went unlogged.',
            baselineLabel: '${profile.targetLitterVisitsPerDay} visits/day',
            recentLabel: '0 in 36h',
            recommendedStep:
                'Inspect the litter box for fresh clumps and watch for hiding or discomfort. If the box is dry and empty, seek veterinary advice promptly.',
            detectedAt: referenceNow,
          ),
        );
      }
    }

    // --- 3. Watch flags from 72-hour symptom clusters ---
    final recent72h = sortedLogs.where(
      (entry) => referenceNow.difference(entry.timestamp).inHours <= 72,
    );

    final lowAppetiteLogs = recent72h
        .where(
          (entry) =>
              entry.type == CareLogType.feeding &&
              (entry.appetiteLevel?.isWatch ?? false),
        )
        .toList();
    if (lowAppetiteLogs.length >= 2) {
      alerts.add(
        WellnessAlert(
          id: 'watch_low_appetite_${today.year}_${today.month}_${today.day}',
          metricType: AlertMetricType.feeding,
          severity: AlertSeverity.watch,
          title: 'Repeated low or refused appetite',
          explanation:
              '${lowAppetiteLogs.length} meals in the last 3 days were logged with low or refused appetite. Gentle monitoring helps catch dental, tummy, or stress issues early.',
          baselineLabel: 'Normal appetite',
          recentLabel: '${lowAppetiteLogs.length} low/refused',
          recommendedStep:
              'Note any food switches, hairballs, or hiding. If reduced eating continues past 24–48 hours, check in with your veterinarian.',
          detectedAt: lowAppetiteLogs.first.timestamp,
        ),
      );
    }

    final watchLitterLogs = recent72h
        .where(
          (entry) =>
              entry.type == CareLogType.litter &&
              (entry.litterStatus?.isWatch ?? false),
        )
        .toList();
    if (watchLitterLogs.length >= 2) {
      alerts.add(
        WellnessAlert(
          id: 'watch_litter_cluster_${today.year}_${today.month}_${today.day}',
          metricType: AlertMetricType.litter,
          severity: AlertSeverity.watch,
          title: 'Noticeable litter-box changes',
          explanation:
              'You logged ${watchLitterLogs.length} irregular litter observations (soft, hard, frequent, or infrequent) over the last 3 days.',
          baselineLabel: 'Normal pattern',
          recentLabel: '${watchLitterLogs.length} watch logs',
          recommendedStep:
              'Keep fresh water available and track whether symptoms settle over the next day. Contact a vet if irregular stools or frequent trips persist.',
          detectedAt: watchLitterLogs.first.timestamp,
        ),
      );
    }

    // --- 4. Recent 3-day vs baseline comparisons (when >= 3 days tracked) ---
    if (distinctDays.length >= 3) {
      final recentWindow = AppDateUtils.lastNDays(3, endDate: today);
      final baselineWindow = AppDateUtils.lastNDays(
        7,
        endDate: today.subtract(const Duration(days: 3)),
      );

      final baselineDaysWithData = baselineWindow
          .where((day) => sortedLogs.any((l) => AppDateUtils.isSameDay(l.timestamp, day)))
          .length;

      // Play drop >= 40%
      final recentPlayAvg = _averageForWindow(
        sortedLogs,
        recentWindow,
        CareLogType.play,
      );
      final double playBaseline = baselineDaysWithData >= 3
          ? _averageForWindow(sortedLogs, baselineWindow, CareLogType.play)
          : profile.targetPlayMinutesPerDay.toDouble();
      if (playBaseline >= 10 && recentPlayAvg <= playBaseline * 0.6) {
        alerts.add(
          WellnessAlert(
            id: 'watch_play_drop_${today.year}_${today.month}_${today.day}',
            metricType: AlertMetricType.play,
            severity: AlertSeverity.watch,
            title: 'Lower playtime than usual',
            explanation:
                'Average daily play dropped noticeably over the last 3 days. Busy schedules can cause this, or it may reflect fatigue or stiffness.',
            baselineLabel: '${playBaseline.round()} min/day',
            recentLabel: '${recentPlayAvg.round()} min/day',
            recommendedStep:
                'Try a short 5-minute interactive session or a new DIY puzzle from the Play tab. Monitor closely if energy stays unusually low.',
            detectedAt: referenceNow,
          ),
        );
      }

      // Feeding drop >= 33%
      final recentMealAvg = _averageForWindow(
        sortedLogs,
        recentWindow,
        CareLogType.feeding,
      );
      final double mealBaseline = baselineDaysWithData >= 3
          ? _averageForWindow(sortedLogs, baselineWindow, CareLogType.feeding)
          : profile.targetMealsPerDay.toDouble();
      if (mealBaseline >= 1 && recentMealAvg <= mealBaseline * 0.67) {
        alerts.add(
          WellnessAlert(
            id: 'watch_feeding_drop_${today.year}_${today.month}_${today.day}',
            metricType: AlertMetricType.feeding,
            severity: AlertSeverity.watch,
            title: 'Fewer meals logged than baseline',
            explanation:
                'Recent daily feeding logs are down compared with your usual routine. Double-check whether meals are smaller or simply unlogged.',
            baselineLabel: '${mealBaseline.toStringAsFixed(1)}/day',
            recentLabel: '${recentMealAvg.toStringAsFixed(1)}/day',
            recommendedStep:
                'Watch portion leftovers closely for the next 24–48 hours and note any change in thirst or energy.',
            detectedAt: referenceNow,
          ),
        );
      }

      // Litter visits shift >= 50% (only when we have real prior baseline days)
      if (baselineDaysWithData >= 3) {
        final litterBaseline = _averageForWindow(
          sortedLogs,
          baselineWindow,
          CareLogType.litter,
        );
        final recentLitterAvg = _averageForWindow(
          sortedLogs,
          recentWindow,
          CareLogType.litter,
        );
        if (litterBaseline >= 1 &&
            (recentLitterAvg >= litterBaseline * 1.5 ||
                recentLitterAvg <= litterBaseline * 0.5)) {
          final increased = recentLitterAvg > litterBaseline;
          alerts.add(
            WellnessAlert(
              id: 'watch_litter_shift_${today.year}_${today.month}_${today.day}',
              metricType: AlertMetricType.litter,
              severity: AlertSeverity.watch,
              title: increased
                  ? 'More frequent litter visits'
                  : 'Fewer litter visits than usual',
              explanation: increased
                  ? 'Average daily litter trips increased noticeably compared with your baseline. Extra trips can reflect increased thirst or bladder irritation.'
                  : 'Average daily litter trips dropped compared with your baseline. Lower output can signal mild dehydration or discomfort.',
              baselineLabel: '${litterBaseline.toStringAsFixed(1)}/day',
              recentLabel: '${recentLitterAvg.toStringAsFixed(1)}/day',
              recommendedStep:
                  'Check clump sizes and water intake over the next day, and reach out to your vet if the change continues.',
              detectedAt: referenceNow,
            ),
          );
        }
      }
    }

    // --- 5. Info cards (calibration or positive streak) ---
    if (distinctDays.length < 3) {
      alerts.add(
        WellnessAlert(
          id: 'info_calibration',
          metricType: AlertMetricType.play,
          severity: AlertSeverity.info,
          title: 'Building your cat’s personal baseline',
          explanation:
              'You have logged ${distinctDays.length} ${distinctDays.length == 1 ? 'day' : 'days'} so far. Logging 3+ days helps CatChat separate normal quirks from real pattern shifts.',
          baselineLabel: 'Goal: 3+ days',
          recentLabel: '${distinctDays.length} day${distinctDays.length == 1 ? '' : 's'}',
          recommendedStep:
              'Keep logging play, feeding, and litter visits as usual. Urgent signs like straining or blood are still flagged right away.',
          detectedAt: referenceNow,
        ),
      );
    } else {
      final streakDays = AppDateUtils.lastNDays(3, endDate: today);
      final hitPlayGoalStreak = streakDays.every((day) {
        final playMins = sortedLogs
            .where(
              (entry) =>
                  entry.type == CareLogType.play &&
                  AppDateUtils.isSameDay(entry.timestamp, day),
            )
            .fold<int>(0, (sum, entry) => sum + (entry.durationMinutes ?? 0));
        return playMins >= profile.targetPlayMinutesPerDay;
      });
      if (hitPlayGoalStreak) {
        alerts.add(
          WellnessAlert(
            id: 'info_play_streak_${today.year}_${today.month}_${today.day}',
            metricType: AlertMetricType.play,
            severity: AlertSeverity.info,
            title: '3-day play goal streak!',
            explanation:
                '${profile.name.trim().isEmpty ? 'Your cat' : profile.name.trim()} hit the daily play goal three days in a row — great for mood, weight, and indoor enrichment.',
            recommendedStep:
                'Keep rotating toys occasionally so play stays exciting.',
            detectedAt: referenceNow,
          ),
        );
      }
    }

    // Apply persisted acknowledgements and sort calmly by priority.
    final mapped = alerts
        .map(
          (alert) => alert.copyWith(
            acknowledged: acknowledgedIds.contains(alert.id),
          ),
        )
        .toList();

    mapped.sort((a, b) {
      if (a.acknowledged != b.acknowledged) {
        return a.acknowledged ? 1 : -1;
      }
      final severityRank = _severityRank(a.severity) - _severityRank(b.severity);
      if (severityRank != 0) return severityRank;
      return b.detectedAt.compareTo(a.detectedAt);
    });

    return mapped;
  }

  static double _averageForWindow(
    List<CareLogEntry> logs,
    List<DateTime> days,
    CareLogType type,
  ) {
    if (days.isEmpty) return 0;
    double total = 0;
    for (final day in days) {
      final matching = logs.where(
        (entry) =>
            entry.type == type && AppDateUtils.isSameDay(entry.timestamp, day),
      );
      if (type == CareLogType.play) {
        total += matching.fold<int>(
          0,
          (sum, entry) => sum + (entry.durationMinutes ?? 0),
        );
      } else {
        total += matching.length;
      }
    }
    return total / days.length;
  }

  static int _severityRank(AlertSeverity severity) {
    return switch (severity) {
      AlertSeverity.urgent => 0,
      AlertSeverity.watch => 1,
      AlertSeverity.info => 2,
    };
  }
}
