import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';

void main() {
  test(
    'Default config hides unset optional channels and exposes public defaults',
    () {
      final config = SiteConfig.fromRaw();

      expect(config.siteUrl, isNull);
      expect(config.contactEndpointUrl, isNull);
      expect(config.isContactFormEnabled, isFalse);
      expect(config.whatsappNumber, SiteConfig.defaultWhatsappNumber);
      expect(config.whatsappDisplayNumber, '+201114475758');
      expect(config.whatsappUri?.toString(), 'https://wa.me/201114475758');
      expect(config.cvUrl, isNull);
      expect(config.analyticsEndpointUrl, isNull);
      expect(config.isAnalyticsEnabled, isFalse);
      expect(config.contactEmail, SiteConfig.defaultContactEmail);
      expect(config.linkedinUrl?.toString(), SiteConfig.defaultLinkedinUrl);
      expect(config.githubUrl?.toString(), SiteConfig.defaultGithubUrl);
      expect(config.googlePlayUrl?.toString(), SiteConfig.defaultGooglePlayUrl);
    },
  );

  test('Empty strings hide default public channels cleanly', () {
    final config = SiteConfig.fromRaw(
      contactEmail: '',
      whatsappNumber: '',
      linkedinUrl: '   ',
      githubUrl: '',
      googlePlayUrl: '',
    );

    expect(config.contactEmail, isNull);
    expect(config.emailUri, isNull);
    expect(config.whatsappNumber, isNull);
    expect(config.whatsappDisplayNumber, isNull);
    expect(config.whatsappUri, isNull);
    expect(config.linkedinUrl, isNull);
    expect(config.githubUrl, isNull);
    expect(config.googlePlayUrl, isNull);
  });

  test(
    'Valid HTTPS URLs, email, and WhatsApp digits populate derived URIs',
    () {
      final config = SiteConfig.fromRaw(
        siteUrl: 'https://sayedsaad.dev/',
        contactEndpointUrl: 'https://api.sayedsaad.dev/contact',
        whatsappNumber: '201001234567',
        cvUrl: 'https://sayedsaad.dev/cv.pdf',
        analyticsEndpointUrl: 'https://events.sayedsaad.dev/collect',
        defaultLocale: 'ar',
      );

      expect(config.isContactFormEnabled, isTrue);
      expect(config.isAnalyticsEnabled, isTrue);
      expect(
        config.analyticsEndpointUrl.toString(),
        'https://events.sayedsaad.dev/collect',
      );
      expect(config.whatsappUri.toString(), 'https://wa.me/201001234567');
      expect(
        config.canonicalUriForPath('/work/talia-quran').toString(),
        'https://sayedsaad.dev/work/talia-quran',
      );
      expect(config.defaultLocale, DefaultLocalePreference.ar);
    },
  );

  test('Invalid config values fail assertions in debug mode', () {
    final invalidInputs = <void Function()>[
      () => SiteConfig.parseHttpsUri(
        'http://insecure.example',
        fieldName: 'SITE_URL',
      ),
      () => SiteConfig.parseHttpsUri('not a url', fieldName: 'SITE_URL'),
      () => SiteConfig.parseEmail('invalid-email', fieldName: 'CONTACT_EMAIL'),
      () => SiteConfig.parseDigitsOnly(
        '+20-100-123',
        fieldName: 'WHATSAPP_NUMBER',
      ),
      () => DefaultLocalePreference.parse('fr'),
    ];

    for (final call in invalidInputs) {
      expect(call, throwsAssertionError);
    }
  });
}
