import 'package:catchat/core/theme/app_theme.dart';
import 'package:catchat/models/care_log_entry.dart';
import 'package:catchat/models/cat_profile.dart';
import 'package:catchat/models/wellness_alert.dart';
import 'package:catchat/screens/alerts_screen.dart';
import 'package:catchat/services/anomaly_detector_service.dart';
import 'package:catchat/services/local_storage_service.dart';
import 'package:catchat/state/catchat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 23, 18, 0);
  final sampleProfile = CatProfile.initial().copyWith(
    name: 'Miso',
    onboardingCompleted: true,
    targetPlayMinutesPerDay: 25,
    targetMealsPerDay: 3,
    targetLitterVisitsPerDay: 3,
  );

  test('Flags urgent straining litter log immediately', () {
    final logs = <CareLogEntry>[
      CareLogEntry(
        id: 'u1',
        type: CareLogType.litter,
        timestamp: fixedNow.subtract(const Duration(hours: 2)),
        litterStatus: LitterStatus.straining,
      ),
    ];

    final alerts = AnomalyDetectorService.analyze(
      logs: logs,
      profile: sampleProfile,
      acknowledgedIds: <String>{},
      now: fixedNow,
    );

    expect(
      alerts.any(
        (a) =>
            a.severity == AlertSeverity.urgent &&
            a.title.contains('straining'),
      ),
      isTrue,
    );
  });

  test('Flags play drop and repeated irregular litter observations', () {
    final logs = <CareLogEntry>[];
    // 6 baseline days with healthy 30 min play, 3 meals, 3 normal litter visits.
    for (var day = 3; day <= 8; day++) {
      final date = fixedNow.subtract(Duration(days: day));
      logs.add(CareLogEntry(
        id: 'p_$day',
        type: CareLogType.play,
        timestamp: date,
        durationMinutes: 30,
      ));
      for (var m = 0; m < 3; m++) {
        logs.add(CareLogEntry(
          id: 'f_${day}_$m',
          type: CareLogType.feeding,
          timestamp: date,
          amountLabel: 'Normal',
          appetiteLevel: AppetiteLevel.normal,
        ));
      }
      for (var l = 0; l < 3; l++) {
        logs.add(CareLogEntry(
          id: 'l_${day}_$l',
          type: CareLogType.litter,
          timestamp: date,
          litterStatus: LitterStatus.normal,
        ));
      }
    }

    // Recent 3 days: low play (5 min) and 2 soft stools.
    for (var day = 0; day <= 2; day++) {
      final date = fixedNow.subtract(Duration(days: day));
      logs.add(CareLogEntry(
        id: 'rp_$day',
        type: CareLogType.play,
        timestamp: date,
        durationMinutes: 5,
      ));
      logs.add(CareLogEntry(
        id: 'rf_$day',
        type: CareLogType.feeding,
        timestamp: date,
        amountLabel: 'Normal',
        appetiteLevel: AppetiteLevel.normal,
      ));
      logs.add(CareLogEntry(
        id: 'rl_$day',
        type: CareLogType.litter,
        timestamp: date,
        litterStatus: day < 2 ? LitterStatus.soft : LitterStatus.normal,
      ));
    }

    final alerts = AnomalyDetectorService.analyze(
      logs: logs,
      profile: sampleProfile,
      acknowledgedIds: <String>{},
      now: fixedNow,
    );

    expect(alerts.any((a) => a.title.contains('Lower playtime')), isTrue);
    expect(alerts.any((a) => a.title.contains('litter-box changes')), isTrue);
  });

  test('Shows calibration note when fewer than 3 days are logged', () {
    final alerts = AnomalyDetectorService.analyze(
      logs: <CareLogEntry>[],
      profile: sampleProfile,
      acknowledgedIds: <String>{},
      now: fixedNow,
    );

    expect(
      alerts.any(
        (a) =>
            a.severity == AlertSeverity.info &&
            a.title.contains('baseline'),
      ),
      isTrue,
    );
  });

  testWidgets('AlertsScreen allows marking an alert reviewed and persists it',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await controller.addLog(
      CareLogEntry(
        id: 's1',
        type: CareLogType.litter,
        timestamp: DateTime.now(),
        litterStatus: LitterStatus.bloodOrUnusual,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AlertsScreen(controller: controller),
      ),
    );

    expect(find.text('Blood or unusual litter sign logged'), findsOneWidget);
    expect(controller.actionableAlertCount, 1);

    final markReviewed = find.text('Mark reviewed').first;
    await tester.ensureVisible(markReviewed);
    await tester.tap(markReviewed);
    await tester.pumpAndSettle();

    expect(controller.actionableAlertCount, 0);
  });
}
