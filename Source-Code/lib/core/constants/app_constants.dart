class AppConstants {
  const AppConstants._();

  static const String appName = 'CatChat';
  static const String appTagline = 'Understand every purr, meow & habit.';

  // SharedPreferences keys
  static const int storageSchemaVersion = 1;
  static const String schemaVersionKey = 'catchat_schema_version_v1';
  static const String profileKey = 'catchat_profile_v1';
  static const String themeModeKey = 'catchat_theme_mode_v1';
  static const String logsKey = 'catchat_logs_v1';
  static const String alertsAckKey = 'catchat_alerts_ack_v1';
  static const String enrichmentStateKey = 'catchat_enrichment_state_v1';

  // Default daily wellness targets
  static const int defaultPlayMinutes = 25;
  static const int defaultMealsPerDay = 3;
  static const int defaultLitterVisitsPerDay = 3;

  // Non-diagnostic disclaimer
  static const String vetDisclaimer =
      'CatChat is an informational wellness guide and is not a substitute for professional veterinary care. '
      'If your cat seems in pain, strains in the litter box, or stops eating, contact a veterinarian promptly.';
}
