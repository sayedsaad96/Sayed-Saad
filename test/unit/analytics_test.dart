import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';

class _RecordingSink implements AnalyticsSink {
  final List<Map<String, Object?>> events = <Map<String, Object?>>[];

  @override
  Future<void> send(Map<String, Object?> payload) async {
    events.add(payload);
  }
}

void main() {
  test('AnalyticsService sends nothing when no endpoint is configured', () {
    final sink = _RecordingSink();
    final service = AnalyticsService(enabled: false, siteUrl: null, sink: sink);

    service.track('page_view', path: '/');

    expect(sink.events, isEmpty);
  });

  test('AnalyticsService sends only product metadata', () async {
    final sink = _RecordingSink();
    final service = AnalyticsService(
      enabled: true,
      siteUrl: 'https://sayedsaad.dev',
      sink: sink,
    );

    service.track(
      'cta_click',
      path: '/work/talia-quran',
      locale: 'en',
      properties: <String, Object?>{
        'cta': 'case_study_contact',
        'project': 'talia-quran',
      },
    );
    await Future<void>.delayed(Duration.zero);

    expect(sink.events, hasLength(1));
    final event = sink.events.single;
    expect(event['event'], 'cta_click');
    expect(event['path'], '/work/talia-quran');
    expect(event['locale'], 'en');
    expect(event['cta'], 'case_study_contact');
    expect(event['project'], 'talia-quran');
    expect(event['site'], 'https://sayedsaad.dev');
    expect(event.containsKey('email'), isFalse);
    expect(event.containsKey('name'), isFalse);
    expect(event.containsKey('message'), isFalse);
  });
}
