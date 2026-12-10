import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preference for initial site locale when no saved preference exists.
enum DefaultLocalePreference {
  auto,
  en,
  ar;

  static DefaultLocalePreference parse(String raw) {
    final normalized = raw.trim().toLowerCase();
    switch (normalized) {
      case '':
      case 'auto':
        return DefaultLocalePreference.auto;
      case 'en':
        return DefaultLocalePreference.en;
      case 'ar':
        return DefaultLocalePreference.ar;
      default:
        assert(
          false,
          'Invalid DEFAULT_LOCALE "$raw". Expected "auto", "en", or "ar".',
        );
        return DefaultLocalePreference.auto;
    }
  }
}

/// Compile-time site configuration sourced from `--dart-define` values.
///
/// No secrets live here because defines are bundled into the web output.
/// Invalid non-empty values fail fast via assertions in debug mode and disable
/// the corresponding feature in release mode.
@immutable
class SiteConfig {
  const SiteConfig({
    required this.siteUrl,
    required this.contactEndpointUrl,
    required this.contactEmail,
    required this.whatsappNumber,
    required this.linkedinUrl,
    required this.githubUrl,
    required this.googlePlayUrl,
    required this.cvUrl,
    required this.analyticsEndpointUrl,
    required this.defaultLocale,
  });

  factory SiteConfig.fromEnvironment() {
    const email = String.fromEnvironment(
      'CONTACT_EMAIL',
      defaultValue: defaultContactEmail,
    );
    const endpoint = String.fromEnvironment('CONTACT_ENDPOINT_URL');

    return SiteConfig.fromRaw(
      siteUrl: const String.fromEnvironment('SITE_URL'),
      // The site ships as static files, so the default delivery route is
      // FormSubmit's AJAX relay for the public contact address. An explicit
      // endpoint replaces it; an empty CONTACT_EMAIL disables both the
      // address and the fallback endpoint.
      contactEndpointUrl: endpoint.trim().isEmpty
          ? (formSubmitEndpointFor(email)?.toString() ?? '')
          : endpoint,
      contactEmail: email,
      whatsappNumber: const String.fromEnvironment(
        'WHATSAPP_NUMBER',
        defaultValue: defaultWhatsappNumber,
      ),
      linkedinUrl: const String.fromEnvironment(
        'LINKEDIN_URL',
        defaultValue: defaultLinkedinUrl,
      ),
      githubUrl: const String.fromEnvironment(
        'GITHUB_URL',
        defaultValue: defaultGithubUrl,
      ),
      googlePlayUrl: const String.fromEnvironment(
        'GOOGLE_PLAY_URL',
        defaultValue: defaultGooglePlayUrl,
      ),
      cvUrl: const String.fromEnvironment('CV_URL'),
      analyticsEndpointUrl: const String.fromEnvironment(
        'ANALYTICS_ENDPOINT_URL',
      ),
      defaultLocale: const String.fromEnvironment(
        'DEFAULT_LOCALE',
        defaultValue: 'auto',
      ),
    );
  }

  /// FormSubmit relays a JSON `POST` to [email] and works from a static page
  /// with CORS, so it is the no-server default. The first submission triggers
  /// an activation email to that inbox; the endpoint must be activated once
  /// before messages are delivered.
  @visibleForTesting
  static Uri? formSubmitEndpointFor(String email) {
    final parsed = parseEmail(email, fieldName: 'CONTACT_EMAIL');
    return parsed == null
        ? null
        : Uri.parse('https://formsubmit.co/ajax/$parsed');
  }

  factory SiteConfig.fromRaw({
    String siteUrl = '',
    String contactEndpointUrl = '',
    String contactEmail = defaultContactEmail,
    String whatsappNumber = defaultWhatsappNumber,
    String linkedinUrl = defaultLinkedinUrl,
    String githubUrl = defaultGithubUrl,
    String googlePlayUrl = defaultGooglePlayUrl,
    String cvUrl = '',
    String analyticsEndpointUrl = '',
    String defaultLocale = 'auto',
  }) {
    return SiteConfig(
      siteUrl: parseHttpsUri(siteUrl, fieldName: 'SITE_URL'),
      contactEndpointUrl: parseHttpsUri(
        contactEndpointUrl,
        fieldName: 'CONTACT_ENDPOINT_URL',
      ),
      contactEmail: parseEmail(contactEmail, fieldName: 'CONTACT_EMAIL'),
      whatsappNumber: parseDigitsOnly(
        whatsappNumber,
        fieldName: 'WHATSAPP_NUMBER',
      ),
      linkedinUrl: parseHttpsUri(linkedinUrl, fieldName: 'LINKEDIN_URL'),
      githubUrl: parseHttpsUri(githubUrl, fieldName: 'GITHUB_URL'),
      googlePlayUrl: parseHttpsUri(googlePlayUrl, fieldName: 'GOOGLE_PLAY_URL'),
      cvUrl: parseHttpsUri(cvUrl, fieldName: 'CV_URL'),
      analyticsEndpointUrl: parseHttpsUri(
        analyticsEndpointUrl,
        fieldName: 'ANALYTICS_ENDPOINT_URL',
      ),
      defaultLocale: DefaultLocalePreference.parse(defaultLocale),
    );
  }

  static const String defaultContactEmail = 'sayedsaad.dev@gmail.com';
  static const String defaultWhatsappNumber = '201114475758';
  static const String defaultLinkedinUrl =
      'https://linkedin.com/in/sayed-saad-173642365';
  static const String defaultGithubUrl = 'https://github.com/sayedsaad96/';
  static const String defaultGooglePlayUrl =
      'https://play.google.com/store/apps/developer?id=El-Sayed+Saad';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _digitsPattern = RegExp(r'^\d{7,15}$');

  final Uri? siteUrl;
  final Uri? contactEndpointUrl;
  final String? contactEmail;
  final String? whatsappNumber;
  final Uri? linkedinUrl;
  final Uri? githubUrl;
  final Uri? googlePlayUrl;
  final Uri? cvUrl;

  /// Optional privacy-conscious event collector. Unset disables analytics
  /// entirely; the app never falls back to a third-party default.
  final Uri? analyticsEndpointUrl;

  final DefaultLocalePreference defaultLocale;

  bool get isContactFormEnabled => contactEndpointUrl != null;

  bool get isAnalyticsEnabled => analyticsEndpointUrl != null;

  Uri? get emailUri =>
      contactEmail == null ? null : Uri.parse('mailto:$contactEmail');

  String? get whatsappDisplayNumber =>
      whatsappNumber == null ? null : '+$whatsappNumber';

  Uri? get whatsappUri => whatsappNumber == null
      ? null
      : Uri.parse('https://wa.me/$whatsappNumber');

  /// Resolves a route path against [siteUrl] when configured.
  Uri? canonicalUriForPath(String path) {
    final base = siteUrl;
    if (base == null) return null;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return base.replace(
      path: cleanPath == '/' ? '' : cleanPath,
      query: null,
      fragment: null,
    );
  }

  @visibleForTesting
  static Uri? parseHttpsUri(String raw, {required String fieldName}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = Uri.tryParse(trimmed);
    final valid =
        parsed != null &&
        parsed.scheme.toLowerCase() == 'https' &&
        parsed.hasAuthority &&
        parsed.host.isNotEmpty;
    assert(valid, 'Invalid $fieldName "$raw": expected an https:// URL.');
    if (!valid) return null;
    return parsed;
  }

  @visibleForTesting
  static String? parseEmail(String raw, {required String fieldName}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final valid = _emailPattern.hasMatch(trimmed);
    assert(valid, 'Invalid $fieldName "$raw": expected an email address.');
    if (!valid) return null;
    return trimmed;
  }

  @visibleForTesting
  static String? parseDigitsOnly(String raw, {required String fieldName}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final valid = _digitsPattern.hasMatch(trimmed);
    assert(
      valid,
      'Invalid $fieldName "$raw": expected 7-15 digits with country code.',
    );
    if (!valid) return null;
    return trimmed;
  }
}

final siteConfigProvider = Provider<SiteConfig>((ref) {
  return SiteConfig.fromEnvironment();
});
