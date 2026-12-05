import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';

/// Keeps Western ASCII digits (`0-9`) in Arabic Material localizations.
class DigitMaterialLocalizations extends MaterialLocalizationAr {
  DigitMaterialLocalizations()
    : super(
        fullYearFormat: intl.DateFormat.y('ar'),
        compactDateFormat: intl.DateFormat.yMd('ar'),
        shortDateFormat: intl.DateFormat.yMMMd('ar'),
        mediumDateFormat: intl.DateFormat.MMMEd('ar'),
        longDateFormat: intl.DateFormat.yMMMMEEEEd('ar'),
        yearMonthFormat: intl.DateFormat.yMMMM('ar'),
        shortMonthDayFormat: intl.DateFormat.MMMd('ar'),
        decimalFormat: intl.NumberFormat.decimalPattern('ar'),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'ar'),
      );

  @override
  String formatDecimal(int number) =>
      toWesternDigits(super.formatDecimal(number));

  @override
  String formatHour(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => toWesternDigits(
    super.formatHour(timeOfDay, alwaysUse24HourFormat: alwaysUse24HourFormat),
  );

  @override
  String formatMinute(TimeOfDay timeOfDay) =>
      toWesternDigits(super.formatMinute(timeOfDay));

  @override
  String formatYear(DateTime date) => toWesternDigits(super.formatYear(date));

  @override
  String formatCompactDate(DateTime date) =>
      toWesternDigits(super.formatCompactDate(date));

  @override
  String formatShortDate(DateTime date) =>
      toWesternDigits(super.formatShortDate(date));

  @override
  String formatMediumDate(DateTime date) =>
      toWesternDigits(super.formatMediumDate(date));

  @override
  String formatFullDate(DateTime date) =>
      toWesternDigits(super.formatFullDate(date));

  @override
  String formatMonthYear(DateTime date) =>
      toWesternDigits(super.formatMonthYear(date));

  @override
  String formatShortMonthDay(DateTime date) =>
      toWesternDigits(super.formatShortMonthDay(date));

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _DigitMaterialLocalizationsDelegate();
}

class _DigitMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _DigitMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    await GlobalMaterialLocalizations.delegate.load(locale);
    return DigitMaterialLocalizations();
  }

  @override
  bool shouldReload(_DigitMaterialLocalizationsDelegate old) => false;
}
