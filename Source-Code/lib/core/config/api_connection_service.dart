import 'api_config.dart';
import 'api_endpoints.dart';
import 'api_health_probe_stub.dart'
    if (dart.library.io) 'api_health_probe_io.dart';

enum IntegrationState {
  notConfigured('Not configured'),
  configured('Configured'),
  reachable('Reachable'),
  unreachable('Unreachable');

  const IntegrationState(this.label);
  final String label;
}

class EndpointProbeResult {
  const EndpointProbeResult({
    required this.reachable,
    required this.detail,
    this.statusCode,
    this.latencyMs,
  });

  final bool reachable;
  final String detail;
  final int? statusCode;
  final int? latencyMs;
}

class IntegrationStatus {
  const IntegrationStatus({
    required this.key,
    required this.title,
    required this.description,
    required this.state,
    required this.detail,
    this.endpointPreview,
  });

  final String key;
  final String title;
  final String description;
  final IntegrationState state;
  final String detail;
  final String? endpointPreview;
}

/// Checks non-secret configuration state and optionally probes HTTPS endpoints.
class ApiConnectionService {
  const ApiConnectionService._();

  static List<IntegrationStatus> buildStaticStatuses({
    String? backendOverride,
  }) {
    final override = backendOverride?.trim() ?? '';
    final effectiveBackend =
        override.isNotEmpty ? override : ApiConfig.backendBaseUrl.trim();
    final backendUri = ApiEndpoints.health(baseOverride: effectiveBackend);
    final hasBackend = backendUri != null &&
        (backendUri.scheme == 'https' || backendUri.scheme == 'http');
    final isHttpsNonLocal = backendUri != null &&
        backendUri.scheme == 'https' &&
        backendUri.host.toLowerCase() != 'localhost' &&
        backendUri.host != '127.0.0.1';

    final aiUri = ApiEndpoints.aiAnalyzeImage(baseOverride: effectiveBackend);

    return <IntegrationStatus>[
      IntegrationStatus(
        key: 'backend',
        title: 'Backend API (Node.js / MongoDB)',
        description:
            'Syncs accounts, cloud logs, and server-side secrets securely.',
        state: hasBackend
            ? IntegrationState.configured
            : IntegrationState.notConfigured,
        detail: !hasBackend
            ? 'No API_BASE_URL set — running 100% offline with local storage.'
            : (isHttpsNonLocal
                ? 'Production HTTPS URL configured. Tap Check Connections to test.'
                : 'Non-HTTPS or localhost URL detected. Use HTTPS in production.'),
        endpointPreview: backendUri?.toString(),
      ),
      IntegrationStatus(
        key: 'cloudinary',
        title: 'Cloudinary Media Upload',
        description:
            'Uses an unsigned upload preset only — API secrets remain on backend.',
        state: ApiConfig.isCloudinaryConfigured
            ? IntegrationState.configured
            : IntegrationState.notConfigured,
        detail: ApiConfig.isCloudinaryConfigured
            ? 'Cloud name "${ApiConfig.cloudinaryCloudName}" and unsigned preset configured.'
            : 'Provide CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET via --dart-define.',
        endpointPreview: ApiConfig.isCloudinaryConfigured
            ? 'https://api.cloudinary.com/v1_1/${ApiConfig.cloudinaryCloudName}/image/upload'
            : null,
      ),
      IntegrationStatus(
        key: 'firebase',
        title: 'Firebase Services',
        description:
            'Public app identifiers only — admin credentials stay server-side.',
        state: ApiConfig.isFirebaseConfigured
            ? IntegrationState.configured
            : IntegrationState.notConfigured,
        detail: ApiConfig.isFirebaseConfigured
            ? 'Project "${ApiConfig.firebaseProjectId}" identifiers configured.'
            : 'No google-services.json or FIREBASE_* defines found in this build.',
      ),
      IntegrationStatus(
        key: 'ai_analysis',
        title: 'AI Image Analysis',
        description:
            'Proxied through your backend so AI provider keys are never bundled in the APK.',
        state: (ApiConfig.isAiAnalysisConfigured || hasBackend)
            ? IntegrationState.configured
            : IntegrationState.notConfigured,
        detail: (ApiConfig.isAiAnalysisConfigured || hasBackend)
            ? 'Endpoint ready for backend verification.'
            : 'Set API_BASE_URL or AI_ANALYSIS_ENDPOINT via --dart-define.',
        endpointPreview: (ApiConfig.isAiAnalysisConfigured || hasBackend)
            ? aiUri?.toString()
            : null,
      ),
    ];
  }

  static Future<List<IntegrationStatus>> checkAllConnections({
    String? backendOverride,
  }) async {
    final base = buildStaticStatuses(backendOverride: backendOverride);
    final updated = <IntegrationStatus>[];

    for (final status in base) {
      if (status.state == IntegrationState.notConfigured) {
        updated.add(status);
        continue;
      }

      if (status.key == 'backend' && status.endpointPreview != null) {
        final uri = Uri.tryParse(status.endpointPreview!);
        if (uri != null) {
          final probe = await probeHttpEndpoint(uri);
          updated.add(
            IntegrationStatus(
              key: status.key,
              title: status.title,
              description: status.description,
              state: probe.reachable
                  ? IntegrationState.reachable
                  : IntegrationState.unreachable,
              detail: probe.detail,
              endpointPreview: status.endpointPreview,
            ),
          );
          continue;
        }
      }

      if (status.key == 'cloudinary' && status.endpointPreview != null) {
        final uri = Uri.tryParse(status.endpointPreview!);
        if (uri != null) {
          final probe = await probeHttpEndpoint(uri);
          updated.add(
            IntegrationStatus(
              key: status.key,
              title: status.title,
              description: status.description,
              // Cloudinary upload endpoint responds with 400/405 to GET when reachable.
              state: (probe.statusCode != null)
                  ? IntegrationState.reachable
                  : IntegrationState.unreachable,
              detail: probe.statusCode != null
                  ? 'Host reachable (HTTP ${probe.statusCode}, ${probe.latencyMs ?? 0} ms)'
                  : probe.detail,
              endpointPreview: status.endpointPreview,
            ),
          );
          continue;
        }
      }

      updated.add(status);
    }

    return updated;
  }
}
