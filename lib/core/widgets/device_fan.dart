import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

/// Builds the picture shown inside a phone screen at its final size.
typedef FanScreenBuilder = Widget Function(BuildContext context, Size screen);

/// A screenshot inside a slim dark bezel with a speaker slot, drawn at an
/// exact screen size so the picture is never cropped by surprise.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
    required this.child,
    this.semanticLabel,
  });

  /// Space between the screen and the outer edge of the bezel.
  static const double bezel = 7;

  /// Screen proportions shared by the store screenshots on the site.
  static const double aspectRatio = 600 / 1067;

  final double screenWidth;
  final double screenHeight;
  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final radius = (screenWidth * 0.13).clamp(12.0, Radii.xl);

    final screen = ClipRRect(
      borderRadius: BorderRadius.circular(radius - bezel),
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          // Faint diagonal studio glass glare across the upper-left corner.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                  stops: const <double>[0.0, 0.42],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      width: screenWidth + bezel * 2,
      height: screenHeight + bezel * 2,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.nileLight.withValues(alpha: 0.38),
            colors.lineStrong,
            colors.sand.withValues(alpha: 0.24),
          ],
          stops: const <double>[0.0, 0.48, 1.0],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x73020608),
            blurRadius: 28,
            offset: Offset(0, 16),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(bezel - 1.5),
        decoration: BoxDecoration(
          color: const Color(0xFF03080B),
          borderRadius: BorderRadius.circular(radius - 1.5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (semanticLabel case final label?)
              Semantics(
                image: true,
                label: label,
                excludeSemantics: true,
                child: screen,
              )
            else
              ExcludeSemantics(child: screen),
            // Sleek Dynamic Island / speaker capsule.
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: (screenWidth * 0.22).clamp(24.0, 52.0),
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xCC020608),
                    borderRadius: Radii.pill,
                    border: Border.all(
                      color: colors.line,
                      width: 0.6,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three phones fanned around a centre screen: the centre phone sets the
/// scale and the two wings sit behind it, tilted outward.
///
/// The fan fits the width it is given, so it works as a half-column on wide
/// layouts and as a centred showcase on narrow ones. A project with a single
/// side screenshot gets it on both wings (described to assistive technology
/// only once), so the fan always stays balanced.
class DeviceFan extends StatelessWidget {
  const DeviceFan({
    super.key,
    required this.center,
    this.start,
    this.end,
    this.centerLabel,
    this.startLabel,
    this.endLabel,
    this.wrap,
    this.maxCenterWidth = 250,
  });

  final FanScreenBuilder center;

  /// Wing screens; either may be left out.
  final FanScreenBuilder? start;
  final FanScreenBuilder? end;
  final String? centerLabel;
  final String? startLabel;
  final String? endLabel;

  /// Decorates each finished phone (0: start wing, 1: centre, 2: end wing),
  /// for example to stagger their entrances.
  final Widget Function(Widget phone, int index)? wrap;

  /// Width of the centre screen once the fan has more room than it needs.
  final double maxCenterWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.0;
        final centerWidth = math.min(maxCenterWidth, maxWidth / 1.84);
        final centerHeight = centerWidth / PhoneFrame.aspectRatio;
        final wingWidth = centerWidth * 0.8;
        final wingHeight = wingWidth / PhoneFrame.aspectRatio;

        // A lone wing is repeated on the other side, but only the side it
        // belongs to carries the description.
        final startScreen = start ?? end;
        final endScreen = end ?? start;
        final startWingLabel = start != null ? startLabel : null;
        final endWingLabel = end != null ? endLabel : null;

        // How far each wing reaches from the centre of the fan.
        final reach = centerWidth * 0.92;
        final wingOffset = reach - (wingWidth + PhoneFrame.bezel * 2) / 2;
        final Widget Function(Widget phone, int index) decorator =
            wrap ?? (phone, _) => phone;

        Widget wing(FanScreenBuilder screen, String? label, double tilt) {
          final phone = PhoneFrame(
            screenWidth: wingWidth,
            screenHeight: wingHeight,
            semanticLabel: label,
            child: screen(context, Size(wingWidth, wingHeight)),
          );
          return Transform.translate(
            offset: Offset(
              tilt.isNegative ? -wingOffset : wingOffset,
              centerHeight * 0.06,
            ),
            child: decorator(
              Transform.rotate(angle: tilt, child: phone),
              tilt.isNegative ? 0 : 2,
            ),
          );
        }

        return SizedBox(
          width: startScreen == null && endScreen == null
              ? centerWidth + PhoneFrame.bezel * 2
              : reach * 2,
          height: centerHeight + PhoneFrame.bezel * 2 + 24,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (startScreen case final screen?)
                wing(screen, startWingLabel, -0.17),
              if (endScreen case final screen?)
                wing(screen, endWingLabel, 0.17),
              decorator(
                PhoneFrame(
                  screenWidth: centerWidth,
                  screenHeight: centerHeight,
                  semanticLabel: centerLabel,
                  child: center(context, Size(centerWidth, centerHeight)),
                ),
                1,
              ),
            ],
          ),
        );
      },
    );
  }
}
