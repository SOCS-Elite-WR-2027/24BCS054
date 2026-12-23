import 'dart:convert';

import 'package:catchat/core/constants/app_constants.dart';
import 'package:catchat/models/care_log_entry.dart';
import 'package:catchat/models/cat_profile.dart';
import 'package:catchat/services/local_storage_service.dart';
import 'package:catchat/state/catchat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('CatProfile JSON round-trip preserves all fields', () {
    const profile = CatProfile(
      id: 'cat_42',
      name: 'Miso',
      ageYears: 4,
      weightKg: 4.3,
      isIndoor: true,
      targetPlayMinutesPerDay: 30,
      targetMealsPerDay: 3,
      targetLitterVisitsPerDay: 3,
      onboardingCompleted: true,
    );

    final restored = CatProfile.fromJson(profile.toJson());
    expect(restored.id, 'cat_42');
    expect(restored.name, 'Miso');
    expect(restored.ageYears, 4);
    expect(restored.weightKg, 4.3);
    expect(restored.isIndoor, isTrue);
    expect(restored.targetPlayMinutesPerDay, 30);
    expect(restored.onboardingCompleted, isTrue);
  });

  test('Full app state persists across simulated restarts', () async {
    final storage1 = await LocalStorageService.create();
    final controller1 = CatChatController(storage1);

    await controller1.completeOnboarding(
      name: 'Luna',
      ageYears: 3,
      isIndoor: true,
      targetPlayMinutesPerDay: 20,
      targetMealsPerDay: 2,
      targetLitterVisitsPerDay: 3,
    );
    await controller1.setThemeMode(ThemeMode.dark);
    await controller1.addLog(
      CareLogEntry(
        id: 'persist_log_1',
        type: CareLogType.litter,
        timestamp: DateTime.now(),
        litterStatus: LitterStatus.straining,
        note: 'Flag test',
      ),
    );
    await controller1.toggleIdeaFavorite('diy_cardboard_maze');
    await controller1.markIdeaTried('diy_cardboard_maze');

    final alertId = controller1.topActionableAlert!.id;
    await controller1.toggleAlertAcknowledged(alertId);

    // Simulate cold restart with fresh service & controller instances.
    final storage2 = await LocalStorageService.create();
    final controller2 = CatChatController(storage2);

    expect(controller2.isOnboardingComplete, isTrue);
    expect(controller2.profile.name, 'Luna');
    expect(controller2.themeMode, ThemeMode.dark);
    expect(controller2.logs.length, 1);
    expect(controller2.logs.first.id, 'persist_log_1');
    expect(controller2.isIdeaFavorite('diy_cardboard_maze'), isTrue);
    expect(controller2.ideaTimesCompleted('diy_cardboard_maze'), 1);
    expect(controller2.actionableAlertCount, 0);

    final snapshot = jsonDecode(controller2.exportDataJson()) as Map<String, dynamic>;
    expect(snapshot['schemaVersion'], AppConstants.storageSchemaVersion);
    expect((snapshot['logs'] as List<dynamic>).length, 1);
  });

  test('Storage gracefully recovers from malformed JSON values', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.profileKey: '{invalid-json',
      AppConstants.logsKey: 'not-a-list',
      AppConstants.alertsAckKey: '12345',
      AppConstants.enrichmentStateKey: 'broken',
    });

    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    expect(controller.isOnboardingComplete, isFalse);
    expect(controller.logs, isEmpty);
    expect(controller.favoriteIdeaCount, 0);
  });

  test('Sample data loader, clearAllLogs, and resetAllData work cleanly',
      () async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await controller.completeOnboarding(
      name: 'Oliver',
      ageYears: 5,
      isIndoor: true,
      targetPlayMinutesPerDay: 25,
      targetMealsPerDay: 3,
      targetLitterVisitsPerDay: 3,
    );
    await controller.loadSampleData();
    expect(controller.logs.length, greaterThan(40));
    expect(controller.actionableAlertCount, greaterThan(0));

    await controller.clearAllLogs();
    expect(controller.logs, isEmpty);
    expect(controller.profile.name, 'Oliver');

    await controller.resetAllData();
    expect(controller.isOnboardingComplete, isFalse);
    expect(controller.profile.name, isEmpty);
    expect(controller.themeMode, ThemeMode.system);
  });
}
