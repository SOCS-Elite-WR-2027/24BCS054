import 'api_config.dart';

/// Centralized endpoint path builder for optional backend integrations.
class ApiEndpoints {
  const ApiEndpoints._();

  static String get _base {
    final trimmed = ApiConfig.backendBaseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static Uri? resolve(String pathOrUrl, {String? baseOverride}) {
    final trimmed = pathOrUrl.trim();
    if (trimmed.isEmpty) return null;

    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
      return parsed;
    }

    final base = (baseOverride ?? _base).trim();
    if (base.isEmpty) return null;
    final cleanBase =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return Uri.tryParse('$cleanBase$cleanPath');
  }

  static Uri? health({String? baseOverride}) =>
      resolve('/api/health', baseOverride: baseOverride);

  static Uri? authRegister({String? baseOverride}) =>
      resolve('/api/auth/register', baseOverride: baseOverride);

  static Uri? authLogin({String? baseOverride}) =>
      resolve('/api/auth/login', baseOverride: baseOverride);

  static Uri? careLogs({String? baseOverride}) =>
      resolve('/api/logs', baseOverride: baseOverride);

  static Uri? appVersion({String? baseOverride}) =>
      resolve('/api/app/version', baseOverride: baseOverride);

  static Uri? aiAnalyzeImage({String? baseOverride}) {
    final custom = ApiConfig.aiAnalysisEndpoint.trim();
    if (custom.isNotEmpty) {
      return resolve(custom, baseOverride: baseOverride);
    }
    return resolve('/api/ai/analyze-image', baseOverride: baseOverride);
  }
}
