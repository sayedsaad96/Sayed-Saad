import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';

abstract final class PortfolioFonts {
  static const String displayLatin = 'BricolageGrotesque';
  static const String bodyLatin = 'InstrumentSans';
  static const String arabic = 'Alexandria';

  static const List<String> latinDisplayFallback = <String>[arabic, bodyLatin];
  static const List<String> latinBodyFallback = <String>[arabic, displayLatin];
  static const List<String> arabicFallback = <String>[bodyLatin, displayLatin];
}

/// Display scale (`96 / 60 / 40`) over the editorial text scale
/// (`24 / 20 / 18 / 16 / 14 / 12`), adapted for bilingual Latin + Arabic.
///
/// Display sizes follow the user's text scale up to [_displayScaleCap] so a
/// 200% setting never pushes an oversized headline out of its column; body
/// sizes scale in full.
@immutable
class PortfolioTypography {
  const PortfolioTypography._({
    required this.isArabic,
    required this.displayFactor,
    required this.displayXl,
    required this.displayLg,
    required this.displayMd,
    required this.heading24,
    required this.lead20,
    required this.body18,
    required this.body16,
    required this.label14,
    required this.label12,
  });

  factory PortfolioTypography.of(BuildContext context) {
    return PortfolioTypography.forLocale(
      Localizations.localeOf(context),
      textScale: MediaQuery.textScalerOf(context).scale(100) / 100,
    );
  }

  factory PortfolioTypography.forLocale(Locale locale, {double textScale = 1}) {
    final isArabic = locale.languageCode == 'ar';
    final displayFamily = isArabic
        ? PortfolioFonts.arabic
        : PortfolioFonts.displayLatin;
    final bodyFamily = isArabic
        ? PortfolioFonts.arabic
        : PortfolioFonts.bodyLatin;
    final displayFallback = isArabic
        ? PortfolioFonts.arabicFallback
        : PortfolioFonts.latinDisplayFallback;
    final bodyFallback = isArabic
        ? PortfolioFonts.arabicFallback
        : PortfolioFonts.latinBodyFallback;

    final safeScale = textScale > 0 ? textScale : 1.0;
    final displayFactor = safeScale.clamp(1.0, _displayScaleCap) / safeScale;

    double display(double latinSize) {
      final base = isArabic ? latinSize * 0.9 : latinSize;
      return base * displayFactor;
    }

    TextStyle displayStyle({
      required double size,
      required FontWeight weight,
      required double latinHeight,
      required double arabicHeight,
      required double trackingEm,
    }) {
      final resolved = display(size);
      return TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: resolved,
        fontWeight: weight,
        height: isArabic ? arabicHeight : latinHeight,
        letterSpacing: isArabic ? 0 : trackingEm * resolved,
      );
    }

    TextStyle bodyStyle({
      required double size,
      required FontWeight weight,
      required double latinHeight,
      double latinTracking = 0,
    }) {
      return TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: size,
        fontWeight: weight,
        height: isArabic ? 1.70 : latinHeight,
        letterSpacing: isArabic ? 0 : latinTracking * size,
      );
    }

    return PortfolioTypography._(
      isArabic: isArabic,
      displayFactor: displayFactor,
      displayXl: displayStyle(
        size: 96,
        weight: FontWeight.w700,
        latinHeight: 1.0,
        arabicHeight: 1.22,
        trackingEm: -0.035,
      ),
      displayLg: displayStyle(
        size: 60,
        weight: FontWeight.w700,
        latinHeight: 1.04,
        arabicHeight: 1.28,
        trackingEm: -0.03,
      ),
      displayMd: displayStyle(
        size: 40,
        weight: FontWeight.w600,
        latinHeight: 1.12,
        arabicHeight: 1.38,
        trackingEm: -0.02,
      ),
      heading24: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: display(26),
        fontWeight: FontWeight.w600,
        height: isArabic ? 1.44 : 1.22,
        letterSpacing: isArabic ? 0 : -0.015 * display(26),
      ),
      lead20: bodyStyle(size: 20, weight: FontWeight.w400, latinHeight: 1.52),
      body18: bodyStyle(size: 18, weight: FontWeight.w400, latinHeight: 1.58),
      body16: bodyStyle(size: 16, weight: FontWeight.w400, latinHeight: 1.60),
      label14: bodyStyle(
        size: 14,
        weight: FontWeight.w500,
        latinHeight: 1.40,
        latinTracking: 0.01,
      ),
      label12: bodyStyle(
        size: 12,
        weight: FontWeight.w500,
        latinHeight: 1.36,
        latinTracking: 0.02,
      ),
    );
  }

  static const double _displayScaleCap = 1.4;

  final bool isArabic;

  /// Multiplier baked into display sizes to cap growth under large text scales.
  final double displayFactor;
  final TextStyle displayXl;
  final TextStyle displayLg;
  final TextStyle displayMd;
  final TextStyle heading24;
  final TextStyle lead20;
  final TextStyle body18;
  final TextStyle body16;
  final TextStyle label14;
  final TextStyle label12;

  /// Small overline label. Latin reads as tracked capitals; Arabic keeps its
  /// own letterforms and natural spacing.
  TextStyle overline({FontWeight weight = FontWeight.w600}) {
    return label12.copyWith(
      fontWeight: weight,
      letterSpacing: isArabic ? 0 : 0.16 * 12,
    );
  }

  /// Architectural tabular index & coordinate caption style (`01`, `02`,
  /// Cairo coordinates, counters).
  TextStyle telemetry({Color? color}) {
    return label12.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
      letterSpacing: isArabic ? 0 : 0.12 * 12,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  TextStyle responsiveHero(LayoutTier tier) => responsiveDisplayXl(tier);

  TextStyle responsiveDisplayXl(LayoutTier tier) {
    return _resized(displayXl, switch (tier) {
      LayoutTier.compact => 38,
      LayoutTier.medium => 58,
      LayoutTier.expanded => 76,
    }, trackingEm: -0.038);
  }

  TextStyle responsiveDisplayLg(LayoutTier tier) {
    return _resized(displayLg, switch (tier) {
      LayoutTier.compact => 32,
      LayoutTier.medium => 48,
      LayoutTier.expanded => 60,
    }, trackingEm: -0.03);
  }

  TextStyle responsiveDisplayMd(LayoutTier tier) {
    return _resized(displayMd, switch (tier) {
      LayoutTier.compact => 24,
      LayoutTier.medium => 28,
      LayoutTier.expanded => 40,
    }, trackingEm: -0.02);
  }

  TextStyle _resized(
    TextStyle base,
    double size, {
    required double trackingEm,
  }) {
    final resolved = (isArabic ? size * 0.9 : size) * displayFactor;
    return base.copyWith(
      fontSize: resolved,
      letterSpacing: isArabic ? 0 : trackingEm * resolved,
    );
  }

  TextTheme toTextTheme(Color defaultInk) {
    return TextTheme(
      displayLarge: displayXl.copyWith(color: defaultInk),
      displayMedium: displayLg.copyWith(color: defaultInk),
      displaySmall: displayMd.copyWith(color: defaultInk),
      headlineLarge: displayMd.copyWith(color: defaultInk),
      headlineMedium: heading24.copyWith(color: defaultInk),
      titleLarge: lead20.copyWith(
        color: defaultInk,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: body18.copyWith(
        color: defaultInk,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: body18.copyWith(color: defaultInk),
      bodyMedium: body16.copyWith(color: defaultInk),
      bodySmall: label14.copyWith(color: defaultInk),
      labelLarge: label14.copyWith(
        color: defaultInk,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: label12.copyWith(color: defaultInk),
    );
  }
}
