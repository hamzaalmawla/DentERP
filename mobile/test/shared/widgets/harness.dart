import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

/// Wraps [child] in a localized app in [locale] (Arabic is right to left).
Widget harness(Widget child, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(body: child),
  );
}

/// Arabic (RTL) and English (LTR), with the direction each must give.
const locales = <(Locale, TextDirection)>[
  (Locale('ar'), TextDirection.rtl),
  (Locale('en'), TextDirection.ltr),
];
