import 'package:catchat/core/theme/app_theme.dart';
import 'package:catchat/models/care_log_entry.dart';
import 'package:catchat/screens/track_screen.dart';
import 'package:catchat/services/local_storage_service.dart';
import 'package:catchat/state/catchat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('CareLogEntry serializes and deserializes cleanly', () {
    final original = CareLogEntry(
      id: 'log_1',
      type: CareLogType.litter,
      timestamp: DateTime(2026, 12, 23, 14, 30),
      litterStatus: LitterStatus.straining,
      note: 'Strained twice with tiny clump',
    );
    final restored = CareLogEntry.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.type, CareLogType.litter);
    expect(restored.litterStatus, LitterStatus.straining);
    expect(restored.hasUrgentFlag, isTrue);
    expect(restored.note, original.note);
  });

  test('Controller persists add, update, delete and restore for logs', () async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);
    final now = DateTime.now();

    final play = CareLogEntry(
      id: 'p1',
      type: CareLogType.play,
      timestamp: now,
      durationMinutes: 20,
    );
    final meal = CareLogEntry(
      id: 'f1',
      type: CareLogType.feeding,
      timestamp: now,
      amountLabel: 'Normal',
      appetiteLevel: AppetiteLevel.eager,
    );

    await controller.addLog(play);
    await controller.addLog(meal);
    expect(controller.todayPlayMinutes, 20);
    expect(controller.todayMealsCount, 1);

    await controller.updateLog(play.copyWith(durationMinutes: 30));
    expect(controller.todayPlayMinutes, 30);

    final removed = await controller.deleteLog('p1');
    expect(removed, isNotNull);
    expect(controller.todayPlayMinutes, 0);

    await controller.restoreLog(removed!);
    expect(controller.todayPlayMinutes, 30);
    expect(storage.loadLogs().length, 2);
  });

  testWidgets('TrackScreen logs an entry and displays it in the timeline',
      (WidgetTester tester) async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: TrackScreen(controller: controller),
      ),
    );

    expect(find.text('Daily Timeline'), findsOneWidget);
    expect(find.text('0 entries'), findsOneWidget);

    await tester.tap(find.text('Log Event'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Log'), findsOneWidget);
    final saveButton = find.text('Save Entry');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('1 entry'), findsOneWidget);
    expect(controller.todayPlayMinutes, 15);
  });
}
