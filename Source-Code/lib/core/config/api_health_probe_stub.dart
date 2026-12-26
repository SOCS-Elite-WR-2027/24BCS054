import 'api_connection_service.dart';

/// Web fallback when `dart:io` `HttpClient` is unavailable.
Future<EndpointProbeResult> probeHttpEndpoint(Uri uri) async {
  return const EndpointProbeResult(
    reachable: false,
    detail: 'Live socket health check is supported on Android builds.',
  );
}
