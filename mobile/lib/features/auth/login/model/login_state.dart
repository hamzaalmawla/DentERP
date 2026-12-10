/// What the login screen shows: the form, a spinner while sending, an error, or the lockout.
class LoginState {
  const LoginState({this.submitting = false, this.errorCode, this.lockedUntil});

  final bool submitting;

  /// The API error code of the last attempt (shown through the error-message map).
  final String? errorCode;

  /// Set when the account is locked after five failed logins (SYS-01).
  final DateTime? lockedUntil;

  /// The time left before the user may try again; null when not locked or already free.
  Duration? remaining(DateTime now) {
    final until = lockedUntil;
    if (until == null || !until.isAfter(now)) return null;
    return until.difference(now);
  }
}
