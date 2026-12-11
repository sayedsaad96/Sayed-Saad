import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/app/app.dart';
import 'package:sayed_saad_portfolio/app/router/app_base_path.dart';
import 'package:sayed_saad_portfolio/app/router/app_router.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/web/local_storage.dart';
import 'package:sayed_saad_portfolio/features/contact/application/contact_controller.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

void main() {
  testWidgets('Mobile visitor can open the featured work and contact from it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = createPortfolioRouter(
      initialLocation: '/',
      clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(
            MemoryKeyValueStore(const <String, String>{
              'sayed_saad_portfolio_locale': 'en',
            }),
          ),
        ],
        child: SayedPortfolioApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('See how I built Talia Quran'));
    await tester.pumpAndSettle();
    expect(find.text('What shipped'), findsOneWidget);

    final secondScreen = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label ==
              'Screen 2: Custom memorization plan builder',
    );
    await tester.ensureVisible(secondScreen);
    await tester.pumpAndSettle();
    await tester.tap(secondScreen);
    await tester.pumpAndSettle();
    expect(tester.widget<Semantics>(secondScreen).properties.selected, isTrue);

    final contact = find.text('Discuss a similar project').first;
    await tester.ensureVisible(contact);
    await tester.pumpAndSettle();
    await tester.tap(contact);
    await tester.pumpAndSettle();
    expect(
      find.text("Let's discuss your product.").hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets(
    'Service action pre-selects project type and scrolls to contact section',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer(
        overrides: [
          localStorageProvider.overrideWithValue(
            MemoryKeyValueStore(const <String, String>{
              'sayed_saad_portfolio_locale': 'en',
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: SayedPortfolioApp(
            clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final businessAction = find.text('Start with this').last;
      await tester.ensureVisible(businessAction);
      await tester.pumpAndSettle();
      await tester.tap(businessAction);
      await tester.pumpAndSettle();

      expect(container.read(contactDraftProvider), InquiryProjectType.business);
      final contactTop = tester
          .getTopLeft(find.text("Let's discuss your product."))
          .dy;
      expect(contactTop, lessThan(900));
    },
  );

  testWidgets('Fragment initial location lands on the requested section', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = createPortfolioRouter(
      initialLocation: '/#contact',
      clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(
            MemoryKeyValueStore(const <String, String>{
              'sayed_saad_portfolio_locale': 'en',
            }),
          ),
        ],
        child: SayedPortfolioApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final contactTop = tester
        .getTopLeft(find.text("Let's discuss your product."))
        .dy;
    expect(contactTop, greaterThan(0));
    expect(contactTop, lessThan(600));
  });

  testWidgets(
    'Work index, known case study, unknown slug, and 404 routes render properly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final workRouter = createPortfolioRouter(
        initialLocation: '/work',
        clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
      );
      addTearDown(workRouter.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageProvider.overrideWithValue(
              MemoryKeyValueStore(const <String, String>{
                'sayed_saad_portfolio_locale': 'en',
              }),
            ),
          ],
          child: SayedPortfolioApp(router: workRouter),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Published on Google Play'), findsOneWidget);
      expect(find.text('Talia Quran'), findsWidgets);
      expect(find.text('Mini Business OS'), findsWidgets);

      workRouter.go('/work/talia-quran');
      await tester.pumpAndSettle();
      expect(find.text('What it does'), findsOneWidget);
      expect(find.text('How it is built'), findsOneWidget);
      expect(find.textContaining('Next project:'), findsOneWidget);

      workRouter.go('/work/non-existent-project');
      await tester.pumpAndSettle();
      expect(find.text('This page could not be found.'), findsOneWidget);

      workRouter.go('/totally-missing-route');
      await tester.pumpAndSettle();
      expect(find.text('404'), findsOneWidget);
      expect(find.text('Back to home'), findsOneWidget);
    },
  );

  testWidgets('Subpath base prefix serves home, work, and case studies', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = createPortfolioRouter(
      initialLocation: initialLocationFrom(
        Uri.parse('https://sayedsaad96.github.io/Sayed-Saad/'),
        basePath: '/Sayed-Saad',
      ),
      basePath: '/Sayed-Saad',
      clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(
            MemoryKeyValueStore(const <String, String>{
              'sayed_saad_portfolio_locale': 'en',
            }),
          ),
        ],
        child: SayedPortfolioApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Let's discuss your product."), findsWidgets);
    expect(find.text('404'), findsNothing);

    router.pushApp('/work');
    await tester.pumpAndSettle();
    expect(find.text('Published on Google Play'), findsOneWidget);

    router.goApp('/work/talia-quran');
    await tester.pumpAndSettle();
    expect(find.text('What it does'), findsOneWidget);

    router.goApp('/');
    await tester.pumpAndSettle();
    expect(find.text('404'), findsNothing);
  });

  testWidgets('Compact menu rows accept taps beyond the label text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = createPortfolioRouter(
      initialLocation: '/',
      clockOverride: DateTime.utc(2026, 12, 4, 15, 30),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(
            MemoryKeyValueStore(const <String, String>{
              'sayed_saad_portfolio_locale': 'en',
            }),
          ),
        ],
        child: SayedPortfolioApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final expertiseLabel = find.text('Expertise');
    expect(expertiseLabel, findsOneWidget);
    final rowCenterY = tester.getCenter(expertiseLabel).dy;
    // Tap the trailing empty half of the row, well away from the text link.
    await tester.tapAt(Offset(360, rowCenterY));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.fragment,
      'expertise',
    );
    final expertiseTop = tester
        .getTopLeft(find.text('Capabilities proven in shipped code.'))
        .dy;
    expect(expertiseTop, lessThan(844));
  });
}
