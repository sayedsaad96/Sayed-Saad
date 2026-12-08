import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/analytics/analytics.dart';
import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/web/document_meta.dart';
import 'package:sayed_saad_portfolio/core/web/local_storage.dart';

const Locale enLocale = Locale('en');
const Locale arLocale = Locale('ar');
const List<Locale> supportedPortfolioLocales = <Locale>[enLocale, arLocale];

const String _localeStorageKey = 'sayed_saad_portfolio_locale';

final localStorageProvider = Provider<KeyValueStore>((ref) {
  return createLocalStore();
});

final browserLanguageCodeProvider = Provider<String?>((ref) {
  return readBrowserLanguageCode();
});

Locale resolveInitialLocale({
  required KeyValueStore storage,
  required DefaultLocalePreference defaultPreference,
  required String? browserLanguageCode,
}) {
  final saved = storage.read(_localeStorageKey);
  if (saved == 'ar') return arLocale;
  if (saved == 'en') return enLocale;

  return switch (defaultPreference) {
    DefaultLocalePreference.ar => arLocale,
    DefaultLocalePreference.en => enLocale,
    DefaultLocalePreference.auto =>
      browserLanguageCode == 'ar' ? arLocale : enLocale,
  };
}

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final storage = ref.watch(localStorageProvider);
    final config = ref.watch(siteConfigProvider);
    final browserLanguageCode = ref.watch(browserLanguageCodeProvider);

    return resolveInitialLocale(
      storage: storage,
      defaultPreference: config.defaultLocale,
      browserLanguageCode: browserLanguageCode,
    );
  }

  void setLocale(Locale next) {
    final normalized = next.languageCode == 'ar' ? arLocale : enLocale;
    if (state == normalized) return;
    state = normalized;
    ref
        .read(localStorageProvider)
        .write(_localeStorageKey, normalized.languageCode);
    ref
        .read(analyticsProvider)
        .track(
          'language_change',
          locale: normalized.languageCode,
          properties: <String, Object?>{'language': normalized.languageCode},
        );
  }

  void toggle() {
    setLocale(state.languageCode == 'ar' ? enLocale : arLocale);
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
