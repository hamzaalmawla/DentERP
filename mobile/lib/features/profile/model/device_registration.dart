import 'profile_repository.dart';
import 'push_token_source.dart';

/// Registers the phone's push token with the API (SYS-03): after login, when the push
/// service gives a new token, and when the language changes (pushes come in the language
/// the token was registered with). The same token in the same language is sent once per
/// login; a failure is retried at the next of those events.
class DeviceRegistration {
  DeviceRegistration({
    required this._repository,
    required this._source,
    required this._language,
  });

  final ProfileRepository _repository;
  final PushTokenSource _source;
  final String Function() _language;

  bool _loggedIn = false;
  String? _registered;
  Future<void> _last = Future<void>.value();

  /// The user logged in (or the app opened on a saved session).
  Future<void> loggedIn() {
    _loggedIn = true;
    return _queue(null);
  }

  /// The user logged out: the next login registers the token again (it may be another user).
  void loggedOut() {
    _loggedIn = false;
    _registered = null;
  }

  /// The push service replaced the token.
  Future<void> tokenRefreshed(String token) => _queue(token);

  /// The app language changed.
  Future<void> languageChanged() => _queue(null);

  /// One registration at a time, so two events never send the same token twice.
  Future<void> _queue(String? token) => _last = _last.then((_) => _register(token));

  Future<void> _register(String? given) async {
    if (!_loggedIn) return;
    final token = given ?? await _source.token();
    if (token == null || token.isEmpty) return;
    final key = '$token|${_language()}';
    if (key == _registered) return;
    try {
      await _repository.registerDevice(_source.platform, token);
      if (_loggedIn) _registered = key;
    } on Object {
      // Offline or refused: tried again at the next login, token or language change.
    }
  }
}
