import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/app.dart';
import 'package:sayed_saad_portfolio/app/router/app_router.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/web/local_storage.dart';
import 'package:sayed_saad_portfolio/features/content/data/site_content.dart';

bool _isPortraitImage(Widget widget) {
  if (widget is! Image) return false;
  final provider = switch (widget.image) {
    final ResizeImage resized => resized.imageProvider,
    final ImageProvider raw => raw,
  };
  return provider is AssetImage && provider.assetName == profilePortraitAsset;
}

void main() {
  testWidgets(
    'Home renders without overflow in English LTR and Arabic RTL across 4 widths and 200% text scale',
    (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final variants =
          <(double width, double height, String lang, double scale)>[
            (390, 844, 'en', 1.0),
            (768, 1024, 'en', 1.0),
            (1024, 900, 'en', 1.0),
            (1440, 900, 'en', 1.0),
            (390, 844, 'ar', 1.0),
            (768, 1024, 'ar', 1.0),
            (1024, 900, 'ar', 1.0),
            (1440, 900, 'ar', 1.0),
            (390, 844, 'en', 2.0),
            (390, 844, 'ar', 2.0),
            (1440, 900, 'en', 2.0),
            (1440, 900, 'ar', 2.0),
          ];

      for (final (width, height, lang, scale) in variants) {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              localStorageProvider.overrideWithValue(
                MemoryKeyValueStore(<String, String>{
                  'sayed_saad_portfolio_locale': lang,
                }),
              ),
            ],
            child: MediaQuery(
              data: MediaQueryData(
                size: Size(width, height),
                textScaler: TextScaler.linear(scale),
              ),
              child: SayedPortfolioApp(
                clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final expectedHeadline = lang == 'ar'
            ? 'فكرتك. في أيدي عملائك. تُستخدم كلَّ يوم.'
            : "Your idea. In your customers' hands. Used every day.";
        expect(find.text(expectedHeadline), findsOneWidget);

        final direction = Directionality.of(
          tester.element(find.text(expectedHeadline)),
        );
        expect(direction, lang == 'ar' ? TextDirection.rtl : TextDirection.ltr);
        expect(find.byWidgetPredicate(_isPortraitImage), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Work index, case studies and 404 render without overflow in English and Arabic on phone and desktop',
    (WidgetTester tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const routes = <String>[
        '/work',
        '/work/talia-quran',
        '/work/annex-group',
        '/work/mini-business-os',
        '/no-such-page',
      ];
      final variants =
          <(double width, double height, String lang, double scale)>[
            (390, 844, 'en', 1.0),
            (390, 844, 'ar', 2.0),
            (1440, 900, 'en', 1.0),
            (1440, 900, 'ar', 2.0),
          ];

      for (final (width, height, lang, scale) in variants) {
        for (final route in routes) {
          final label = '$route at ${width}x$height $lang x$scale';
          tester.view.physicalSize = Size(width, height);
          tester.view.devicePixelRatio = 1.0;

          final router = createPortfolioRouter(
            initialLocation: route,
            clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
          );
          addTearDown(router.dispose);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                localStorageProvider.overrideWithValue(
                  MemoryKeyValueStore(<String, String>{
                    'sayed_saad_portfolio_locale': lang,
                  }),
                ),
              ],
              child: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, height),
                  textScaler: TextScaler.linear(scale),
                ),
                child: SayedPortfolioApp(router: router),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Sanity: a page actually rendered under the shell.
          expect(find.byType(Scaffold), findsWidgets, reason: label);
          expect(tester.takeException(), isNull, reason: label);
        }
      }
    },
  );
}
