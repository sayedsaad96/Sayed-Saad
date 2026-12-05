import 'dart:io';

/// Builds the release web bundle and injects optional canonical/Open Graph URLs
/// plus a `404.html` SPA fallback copy for static hosts without rewrites.
Future<void> main(List<String> args) async {
  final options = _BuildOptions.parse(args);

  if (!options.skipBuild) {
    final flutterArgs = <String>[
      'build',
      'web',
      '--release',
      if (options.wasm) '--wasm',
      if (options.noPub) '--no-pub',
      if (options.baseHref != null) '--base-href=${options.baseHref}',
      ...options.toDartDefines(),
    ];

    stdout.writeln('Running: flutter ${flutterArgs.join(' ')}');
    final result = await Process.run(
      Platform.isWindows ? 'flutter.bat' : 'flutter',
      flutterArgs,
      runInShell: Platform.isWindows,
    );
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    if (result.exitCode != 0) {
      exitCode = result.exitCode;
      return;
    }
  }

  final outputDir = Directory(options.outputDir);
  final indexFile = File(
    '${outputDir.path}${Platform.pathSeparator}index.html',
  );
  if (!indexFile.existsSync()) {
    stderr.writeln('Expected ${indexFile.path} after web build.');
    exitCode = 1;
    return;
  }

  final originalHtml = indexFile.readAsStringSync();
  final updatedHtml = processBuiltIndexHtml(
    originalHtml,
    siteUrl: options.siteUrl,
  );
  indexFile.writeAsStringSync(updatedHtml);

  final notFoundFile = File(
    '${outputDir.path}${Platform.pathSeparator}404.html',
  );
  notFoundFile.writeAsStringSync(updatedHtml);

  stdout.writeln(
    'Finalized ${indexFile.path} and wrote ${notFoundFile.path}'
    '${options.siteUrl == null ? ' (no SITE_URL set)' : ' for ${options.siteUrl}'}.',
  );
}

String processBuiltIndexHtml(String html, {String? siteUrl}) {
  final normalized = normalizeSiteUrl(siteUrl);
  if (normalized == null) {
    return html
        .replaceAll('<!-- __CANONICAL_META__ -->', '')
        .replaceAll('<!-- __OG_URL_META__ -->', '')
        .replaceAll('<!-- __OG_IMAGE_META__ -->', '')
        .replaceAll('<!-- __TWITTER_IMAGE_META__ -->', '')
        .replaceAll('__JSON_LD_URL__', '');
  }

  final ogImageUrl = '$normalized/og-image.png';
  return html
      .replaceAll(
        '<!-- __CANONICAL_META__ -->',
        '<link rel="canonical" href="$normalized/">',
      )
      .replaceAll(
        '<!-- __OG_URL_META__ -->',
        '<meta property="og:url" content="$normalized/">',
      )
      .replaceAll(
        '<!-- __OG_IMAGE_META__ -->',
        '<meta property="og:image" content="$ogImageUrl">\n'
            '  <meta property="og:image:width" content="1200">\n'
            '  <meta property="og:image:height" content="630">',
      )
      .replaceAll(
        '<!-- __TWITTER_IMAGE_META__ -->',
        '<meta name="twitter:image" content="$ogImageUrl">',
      )
      .replaceAll('__JSON_LD_URL__', ',\n        "url": "$normalized/"');
}

/// Normalizes a `--base-href` path prefix for subpath deployments such as
/// a GitHub Pages project site (`/Sayed-Saad/`). Flutter requires the value
/// to start and end with `/`; a missing or empty value keeps the `/` default.
String? normalizeBaseHref(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.contains('://') ||
      trimmed.contains('?') ||
      trimmed.contains('#')) {
    throw ArgumentError(
      '--base-href must be a path-only prefix like /Sayed-Saad/: "$raw"',
    );
  }
  final withLeadingSlash = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return withLeadingSlash.endsWith('/')
      ? withLeadingSlash
      : '$withLeadingSlash/';
}

String? normalizeSiteUrl(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final parsed = Uri.tryParse(trimmed);
  if (parsed == null ||
      parsed.scheme.toLowerCase() != 'https' ||
      parsed.host.isEmpty) {
    throw ArgumentError('SITE_URL must be a valid https:// URL: "$raw"');
  }
  final cleanPath = parsed.path.endsWith('/')
      ? parsed.path.substring(0, parsed.path.length - 1)
      : parsed.path;
  return parsed
      .replace(path: cleanPath, query: null, fragment: null)
      .toString();
}

class _BuildOptions {
  const _BuildOptions({
    this.siteUrl,
    this.baseHref,
    this.contactEndpoint,
    this.contactEmail,
    this.whatsappNumber,
    this.cvUrl,
    this.defaultLocale,
    this.wasm = false,
    this.noPub = false,
    this.skipBuild = false,
    this.outputDir = 'build/web',
  });

  factory _BuildOptions.parse(List<String> args) {
    String? siteUrl;
    String? baseHref;
    String? contactEndpoint;
    String? contactEmail;
    String? whatsappNumber;
    String? cvUrl;
    String? defaultLocale;
    var wasm = false;
    var noPub = false;
    var skipBuild = false;
    var outputDir = 'build/web';

    for (final arg in args) {
      if (arg.startsWith('--site-url=')) {
        siteUrl = arg.substring('--site-url='.length);
      } else if (arg.startsWith('--base-href=')) {
        baseHref = arg.substring('--base-href='.length);
      } else if (arg.startsWith('--contact-endpoint=')) {
        contactEndpoint = arg.substring('--contact-endpoint='.length);
      } else if (arg.startsWith('--contact-email=')) {
        contactEmail = arg.substring('--contact-email='.length);
      } else if (arg.startsWith('--whatsapp-number=')) {
        whatsappNumber = arg.substring('--whatsapp-number='.length);
      } else if (arg.startsWith('--cv-url=')) {
        cvUrl = arg.substring('--cv-url='.length);
      } else if (arg.startsWith('--default-locale=')) {
        defaultLocale = arg.substring('--default-locale='.length);
      } else if (arg.startsWith('--output-dir=')) {
        outputDir = arg.substring('--output-dir='.length);
      } else if (arg == '--wasm') {
        wasm = true;
      } else if (arg == '--no-pub') {
        noPub = true;
      } else if (arg == '--skip-build') {
        skipBuild = true;
      }
    }

    return _BuildOptions(
      siteUrl: normalizeSiteUrl(siteUrl),
      baseHref: normalizeBaseHref(baseHref),
      contactEndpoint: contactEndpoint,
      contactEmail: contactEmail,
      whatsappNumber: whatsappNumber,
      cvUrl: cvUrl,
      defaultLocale: defaultLocale,
      wasm: wasm,
      noPub: noPub,
      skipBuild: skipBuild,
      outputDir: outputDir,
    );
  }

  final String? siteUrl;
  final String? baseHref;
  final String? contactEndpoint;
  final String? contactEmail;
  final String? whatsappNumber;
  final String? cvUrl;
  final String? defaultLocale;
  final bool wasm;
  final bool noPub;
  final bool skipBuild;
  final String outputDir;

  List<String> toDartDefines() {
    final defines = <String>[];
    if (baseHref != null) {
      // The router registers its routes under this prefix and expands
      // in-app locations with it (see app_base_path.dart).
      final basePath = baseHref!.length > 1 && baseHref!.endsWith('/')
          ? baseHref!.substring(0, baseHref!.length - 1)
          : baseHref!;
      defines.add('--dart-define=APP_BASE_PATH=$basePath');
    }
    if (siteUrl != null) defines.add('--dart-define=SITE_URL=$siteUrl');
    if (contactEndpoint != null && contactEndpoint!.isNotEmpty) {
      defines.add('--dart-define=CONTACT_ENDPOINT_URL=$contactEndpoint');
    }
    if (contactEmail != null) {
      defines.add('--dart-define=CONTACT_EMAIL=$contactEmail');
    }
    if (whatsappNumber != null && whatsappNumber!.isNotEmpty) {
      defines.add('--dart-define=WHATSAPP_NUMBER=$whatsappNumber');
    }
    if (cvUrl != null && cvUrl!.isNotEmpty) {
      defines.add('--dart-define=CV_URL=$cvUrl');
    }
    if (defaultLocale != null && defaultLocale!.isNotEmpty) {
      defines.add('--dart-define=DEFAULT_LOCALE=$defaultLocale');
    }
    return defines;
  }
}
