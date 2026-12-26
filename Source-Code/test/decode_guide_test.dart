import 'package:catchat/core/theme/app_theme.dart';
import 'package:catchat/data/body_language_seed.dart';
import 'package:catchat/data/litter_habits_seed.dart';
import 'package:catchat/data/meow_decoder_seed.dart';
import 'package:catchat/models/guide_item.dart';
import 'package:catchat/screens/decode_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('All guide seed items have unique IDs and required content', () {
    final allItems = <GuideItem>[
      ...bodyLanguageSeed,
      ...meowDecoderSeed,
      ...litterHabitsSeed,
    ];
    final ids = allItems.map((item) => item.id).toSet();

    expect(ids.length, allItems.length);
    expect(bodyLanguageSeed.length, greaterThanOrEqualTo(10));
    expect(meowDecoderSeed.length, greaterThanOrEqualTo(8));
    expect(litterHabitsSeed.length, greaterThanOrEqualTo(8));

    for (final item in allItems) {
      expect(item.title.trim(), isNotEmpty);
      expect(item.summary.trim(), isNotEmpty);
      expect(item.signalCue.trim(), isNotEmpty);
      expect(item.moodOrMeaning.trim(), isNotEmpty);
      expect(item.recommendedAction.trim(), isNotEmpty);
      expect(item.tags, isNotEmpty);
    }
  });

  testWidgets('DecodeScreen supports search, severity filters, tabs and detail sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DecodeScreen(),
      ),
    );

    expect(find.text('Body Language'), findsOneWidget);
    expect(find.text('Slow Blink'), findsOneWidget);

    // Filter by Urgent on Body Language tab.
    await tester.tap(find.widgetWithText(FilterChip, 'Urgent'));
    await tester.pumpAndSettle();
    expect(find.text('Slow Blink'), findsNothing);
    expect(find.text('Open-Mouth Breathing / Panting'), findsOneWidget);

    // Reset filter and switch to Meows tab.
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meows'));
    await tester.pumpAndSettle();
    expect(find.text('Chirp or Trill ("Mrrp!")'), findsOneWidget);

    // Search and open detail sheet.
    await tester.enterText(find.byType(TextField), 'trill');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chirp or Trill ("Mrrp!")'));
    await tester.pumpAndSettle();
    expect(find.text('What It Means'), findsOneWidget);
    final gotItButton = find.text('Got it');
    await tester.scrollUntilVisible(
      find.text('What To Do'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('What To Do'), findsOneWidget);
    await tester.scrollUntilVisible(
      gotItButton,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(gotItButton);
    await tester.pumpAndSettle();

    // Clear search and switch to Litter Habits tab.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Litter Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Steady, Well-Formed Clumps'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Urgent'));
    await tester.pumpAndSettle();
    expect(find.text('Straining with Little or No Output'), findsOneWidget);
  });
}
