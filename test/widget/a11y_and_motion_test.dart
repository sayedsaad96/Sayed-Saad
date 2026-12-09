import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/app.dart';
import 'package:sayed_saad_portfolio/app/router/app_router.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/web/local_storage.dart';

/// The text decoration a rendered text span carries, if any.
TextDecoration? _decorationOf(RichText rich) {
  final decoration = rich.text.style?.decoration;
  return decoration == TextDecoration.none ? null : decoration;
}

void main() {
  testWidgets(
    'Skip link receives first Tab focus and compact menu closes on Escape',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageProvider.overrideWithValue(
              MemoryKeyValueStore(const <String, String>{
                'sayed_saad_portfolio_locale': 'en',
              }),
            ),
          ],
          child: SayedPortfolioApp(
            clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // First Tab lands on SkipLink
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Skip to main content'), findsOneWidget);

      // On phone widths the wordmark keeps its full name and the language
      // switch lives inside the compact menu instead of the header.
      expect(find.text('English'), findsNothing);

      // Open compact navigation overlay and dismiss via Escape
      final menuButton = find.byIcon(Icons.menu);
      expect(menuButton, findsOneWidget);
      await tester.tap(menuButton);
      await tester.pumpAndSettle();
      expect(find.text('All projects'), findsWidgets);
      expect(find.text('English'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu), findsOneWidget);
    },
  );

  testWidgets(
    'No text inherits the fallback style, including the chrome above the '
    'Navigator',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageProvider.overrideWithValue(
              MemoryKeyValueStore(const <String, String>{
                'sayed_saad_portfolio_locale': 'en',
              }),
            ),
          ],
          child: SayedPortfolioApp(
            clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The floating header is built above the Navigator, outside every
      // page's Material; text there must not pick up the app-wide fallback.
      List<String> decoratedTexts() => tester
          .widgetList<RichText>(find.byType(RichText))
          .where((rich) => _decorationOf(rich) != null)
          .map((rich) => rich.text.toPlainText())
          .toList();

      expect(find.text('Services'), findsWidgets);
      expect(decoratedTexts(), isEmpty);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('All projects'), findsWidgets);

      expect(decoratedTexts(), isEmpty);
    },
  );

  testWidgets(
    'HeroReveal and MaskedLineReveal render immediately at full opacity when animations are disabled',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                HeroReveal(child: Text('Immediate content')),
                MaskedLineReveal(child: Text('Immediate masked content')),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Immediate content'), findsOneWidget);
      expect(find.text('Immediate masked content'), findsOneWidget);
      expect(find.byType(Transform), findsNothing);
      expect(find.byType(Opacity), findsNothing);
    },
  );

  testWidgets(
    'ScrollReveal renders directly without motion wrappers when animations are disabled',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ScrollReveal(index: 2, child: Text('Direct scroll content')),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Direct scroll content'), findsOneWidget);
      expect(find.byType(Transform), findsNothing);
      expect(find.byType(Opacity), findsNothing);
    },
  );

  testWidgets(
    'About portrait exposes localized image semantics in English and Arabic',
    (WidgetTester tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final (lang, expectedLabel) in const <(String, String)>[
          ('en', 'Portrait of Sayed Saad'),
          ('ar', 'صورة شخصية لسيد سعد'),
        ]) {
          final router = createPortfolioRouter(
            initialLocation: '/#about',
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
              child: SayedPortfolioApp(router: router),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.bySemanticsLabel(expectedLabel), findsOneWidget);
        }
      } finally {
        semanticsHandle.dispose();
      }
    },
  );
}
