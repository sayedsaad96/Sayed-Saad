import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/theme.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/localization/locale_controller.dart';
import 'package:sayed_saad_portfolio/core/localization/portfolio_localization_delegates.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';

/// Hosts one motion sample the way the app does: themed, localised, inside a
/// scroll view, under the ambient scope the shell always provides.
Widget _host(Widget child, {bool reduced = false, bool ambient = false}) {
  return MediaQuery(
    data: MediaQueryData(
      size: const Size(1200, 900),
      disableAnimations: reduced,
    ),
    child: AmbientMotionScope(
      enabled: ambient,
      child: MaterialApp(
        locale: enLocale,
        supportedLocales: supportedPortfolioLocales,
        localizationsDelegates: portfolioLocalizationsDelegates,
        theme: buildPortfolioTheme(enLocale),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                key: const Key('stage'),
                width: 600,
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Every continuous animation in the motion system on one page.
Widget _ambientSet() {
  return const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AuroraBackdrop(
        child: SizedBox(width: 400, height: 200, child: Text('aurora')),
      ),
      PulsingBeacon(color: Palette.nileLight),
      SizedBox(height: 40, child: GrainOverlay()),
      SizedBox(width: 400, child: Marquee(children: [Text('ticker')])),
      InteractiveDeviceFrame(child: SizedBox(width: 120, height: 200)),
      Parallax(child: Text('parallax')),
      DrawnLine(),
    ],
  );
}

bool _isIdentity(Transform transform) {
  return listEquals(transform.transform.storage, Matrix4.identity().storage);
}

Finder _stageTransforms() {
  return find.descendant(
    of: find.byKey(const Key('stage')),
    matching: find.byType(Transform),
  );
}

void main() {
  testWidgets('Ambient loops settle when the shell disables ambient motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(_ambientSet(), ambient: false));
    await tester.pumpAndSettle();

    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('Ambient loops run while allowed and stop under reduced motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(_ambientSet(), ambient: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.binding.transientCallbackCount, greaterThan(0));

    // The same tree under a reduced-motion setting: every loop must stop.
    await tester.pumpWidget(_host(_ambientSet(), reduced: true, ambient: true));
    await tester.pumpAndSettle();

    expect(tester.binding.transientCallbackCount, 0);
    for (final element in _stageTransforms().evaluate()) {
      expect(_isIdentity(element.widget as Transform), isTrue);
    }
  });

  testWidgets(
    'Hover and press motion respond when allowed and stay inert when reduced',
    (WidgetTester tester) async {
      const target = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InteractiveCardSurface(
            child: Magnetic(
              child: PressScale(
                child: SizedBox(
                  width: 200,
                  height: 80,
                  child: Center(child: Text('magnetic')),
                ),
              ),
            ),
          ),
        ],
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);

      // Allowed: hovering pulls the target and pressing it scales it down.
      // Pointer position changes are read after a frame, so each gesture is
      // followed by a frame before its animation is given time to run.
      await tester.pumpWidget(_host(target));
      await tester.pumpAndSettle();
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('magnetic')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        _stageTransforms().evaluate().any(
          (e) => !_isIdentity(e.widget as Transform),
        ),
        isTrue,
        reason: 'hovering a magnetic card should move or lift it',
      );

      await gesture.down(tester.getCenter(find.text('magnetic')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await gesture.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Reduced: the same gestures change nothing.
      await tester.pumpWidget(_host(target, reduced: true));
      await tester.pumpAndSettle();
      await gesture.moveTo(tester.getCenter(find.text('magnetic')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await gesture.down(tester.getCenter(find.text('magnetic')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final transforms = _stageTransforms().evaluate();
      for (final element in transforms) {
        expect(_isIdentity(element.widget as Transform), isTrue);
      }
      expect(transforms, isNotEmpty);

      await gesture.up();
    },
  );

  testWidgets(
    'One-shot reveals settle, shed their wrappers and leave nothing running',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              HeroReveal(child: Text('hero')),
              MaskedLineReveal(child: Text('masked')),
              ScrollReveal(index: 2, child: Text('scroll')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('hero'), findsOneWidget);
      expect(find.text('masked'), findsOneWidget);
      expect(find.text('scroll'), findsOneWidget);
      expect(_stageTransforms(), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('stage')),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'Cairo clock reads the shell scope and starts no timer when frozen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          ClockOverrideScope(
            now: DateTime.utc(2026, 12, 4, 15, 30),
            child: const CairoClock(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cairo is two hours ahead of UTC in December.
      expect(find.textContaining('17:30'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );
}
