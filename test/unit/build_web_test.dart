import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/build_web.dart';

void main() {
  test('build_web injects canonical and OG URLs when siteUrl is provided and strips markers otherwise', () {
    final template = File('web/index.html').readAsStringSync();

    final withoutSite = processBuiltIndexHtml(template);
    expect(withoutSite, isNot(contains('__CANONICAL_META__')));
    expect(withoutSite, isNot(contains('rel="canonical"')));
    expect(withoutSite, isNot(contains('property="og:url"')));

    final withSite = processBuiltIndexHtml(
      template,
      siteUrl: 'https://sayedsaad.dev/',
    );
    expect(
      withSite,
      contains('<link rel="canonical" href="https://sayedsaad.dev/">'),
    );
    expect(
      withSite,
      contains('<meta property="og:url" content="https://sayedsaad.dev/">'),
    );
    expect(
      withSite,
      contains(
        '<meta property="og:image" content="https://sayedsaad.dev/og-image.png">',
      ),
    );
    expect(withSite, contains('"url": "https://sayedsaad.dev/"'));
  });

  test('build_web normalizes --base-href for subpath deployments', () {
    expect(normalizeBaseHref(null), isNull);
    expect(normalizeBaseHref(''), isNull);
    expect(normalizeBaseHref('   '), isNull);
    expect(normalizeBaseHref('/'), '/');
    expect(normalizeBaseHref('/Sayed-Saad'), '/Sayed-Saad/');
    expect(normalizeBaseHref('Sayed-Saad/'), '/Sayed-Saad/');
    expect(
      () => normalizeBaseHref('https://example.com/Sayed-Saad/'),
      throwsArgumentError,
    );
  });
}
