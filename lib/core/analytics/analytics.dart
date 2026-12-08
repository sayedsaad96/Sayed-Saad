import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:sayed_saad_portfolio/core/config/site_config.dart';

/// Receives privacy-conscious product events.
///
/// Implementations must never throw into the UI: analytics is best-effort and
/// can be disabled at build time by leaving `ANALYTICS_ENDPOINT_URL` unset.
abstract interface class AnalyticsSink {
  Future<void> send(Map<String, Object?> payload);
}

/// The default sink used when no endpoint is configured.
class NoopAnalyticsSink implements AnalyticsSink {
  const NoopAnalyticsSink();

  @override
  Future<void> send(Map<String, Object?> payload) async {}
}

/// Posts one JSON object per event. No cookies, no personal data, and no
/// third-party script are involved; the site owner supplies the endpoint.
class HttpAnalyticsSink implements AnalyticsSink {
  const HttpAnalyticsSink({required this.endpoint});

  final Uri endpoint;

  @override
  Future<void> send(Map<String, Object?> payload) async {
    try {
      await http
          .post(
            endpoint,
            headers: const <String, String>{'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 4));
    } catch (error) {
      // A dropped event must never surface as a product failure.
      debugPrint('Analytics event dropped: $error');
    }
  }
}

/// Small event facade with an explicit on/off switch.
@immutable
class AnalyticsService {
  const AnalyticsService({
    required this.enabled,
    required this.siteUrl,
    required this.sink,
  });

  final bool enabled;
  final String? siteUrl;
  final AnalyticsSink sink;

  /// Records a non-PII event. [properties] must contain only product facts
  /// such as a CTA name, project slug, or project type.
  void track(
    String event, {
    String? path,
    String? locale,
    Map<String, Object?> properties = const <String, Object?>{},
  }) {
    if (!enabled) return;
    final payload = <String, Object?>{
      'event': event,
      'path': ?path,
      'locale': ?locale,
      'site': ?siteUrl,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      ...properties,
    };
    unawaited(sink.send(payload));
  }
}

final analyticsSinkProvider = Provider<AnalyticsSink>((ref) {
  final endpoint = ref.watch(siteConfigProvider).analyticsEndpointUrl;
  return endpoint == null
      ? const NoopAnalyticsSink()
      : HttpAnalyticsSink(endpoint: endpoint);
});

final analyticsProvider = Provider<AnalyticsService>((ref) {
  final config = ref.watch(siteConfigProvider);
  return AnalyticsService(
    enabled: config.isAnalyticsEnabled,
    siteUrl: config.siteUrl?.toString(),
    sink: ref.watch(analyticsSinkProvider),
  );
});
