import 'package:catchat/core/theme/app_theme.dart';
import 'package:catchat/data/enrichment_seed.dart';
import 'package:catchat/models/enrichment_idea.dart';
import 'package:catchat/screens/enrichment_screen.dart';
import 'package:catchat/services/local_storage_service.dart';
import 'package:catchat/state/catchat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('Enrichment seed items have unique IDs, materials, steps and safety tips',
      () {
    final ids = enrichmentSeed.map((idea) => idea.id).toSet();
    expect(ids.length, enrichmentSeed.length);
    expect(enrichmentSeed.length, greaterThanOrEqualTo(12));

    for (final category in EnrichmentCategory.values) {
      expect(
        enrichmentSeed.any((idea) => idea.category == category),
        isTrue,
      );
    }

    for (final idea in enrichmentSeed) {
      expect(idea.title.trim(), isNotEmpty);
      expect(idea.materials, isNotEmpty);
      expect(idea.steps.length, greaterThanOrEqualTo(3));
      expect(idea.safetyTip.trim(), isNotEmpty);
    }
  });

  test('Controller persists enrichment favorites and completed counts', () async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await controller.toggleIdeaFavorite('diy_cardboard_maze');
    await controller.markIdeaTried('diy_cardboard_maze');
    await controller.markIdeaTried('diy_cardboard_maze');

    expect(controller.isIdeaFavorite('diy_cardboard_maze'), isTrue);
    expect(controller.ideaTimesCompleted('diy_cardboard_maze'), 2);
    expect(controller.favoriteIdeaCount, 1);
    expect(controller.totalEnrichmentCompleted, 2);

    final reloaded = storage.loadEnrichmentStates();
    expect(reloaded['diy_cardboard_maze']?.isFavorite, isTrue);
    expect(reloaded['diy_cardboard_maze']?.timesCompleted, 2);
  });

  testWidgets('EnrichmentScreen filters ideas, opens details and marks tried',
      (WidgetTester tester) async {
    final storage = await LocalStorageService.create();
    final controller = CatChatController(storage);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: EnrichmentScreen(controller: controller),
      ),
    );

    expect(find.text('Cardboard Treat Maze'), findsOneWidget);

    final chaseChip = find.widgetWithText(FilterChip, 'Chase Toys');
    await tester.scrollUntilVisible(
      chaseChip,
      150,
      scrollable: find.descendant(
        of: find.ancestor(
          of: find.widgetWithText(FilterChip, 'All'),
          matching: find.byType(ListView),
        ),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(chaseChip);
    await tester.pumpAndSettle();
    expect(find.text('Cardboard Treat Maze'), findsNothing);
    expect(find.text('Crumpled Paper Soccer'), findsOneWidget);

    await tester.tap(find.text('Crumpled Paper Soccer'));
    await tester.pumpAndSettle();
    expect(find.text('Materials Needed'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Safety tip'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Safety tip'), findsOneWidget);

    final markTried = find.text('Mark Tried');
    await tester.scrollUntilVisible(
      markTried,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(markTried);
    await tester.pumpAndSettle();
    await tester.tap(markTried);
    await tester.pumpAndSettle();
    expect(controller.ideaTimesCompleted('diy_paper_soccer'), 1);
  });
}
