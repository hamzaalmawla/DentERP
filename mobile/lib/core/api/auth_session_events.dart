import 'dart:async';

/// Tells the app that the session ended on its own: the refresh token was refused, so the
/// tokens were cleared and the user must log in again. The router listens and goes to login.
class AuthSessionEvents {
  final StreamController<void> _loggedOut = StreamController<void>.broadcast();

  /// One event each time the API client logs the user out.
  Stream<void> get loggedOut => _loggedOut.stream;

  void emitLoggedOut() {
    if (!_loggedOut.isClosed) _loggedOut.add(null);
  }

  Future<void> close() => _loggedOut.close();
}
