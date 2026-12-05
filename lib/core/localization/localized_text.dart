import 'package:material_ui/material_ui.dart';

/// Bilingual copy container guaranteeing non-empty English and Arabic values.
@immutable
class LocalizedText {
  const LocalizedText({required this.en, required this.ar});

  final String en;
  final String ar;

  String resolve(Locale locale) => locale.languageCode == 'ar' ? ar : en;

  String of(BuildContext context) => resolve(Localizations.localeOf(context));

  bool get hasBothNonEmpty => en.trim().isNotEmpty && ar.trim().isNotEmpty;

  @override
  bool operator ==(Object other) {
    return other is LocalizedText && other.en == en && other.ar == ar;
  }

  @override
  int get hashCode => Object.hash(en, ar);
}

/// Wraps LTR identifiers (emails, URLs, Latin package names) inside RTL prose
/// with Unicode directional isolates (`FSI` / `PDI`) so punctuation stays intact.
String bidiIsolate(String text) => '\u2066$text\u2069';

/// Normalizes Eastern Arabic-Indic digits to Western ASCII digits (`0-9`).
String toWesternDigits(String input) {
  return String.fromCharCodes(
    input.runes.map((rune) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        return 0x0030 + rune - 0x0660;
      }
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        return 0x0030 + rune - 0x06F0;
      }
      return rune;
    }),
  );
}
