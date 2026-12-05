import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/app/router/app_router.dart';

void main() {
  test('Browser locations keep their path and fragment', () {
    expect(initialLocationFrom(Uri.parse('/')), '/');
    expect(initialLocationFrom(Uri.parse('/work')), '/work');
    expect(
      initialLocationFrom(Uri.parse('/work/talia-quran')),
      '/work/talia-quran',
    );
    expect(initialLocationFrom(Uri.parse('/#contact')), '/#contact');
    expect(
      initialLocationFrom(Uri.parse('/work/talia-quran#overview')),
      '/work/talia-quran#overview',
    );
    expect(
      initialLocationFrom(Uri.parse('https://sayedsaad.dev/#about')),
      '/#about',
    );
    expect(
      initialLocationFrom(Uri.parse('https://sayedsaad.dev/work/annex-group')),
      '/work/annex-group',
    );
  });

  test('Empty paths and fragments normalise to the root', () {
    expect(initialLocationFrom(Uri.parse('https://sayedsaad.dev')), '/');
    expect(initialLocationFrom(Uri.parse('https://sayedsaad.dev/#')), '/');
  });

  test('Base path helpers normalize and strip prefixes', () {
    expect(normalizeAppBasePath(''), '');
    expect(normalizeAppBasePath('/'), '');
    expect(normalizeAppBasePath('/Sayed-Saad'), '/Sayed-Saad');
    expect(normalizeAppBasePath('Sayed-Saad/'), '/Sayed-Saad');

    expect(
      logicalPathFrom('/Sayed-Saad/work', basePath: '/Sayed-Saad'),
      '/work',
    );
    expect(logicalPathFrom('/Sayed-Saad', basePath: '/Sayed-Saad'), '/');
    expect(logicalPathFrom('/Sayed-Saad/', basePath: '/Sayed-Saad'), '/');
    expect(logicalPathFrom('/work', basePath: ''), '/work');
  });

  test('Initial locations strip the served subpath prefix', () {
    expect(
      initialLocationFrom(
        Uri.parse('https://sayedsaad96.github.io/Sayed-Saad/'),
        basePath: '/Sayed-Saad',
      ),
      '/',
    );
    expect(
      initialLocationFrom(
        Uri.parse('https://sayedsaad96.github.io/Sayed-Saad/work/talia-quran'),
        basePath: '/Sayed-Saad',
      ),
      '/work/talia-quran',
    );
    expect(
      initialLocationFrom(
        Uri.parse('https://sayedsaad96.github.io/Sayed-Saad/#contact'),
        basePath: '/Sayed-Saad',
      ),
      '/#contact',
    );
  });
}
