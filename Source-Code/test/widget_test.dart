import 'package:catchat/app/catchat_app.dart';
import 'package:catchat/services/local_storage_service.dart';
import 'package:catchat/state/catchat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Shows onboarding on first launch and transitions to Home',
      (WidgetTester tester) async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await tester.pumpWidget(CatChatApp(controller: controller));
    expect(find.text('Set Up Your Cat'), findsOneWidget);

    // Move to page 2 and complete onboarding.
    final setupButton = find.text('Set Up Your Cat');
    await tester.ensureVisible(setupButton);
    await tester.tap(setupButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Miso');
    final startButton = find.text('Start CatChat');
    await tester.ensureVisible(startButton);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    // Verify Home shell and 5-tab navigation bar render.
    final navBar = find.byType(NavigationBar);
    expect(find.text('Hello, Miso’s human!'), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Decode')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Track')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Alerts')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Play')), findsOneWidget);

    // Switch to Decode tab and verify Milestone 2 guide loads.
    await tester.tap(find.text('Decode'));
    await tester.pumpAndSettle();
    expect(find.text('Body Language'), findsOneWidget);
    expect(find.text('Meows'), findsOneWidget);
    expect(find.text('Litter Habits'), findsOneWidget);

    // Switch to Track tab and verify Milestone 3 tracker loads.
    await tester.tap(find.text('Track'));
    await tester.pumpAndSettle();
    expect(find.text('7-Day Pattern'), findsOneWidget);
    expect(find.text('Daily Timeline'), findsOneWidget);

    // Switch to Alerts tab and verify Milestone 4 screen loads.
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Wellness Alerts'), findsOneWidget);

    // Switch to Play tab and verify Milestone 5 screen loads.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Play')));
    await tester.pumpAndSettle();
    expect(find.text('DIY Play & Enrichment'), findsOneWidget);

    // Return Home and open SettingsScreen.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings & Cat Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Profile'), findsOneWidget);
    expect(find.text('Theme Mode'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
  });
}
