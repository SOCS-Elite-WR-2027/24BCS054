import 'dart:async';
import 'dart:io';

import 'api_connection_service.dart';

/// Native (Android/desktop/VM) HTTP GET health probe.
Future<EndpointProbeResult> probeHttpEndpoint(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  final stopwatch = Stopwatch()..start();
  try {
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 6));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 6));
    await response.drain<void>();
    stopwatch.stop();

    final ok = response.statusCode >= 200 && response.statusCode < 400;
    return EndpointProbeResult(
      reachable: ok,
      statusCode: response.statusCode,
      latencyMs: stopwatch.elapsedMilliseconds,
      detail: ok
          ? 'HTTP ${response.statusCode} • ${stopwatch.elapsedMilliseconds} ms'
          : 'Responded with HTTP ${response.statusCode}',
    );
  } on TimeoutException {
    return const EndpointProbeResult(
      reachable: false,
      detail: 'Connection timed out after 6 s',
    );
  } on SocketException catch (error) {
    return EndpointProbeResult(
      reachable: false,
      detail: 'Network unreachable (${error.message})',
    );
  } catch (error) {
    return EndpointProbeResult(
      reachable: false,
      detail: 'Check failed: $error',
    );
  } finally {
    client.close(force: true);
  }
}
