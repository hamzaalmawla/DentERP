import 'package:shared_preferences/shared_preferences.dart';

/// Where the chosen language is kept between launches (port).
abstract interface class LocaleStore {
  /// The saved language code (`ar`, `en`), or `null` when none was chosen.
  Future<String?> readLanguageCode();

  /// Saves [languageCode] as the user's choice.
  Future<void> writeLanguageCode(String languageCode);
}

/// [LocaleStore] backed by `shared_preferences` (adapter).
class SharedPreferencesLocaleStore implements LocaleStore {
  const SharedPreferencesLocaleStore();

  /// The preferences key of the chosen language.
  static const String key = 'core.locale.languageCode';

  @override
  Future<String?> readLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<void> writeLanguageCode(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, languageCode);
  }
}
