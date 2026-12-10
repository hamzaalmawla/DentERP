import '../../../../shared/models/enums.dart';

/// Where the user is in the login flow. The router (P2.2b) reads it to pick the screen.
sealed class AuthSession {
  const AuthSession();
}

/// Reading the saved session on start.
final class AuthRestoring extends AuthSession {
  const AuthRestoring();
}

/// Nobody is logged in: show the login screen.
final class AuthLoggedOut extends AuthSession {
  const AuthLoggedOut();
}

/// Logged in with a temporary password: only the change-password screen is open.
final class AuthPasswordChangeRequired extends AuthSession {
  const AuthPasswordChangeRequired(this.roles);

  final List<Role> roles;
}

/// Logged in. [roles] holds only the roles the app knows.
final class AuthLoggedIn extends AuthSession {
  const AuthLoggedIn(this.roles);

  final List<Role> roles;
}
