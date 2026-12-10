import 'package:material_ui/material_ui.dart';

import 'features/auth/login/view/login_placeholder_view.dart';
import 'l10n/app_localizations.dart';

/// The root widget. Arabic (right-to-left) is the default language.
class SpuDentalApp extends StatelessWidget {
  const SpuDentalApp({super.key, this.locale = defaultLocale});

  /// The app opens in Arabic until the language switch (P2.1) is built.
  static const Locale defaultLocale = Locale('ar');

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // Since Flutter 3.47 the Material, Cupertino and widgets texts come from material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const LoginPlaceholderView(),
    );
  }
}
