import 'package:catchat/core/config/api_config.dart';
import 'package:catchat/core/config/api_connection_service.dart';
import 'package:catchat/core/config/api_endpoints.dart';
import 'package:catchat/core/theme/app_theme.dart';
import 'package:catchat/screens/api_config_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Default ApiConfig has no hardcoded secrets or localhost URLs', () {
    expect(ApiConfig.backendBaseUrl, isEmpty);
    expect(ApiConfig.cloudinaryCloudName, isEmpty);
    expect(ApiConfig.cloudinaryUploadPreset, isEmpty);
    expect(ApiConfig.firebaseProjectId, isEmpty);
    expect(ApiConfig.firebaseAppId, isEmpty);
    expect(ApiConfig.aiAnalysisEndpoint, isEmpty);
    expect(ApiConfig.usesProductionHttps, isFalse);
  });

  test('ApiEndpoints resolves production paths cleanly', () {
    final health = ApiEndpoints.health(
      baseOverride: 'https://api.catchat-example.com/',
    );
    expect(health.toString(), 'https://api.catchat-example.com/api/health');

    final ai = ApiEndpoints.aiAnalyzeImage(
      baseOverride: 'https://api.catchat-example.com',
    );
    expect(
      ai.toString(),
      'https://api.catchat-example.com/api/ai/analyze-image',
    );
  });

  test('Static integration statuses accurately report notConfigured by default',
      () {
    final statuses = ApiConnectionService.buildStaticStatuses();
    expect(statuses.length, 4);
    expect(
      statuses.every((s) => s.state == IntegrationState.notConfigured),
      isTrue,
    );
  });

  testWidgets('ApiConfigScreen honestly reports unconfigured integrations',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ApiConfigScreen(),
      ),
    );

    expect(find.text('API & Integrations'), findsOneWidget);
    expect(find.text('Check Connections'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('AI Image Analysis'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AI Image Analysis'), findsOneWidget);
    expect(find.text('Not configured'), findsWidgets);
  });
}
