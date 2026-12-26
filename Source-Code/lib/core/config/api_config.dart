/// Public, non-secret API & integration configuration for CatChat.
///
/// Provide values at build time using `--dart-define` or
/// `--dart-define-from-file=env/env.example.json`.
///
/// SECURITY: Never place private API secrets, database connection strings
/// (e.g. MongoDB URIs), service-account JSONs, or AI provider keys here.
/// Those secrets must stay on the backend server.
class ApiConfig {
  const ApiConfig._();

  /// Base URL of the CatChat backend (HTTPS in production, no trailing slash).
  static const String backendBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Optional Cloudinary cloud name (public identifier only).
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: '',
  );

  /// Optional unsigned Cloudinary upload preset (never use an API secret).
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: '',
  );

  /// Public Firebase identifiers (optional; no private admin keys).
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );

  static const String firebaseAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '',
  );

  /// Optional backend-proxied AI image analysis path or full HTTPS URL.
  static const String aiAnalysisEndpoint = String.fromEnvironment(
    'AI_ANALYSIS_ENDPOINT',
    defaultValue: '',
  );

  static bool get hasBackendUrl => _isValidHttpsOrHttpUrl(backendBaseUrl);

  static bool get isCloudinaryConfigured =>
      cloudinaryCloudName.trim().isNotEmpty &&
      cloudinaryUploadPreset.trim().isNotEmpty;

  static bool get isFirebaseConfigured =>
      firebaseProjectId.trim().isNotEmpty && firebaseAppId.trim().isNotEmpty;

  static bool get isAiAnalysisConfigured {
    final trimmed = aiAnalysisEndpoint.trim();
    if (trimmed.isEmpty) return false;
    return _isValidHttpsOrHttpUrl(trimmed) || hasBackendUrl;
  }

  static bool get usesProductionHttps {
    if (!hasBackendUrl) return false;
    final uri = Uri.tryParse(backendBaseUrl.trim());
    return uri != null &&
        uri.scheme == 'https' &&
        !_isLocalhostHost(uri.host);
  }

  static bool _isValidHttpsOrHttpUrl(String raw) {
    final uri = Uri.tryParse(raw.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  static bool _isLocalhostHost(String host) {
    final lower = host.toLowerCase();
    return lower == 'localhost' || lower == '127.0.0.1' || lower == '::1';
  }
}
