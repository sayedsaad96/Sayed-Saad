import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Brand palette for "Cairo studio, bilingual by design".
///
/// The first block is the original studio palette. It stays the brand's own
/// (accent `nileLight`, warm `sand`, the forest family) and is kept under the
/// contrast test. The `night` block is the dark canvas every page is set on
/// since the Nile Noir redesign; UI code reads it through `PortfolioColors`.
abstract final class Palette {
  static const Color forest = Color(0xFF123A30);
  static const Color forestDeep = Color(0xFF0A241D);
  static const Color forestElevated = Color(0xFF164236);
  static const Color forestHairline = Color(0xFF28584B);
  static const Color forestMuted = Color(0xFFC7D3CE);

  static const Color limestone = Color(0xFFEFEEE8);
  static const Color limestoneCard = Color(0xFFF7F6F1);
  static const Color limestoneDeep = Color(0xFFE3E1D8);
  static const Color limestoneHairline = Color(0xFFCCC9BE);

  static const Color ink = Color(0xFF1B2420);
  static const Color inkMuted = Color(0xFF4A554F);

  static const Color nile = Color(0xFF0E6E74);
  static const Color nileLight = Color(0xFF5EEAD4);
  static const Color sand = Color(0xFFE8C58E);

  static const Color error = Color(0xFFA23B2A);
  static const Color success = Color(0xFF1F6B4A);
  static const Color errorOnForest = Color(0xFFFCA5A5);
  static const Color successOnForest = Color(0xFF6EE7B7);

  // Luminous Nile Atelier canvas: deep midnight obsidian-teal grounds, crisp
  // alabaster hairlines, and jewel-lit high-contrast inks.
  static const Color night = Color(0xFF071115);
  static const Color nightDeep = Color(0xFF040A0D);
  static const Color nightRaised = Color(0xFF0C1B21);
  static const Color surface = Color(0xFF11252D);
  static const Color surfaceHover = Color(0x1AE8F4F5);
  static const Color surfaceRaised = Color(0xFF17323C);
  static const Color line = Color(0x1AE8F4F5);
  static const Color lineStrong = Color(0x36E8F4F5);
  static const Color textPrimary = Color(0xFFF7F8F5);
  static const Color textSecondary = Color(0xFFC5D5DA);
  static const Color textMuted = Color(0xFF92AAB3);
  static const Color sandBright = Color(0xFFF5D9A8);

  // Curated jewel-toned dark atmospheric stage tints tuned to each project's real screens.
  static const Color stageEmerald = Color(0xFF071E1C);
  static const Color stageSlate = Color(0xFF091928);
  static const Color stageSage = Color(0xFF0B1F1B);
  static const Color stageIndigo = Color(0xFF12152C);

  /// Translucent architectural glass fills for elevated plates and cards.
  static const Color cardBase = Color(0xB80C1B21);
  static const Color cardHover = Color(0xDE132932);
}

/// Semantic color extension exposed through `Theme.of(context)`.
@immutable
class PortfolioColors extends ThemeExtension<PortfolioColors> {
  const PortfolioColors({
    required this.forest,
    required this.forestDeep,
    required this.forestElevated,
    required this.forestHairline,
    required this.forestInk,
    required this.forestMuted,
    required this.limestone,
    required this.limestoneCard,
    required this.limestoneDeep,
    required this.limestoneHairline,
    required this.ink,
    required this.inkMuted,
    required this.nile,
    required this.nileLight,
    required this.sand,
    required this.error,
    required this.success,
    required this.errorOnForest,
    required this.successOnForest,
    this.night = Palette.night,
    this.nightDeep = Palette.nightDeep,
    this.nightRaised = Palette.nightRaised,
    this.surface = Palette.surface,
    this.surfaceHover = Palette.surfaceRaised,
    this.line = Palette.line,
    this.lineStrong = Palette.lineStrong,
    this.textPrimary = Palette.textPrimary,
    this.textSecondary = Palette.textSecondary,
    this.textMuted = Palette.textMuted,
  });

  const PortfolioColors.standard()
    : this(
        forest: Palette.forest,
        forestDeep: Palette.forestDeep,
        forestElevated: Palette.forestElevated,
        forestHairline: Palette.forestHairline,
        forestInk: Palette.limestone,
        forestMuted: Palette.forestMuted,
        limestone: Palette.limestone,
        limestoneCard: Palette.limestoneCard,
        limestoneDeep: Palette.limestoneDeep,
        limestoneHairline: Palette.limestoneHairline,
        ink: Palette.ink,
        inkMuted: Palette.inkMuted,
        nile: Palette.nile,
        nileLight: Palette.nileLight,
        sand: Palette.sand,
        error: Palette.error,
        success: Palette.success,
        errorOnForest: Palette.errorOnForest,
        successOnForest: Palette.successOnForest,
      );

  final Color forest;
  final Color forestDeep;
  final Color forestElevated;
  final Color forestHairline;
  final Color forestInk;
  final Color forestMuted;
  final Color limestone;
  final Color limestoneCard;
  final Color limestoneDeep;
  final Color limestoneHairline;
  final Color ink;
  final Color inkMuted;
  final Color nile;
  final Color nileLight;
  final Color sand;
  final Color error;
  final Color success;
  final Color errorOnForest;
  final Color successOnForest;

  /// Nile Noir canvas: page grounds, card fills, hairlines and text inks.
  final Color night;
  final Color nightDeep;
  final Color nightRaised;
  final Color surface;
  final Color surfaceHover;
  final Color line;
  final Color lineStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  static PortfolioColors of(BuildContext context) {
    return Theme.of(context).extension<PortfolioColors>() ??
        const PortfolioColors.standard();
  }

  @override
  PortfolioColors copyWith({
    Color? forest,
    Color? forestDeep,
    Color? forestElevated,
    Color? forestHairline,
    Color? forestInk,
    Color? forestMuted,
    Color? limestone,
    Color? limestoneCard,
    Color? limestoneDeep,
    Color? limestoneHairline,
    Color? ink,
    Color? inkMuted,
    Color? nile,
    Color? nileLight,
    Color? sand,
    Color? error,
    Color? success,
    Color? errorOnForest,
    Color? successOnForest,
    Color? night,
    Color? nightDeep,
    Color? nightRaised,
    Color? surface,
    Color? surfaceHover,
    Color? line,
    Color? lineStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return PortfolioColors(
      forest: forest ?? this.forest,
      forestDeep: forestDeep ?? this.forestDeep,
      forestElevated: forestElevated ?? this.forestElevated,
      forestHairline: forestHairline ?? this.forestHairline,
      forestInk: forestInk ?? this.forestInk,
      forestMuted: forestMuted ?? this.forestMuted,
      limestone: limestone ?? this.limestone,
      limestoneCard: limestoneCard ?? this.limestoneCard,
      limestoneDeep: limestoneDeep ?? this.limestoneDeep,
      limestoneHairline: limestoneHairline ?? this.limestoneHairline,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      nile: nile ?? this.nile,
      nileLight: nileLight ?? this.nileLight,
      sand: sand ?? this.sand,
      error: error ?? this.error,
      success: success ?? this.success,
      errorOnForest: errorOnForest ?? this.errorOnForest,
      successOnForest: successOnForest ?? this.successOnForest,
      night: night ?? this.night,
      nightDeep: nightDeep ?? this.nightDeep,
      nightRaised: nightRaised ?? this.nightRaised,
      surface: surface ?? this.surface,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  PortfolioColors lerp(ThemeExtension<PortfolioColors>? other, double t) {
    if (other is! PortfolioColors) return this;
    return PortfolioColors(
      forest: Color.lerp(forest, other.forest, t)!,
      forestDeep: Color.lerp(forestDeep, other.forestDeep, t)!,
      forestElevated: Color.lerp(forestElevated, other.forestElevated, t)!,
      forestHairline: Color.lerp(forestHairline, other.forestHairline, t)!,
      forestInk: Color.lerp(forestInk, other.forestInk, t)!,
      forestMuted: Color.lerp(forestMuted, other.forestMuted, t)!,
      limestone: Color.lerp(limestone, other.limestone, t)!,
      limestoneCard: Color.lerp(limestoneCard, other.limestoneCard, t)!,
      limestoneDeep: Color.lerp(limestoneDeep, other.limestoneDeep, t)!,
      limestoneHairline: Color.lerp(
        limestoneHairline,
        other.limestoneHairline,
        t,
      )!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      nile: Color.lerp(nile, other.nile, t)!,
      nileLight: Color.lerp(nileLight, other.nileLight, t)!,
      sand: Color.lerp(sand, other.sand, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      errorOnForest: Color.lerp(errorOnForest, other.errorOnForest, t)!,
      successOnForest: Color.lerp(successOnForest, other.successOnForest, t)!,
      night: Color.lerp(night, other.night, t)!,
      nightDeep: Color.lerp(nightDeep, other.nightDeep, t)!,
      nightRaised: Color.lerp(nightRaised, other.nightRaised, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

/// Editorial spacing scale.
abstract final class Spacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Radii scale: crisp architectural geometry — tight on controls and plates,
/// reserved softness on panels.
abstract final class Radii {
  /// Largest corner radius, as a number, for callers that compute one.
  static const double xl = 18;

  /// Larger than any control, so it reads as a full pill.
  static const double full = 999;

  static const double _subtle = 4;
  static const double _control = 10;
  static const double _card = 12;

  static const BorderRadius subtle = BorderRadius.all(Radius.circular(_subtle));
  static const BorderRadius control = BorderRadius.all(
    Radius.circular(_control),
  );
  static const BorderRadius card = BorderRadius.all(Radius.circular(_card));
  static const BorderRadius panel = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(full));
}

/// Hue-tinted obsidian elevation for the dark canvas: deep midnight shadows
/// paired with luminous Nile mint and warm champagne gold hover halos.
abstract final class PortfolioShadows {
  static const Color _obsidianShadow = Color(0xFF020608);

  static List<BoxShadow> card(PortfolioColors colors, {bool hovered = false}) {
    return [
      BoxShadow(
        color: _obsidianShadow.withValues(alpha: hovered ? 0.62 : 0.44),
        blurRadius: hovered ? 38 : 24,
        offset: Offset(0, hovered ? 18 : 10),
        spreadRadius: -6,
      ),
      if (hovered) ...[
        BoxShadow(
          color: colors.nileLight.withValues(alpha: 0.14),
          blurRadius: 34,
          spreadRadius: -10,
        ),
        BoxShadow(
          color: colors.sand.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 6),
          spreadRadius: -8,
        ),
      ],
    ];
  }

  static List<BoxShadow> device(PortfolioColors colors) {
    return [
      BoxShadow(
        color: colors.nileLight.withValues(alpha: 0.22),
        blurRadius: 76,
        spreadRadius: -12,
      ),
      BoxShadow(
        color: colors.sand.withValues(alpha: 0.10),
        blurRadius: 56,
        offset: const Offset(0, -8),
        spreadRadius: -14,
      ),
      BoxShadow(
        color: _obsidianShadow.withValues(alpha: 0.68),
        blurRadius: 48,
        offset: const Offset(0, 28),
        spreadRadius: -10,
      ),
    ];
  }

  static List<BoxShadow> floating(PortfolioColors colors) {
    return [
      BoxShadow(
        color: _obsidianShadow.withValues(alpha: 0.56),
        blurRadius: 32,
        offset: const Offset(0, 14),
        spreadRadius: -8,
      ),
      BoxShadow(
        color: colors.nileLight.withValues(alpha: 0.07),
        blurRadius: 24,
        spreadRadius: -8,
      ),
    ];
  }
}

/// Adaptive width classes derived strictly from `LayoutBuilder` constraints.
enum LayoutTier {
  compact,
  medium,
  expanded;

  static LayoutTier fromWidth(double width) {
    if (width < LayoutTokens.mediumBreakpoint) return LayoutTier.compact;
    if (width < LayoutTokens.expandedBreakpoint) return LayoutTier.medium;
    return LayoutTier.expanded;
  }

  double get gutter => switch (this) {
    LayoutTier.compact => 24,
    LayoutTier.medium => 40,
    LayoutTier.expanded => 64,
  };

  double get bandVerticalPadding => switch (this) {
    LayoutTier.compact => 64,
    LayoutTier.medium => 80,
    LayoutTier.expanded => 112,
  };
}

abstract final class LayoutTokens {
  static const double maxContentWidth = 1280;
  static const double maxProseWidth = 640;
  static const double mediumBreakpoint = 700;
  static const double expandedBreakpoint = 1100;
  static const double minTouchTarget = 44;

  /// Vertical space pages reserve under the floating header.
  static const double headerHeight = 96;
}

/// Motion scale: how long, how eased, how staggered.
abstract final class MotionTokens {
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration enter = Duration(milliseconds: 440);
  static const Duration cinematic = Duration(milliseconds: 680);
  static const Duration page = Duration(milliseconds: 400);
  static const Duration exit = Duration(milliseconds: 200);
  static const Duration draw = Duration(milliseconds: 850);

  /// Expo-out deceleration: fast, confident launch with a weightless settle.
  static const Curve decelerate = Cubic(0.16, 1, 0.3, 1);

  /// Slow start, crisp finish: exits and departures.
  static const Curve accelerate = Cubic(0.7, 0, 0.84, 0);

  /// Gentle overshoot for timeline nodes and focal accents.
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1);

  static const Curve easeOut = Cubic(0.22, 1, 0.36, 1);

  /// Physics spring constants for magnetic controls and pointer tilt.
  static const SpringDescription springGentle = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 26,
  );
  static const SpringDescription springSnappy = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 30,
  );

  /// Delay between neighbours entering together.
  static const Duration staggerGrid = Duration(milliseconds: 50);
  static const int maxStaggerIndex = 8;
}

/// WCAG 2.1 luminance and contrast ratio calculator for token tests.
abstract final class ContrastMath {
  static double relativeLuminance(Color color) {
    double linearize(double channel) {
      return channel <= 0.03928
          ? channel / 12.92
          : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = linearize(color.r);
    final g = linearize(color.g);
    final b = linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  static double contrastRatio(Color foreground, Color background) {
    final l1 = relativeLuminance(foreground);
    final l2 = relativeLuminance(background);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }
}
