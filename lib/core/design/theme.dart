import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';

/// Dark "Nile Noir" theme. The whole site is set on the night canvas, so the
/// color scheme, inputs and scrollbar all follow it.
ThemeData buildPortfolioTheme(Locale locale) {
  const colors = PortfolioColors.standard();
  final type = PortfolioTypography.forLocale(locale);
  final textTheme = type.toTextTheme(colors.textPrimary);

  OutlineInputBorder inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: Radii.control,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: colors.nileLight,
    onPrimary: colors.night,
    secondary: colors.sand,
    onSecondary: colors.night,
    error: colors.errorOnForest,
    onError: colors.night,
    surface: colors.night,
    onSurface: colors.textPrimary,
    surfaceContainerHighest: colors.nightRaised,
    onSurfaceVariant: colors.textSecondary,
    outline: colors.lineStrong,
    outlineVariant: colors.line,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colors.night,
    canvasColor: colors.night,
    fontFamily: type.body16.fontFamily,
    textTheme: textTheme,
    extensions: const <ThemeExtension<dynamic>>[colors],
    focusColor: colors.nileLight.withValues(alpha: 0.16),
    hoverColor: colors.nileLight.withValues(alpha: 0.06),
    splashFactory: NoSplash.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.nileLight,
      selectionColor: colors.nileLight.withValues(alpha: 0.28),
      selectionHandleColor: colors.nileLight,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll<Color>(
        colors.nileLight.withValues(alpha: 0.30),
      ),
      radius: const Radius.circular(Radii.full),
      thickness: const WidgetStatePropertyAll<double>(6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.nightDeep.withValues(alpha: 0.78),
      labelStyle: type.label14.copyWith(color: colors.textSecondary),
      hintStyle: type.body16.copyWith(color: colors.textMuted),
      errorStyle: type.label14.copyWith(color: colors.errorOnForest),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.md,
      ),
      border: inputBorder(colors.line),
      enabledBorder: inputBorder(colors.line),
      focusedBorder: inputBorder(colors.nileLight, width: 1.6),
      errorBorder: inputBorder(colors.errorOnForest),
      focusedErrorBorder: inputBorder(colors.errorOnForest, width: 1.6),
      disabledBorder: inputBorder(colors.line.withValues(alpha: 0.5)),
    ),
    dividerTheme: DividerThemeData(color: colors.line, thickness: 1, space: 1),
  );
}
