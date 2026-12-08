import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/features/work/data/projects.dart';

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

  test('build_web emits robots.txt and a sitemap for every case study', () {
    final robots = buildRobotsTxt(siteUrl: 'https://sayedsaad.dev/');
    expect(robots, contains('User-agent: *'));
    expect(robots, contains('Allow: /'));
    expect(robots, contains('Sitemap: https://sayedsaad.dev/sitemap.xml'));

    final sitemap = buildSitemapXml(
      siteUrl: 'https://sayedsaad.dev/',
      projectSlugs: portfolioProjectSlugs,
    );
    expect(sitemap, contains('<loc>https://sayedsaad.dev/</loc>'));
    expect(sitemap, contains('<loc>https://sayedsaad.dev/work</loc>'));
    for (final slug in portfolioProjectSlugs) {
      expect(sitemap, contains('<loc>https://sayedsaad.dev/work/$slug</loc>'));
    }

    expect(
      buildSitemapXml(siteUrl: null, projectSlugs: portfolioProjectSlugs),
      isEmpty,
    );
    expect(buildRobotsTxt(), isNot(contains('Sitemap:')));
  });

  test('sitemap project slugs stay in sync with the project catalog', () {
    expect(
      portfolioProjectSlugs,
      portfolioProjects.map((project) => project.slug).toList(),
    );
  });

  test('404 shell is noindex and drops the canonical link', () {
    final template = File('web/index.html').readAsStringSync();
    final withSite = processBuiltIndexHtml(
      template,
      siteUrl: 'https://sayedsaad.dev',
    );
    final notFound = buildNotFoundHtml(withSite);

    expect(
      notFound,
      contains('<meta name="robots" content="noindex, follow">'),
    );
    expect(notFound, isNot(contains('rel="canonical"')));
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
