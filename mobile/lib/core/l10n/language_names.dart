import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The name of [locale]'s language, for the language switch. Each language is
/// written in its own script, whatever the current language is.
String languageName(AppLocalizations l10n, Locale locale) {
  return switch (locale.languageCode) {
    'en' => l10n.languageNameEnglish,
    _ => l10n.languageNameArabic,
  };
}
