import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'locale_store.dart';

/// The languages of the app, Arabic first (the default).
const List<Locale> appLocales = <Locale>[Locale('ar'), Locale('en')];

/// The language the app opens in when none was chosen: Arabic, right to left.
const Locale defaultAppLocale = Locale('ar');

/// The [LocaleStore] the controller uses. Tests override it with a fake.
final localeStoreProvider = Provider<LocaleStore>((ref) => const SharedPreferencesLocaleStore());

/// Holds the app language: the saved choice, or Arabic. Changing it with
/// [LocaleController.setLocale] rebuilds the [MaterialApp] that watches
/// [appLocaleProvider], so the language and the layout direction switch
/// without a restart.
class LocaleController extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final code = await ref.watch(localeStoreProvider).readLanguageCode();
    return _supported(code) ?? defaultAppLocale;
  }

  /// Switches the app to [locale] at once and saves the choice.
  /// A language the app does not support is ignored.
  Future<void> setLocale(Locale locale) async {
    final supported = _supported(locale.languageCode);
    if (supported == null) return;
    state = AsyncData(supported);
    await ref.read(localeStoreProvider).writeLanguageCode(supported.languageCode);
  }

  static Locale? _supported(String? languageCode) {
    for (final locale in appLocales) {
      if (locale.languageCode == languageCode) return locale;
    }
    return null;
  }
}

/// The locale controller. Use `ref.read(localeControllerProvider.notifier)
/// .setLocale(...)` to switch language.
final localeControllerProvider = AsyncNotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// The locale to give `MaterialApp.locale`: the chosen one, or Arabic while
/// the saved choice is still loading or could not be read.
final appLocaleProvider = Provider<Locale>(
  (ref) => ref.watch(localeControllerProvider).value ?? defaultAppLocale,
);
