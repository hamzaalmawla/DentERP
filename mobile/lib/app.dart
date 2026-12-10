import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api/api_providers.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login/view/login_placeholder_view.dart';
import 'l10n/app_localizations.dart';

/// The root widget. Arabic (right-to-left) is the default language; the choice is saved
/// by the locale controller and also sent to the API as `Accept-Language`.
class SpuDentalApp extends ConsumerWidget {
  const SpuDentalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    ref.listen<Locale>(
      appLocaleProvider,
      (_, next) =>
          ref.read(apiLanguageProvider.notifier).select(next.languageCode),
    );
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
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
