/// The backend the app talks to (design section 12, "Environments").
///
/// Chosen at build time: `flutter run --dart-define=APP_ENV=staging`. The default is
/// [AppEnvironment.dev]. `--dart-define=API_BASE_URL=...` overrides the base URL of any
/// environment, for example a phone on the same Wi-Fi as the developer's laptop.
enum AppEnvironment {
  /// The developer's laptop as seen from the Android emulator (`10.0.2.2` is the host).
  dev('http://10.0.2.2:8000/api/v1/'),

  /// `staging.<domain>`. The domain is to be confirmed by the faculty; this placeholder
  /// cannot resolve, so a staging build fails loudly until it is set.
  staging('https://staging.to-be-confirmed.invalid/api/v1/');

  const AppEnvironment(this.defaultBaseUrl);

  /// The base URL of the API, ending in `/api/v1/`.
  final String defaultBaseUrl;

  /// The environment named by `--dart-define=APP_ENV`, or [dev].
  static AppEnvironment fromDefine() => byName(const String.fromEnvironment('APP_ENV'));

  /// The environment called [name]; [dev] for an empty or unknown name.
  static AppEnvironment byName(String name) =>
      AppEnvironment.values.firstWhere((env) => env.name == name, orElse: () => AppEnvironment.dev);

  /// [defaultBaseUrl], unless `--dart-define=API_BASE_URL` is given.
  String get baseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    return override.isEmpty ? defaultBaseUrl : override;
  }
}
