import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/web/local_storage.dart';

void main() {
  test(
    'Initial locale honors saved choice first, then browser Arabic on auto',
    () {
      expect(
        resolveInitialLocale(
          storage: MemoryKeyValueStore(const <String, String>{
            'sayed_saad_portfolio_locale': 'ar',
          }),
          defaultPreference: DefaultLocalePreference.en,
          browserLanguageCode: 'en',
        ),
        arLocale,
      );

      expect(
        resolveInitialLocale(
          storage: MemoryKeyValueStore(),
          defaultPreference: DefaultLocalePreference.auto,
          browserLanguageCode: 'ar',
        ),
        arLocale,
      );

      expect(
        resolveInitialLocale(
          storage: MemoryKeyValueStore(),
          defaultPreference: DefaultLocalePreference.auto,
          browserLanguageCode: 'fr',
        ),
        enLocale,
      );

      expect(
        resolveInitialLocale(
          storage: MemoryKeyValueStore(),
          defaultPreference: DefaultLocalePreference.ar,
          browserLanguageCode: 'en',
        ),
        arLocale,
      );
    },
  );

  test(
    'LocaleController toggle updates state and persists across rebuilds',
    () {
      final store = MemoryKeyValueStore();
      final container = ProviderContainer(
        overrides: [
          localStorageProvider.overrideWithValue(store),
          browserLanguageCodeProvider.overrideWithValue('en'),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(localeControllerProvider), enLocale);
      container.read(localeControllerProvider.notifier).toggle();
      expect(container.read(localeControllerProvider), arLocale);
      expect(store.read('sayed_saad_portfolio_locale'), 'ar');
    },
  );
}
