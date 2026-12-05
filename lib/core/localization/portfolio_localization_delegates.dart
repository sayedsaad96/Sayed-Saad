import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/digit_material_localizations.dart';

/// Localization delegates wired for `package:material_ui` widgets.
///
/// Uses `material_ui`'s `GlobalMaterialLocalizations.delegates` rather than the
/// generated `AppLocalizations.localizationsDelegates` list, which points to the
/// deprecated `flutter_localizations` Material/Cupertino delegates.
const List<LocalizationsDelegate<dynamic>> portfolioLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      DigitMaterialLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];
