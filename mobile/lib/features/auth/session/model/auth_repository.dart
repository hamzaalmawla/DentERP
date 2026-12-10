import '../../../../core/api/api_client.dart';
import '../../../../core/api/token_store.dart';
import '../../../../shared/models/auth.dart';
import '../../../../shared/models/enums.dart';
import 'secure_session_store.dart';

/// What the app knows about the logged-in user right after login or on start.
class SessionInfo {
  const SessionInfo({required this.roles, required this.mustChangePassword});

  final List<Role> roles;
  final bool mustChangePassword;
}

/// The auth endpoints (`auth/login/`, `auth/logout/`, `me/`, `me/password/`) and where their
/// tokens are kept. Every failure is thrown as an `ApiError`.
class AuthRepository {
  AuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureSessionStore _store;

  /// Logs in and saves the tokens and roles.
  Future<SessionInfo> login(String username, String password) async {
    final json = await _api.post(
      'auth/login/',
      data: LoginRequest(username: username.trim(), password: password).toJson(),
      authenticated: false,
    );
    final response = LoginResponse.fromJson(json! as Map<String, dynamic>);
    await _store.save(AuthTokens(access: response.access, refresh: response.refresh));
    await _store.saveRoles(response.roles);
    return SessionInfo(roles: response.roles, mustChangePassword: response.mustChangePassword);
  }

  /// True when tokens are saved (the user did not log out and was not logged out).
  Future<bool> hasSession() async => await _store.read() != null;

  /// The roles saved at the last login, for starting without a network.
  Future<List<Role>> savedRoles() => _store.readRoles();

  /// The current user's profile; saves the roles it returns.
  Future<SessionInfo> loadProfile() async {
    final profile = Profile.fromJson((await _api.get('me/'))! as Map<String, dynamic>);
    await _store.saveRoles(profile.roles);
    return SessionInfo(roles: profile.roles, mustChangePassword: profile.mustChangePassword);
  }

  /// Changes the password. The server revokes every older token, so the new pair is saved.
  Future<void> changePassword(String currentPassword, String newPassword) async {
    final json = await _api.post(
      'me/password/',
      data: ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ).toJson(),
    );
    final pair = TokenPair.fromJson(json! as Map<String, dynamic>);
    await _store.save(AuthTokens(access: pair.access, refresh: pair.refresh));
  }

  /// Revokes the refresh token on the server when it can, and always forgets the tokens.
  Future<void> logout() async {
    final tokens = await _store.read();
    try {
      if (tokens != null) {
        await _api.post('auth/logout/', data: RefreshRequest(refresh: tokens.refresh).toJson());
      }
    } on Object {
      // Offline or already revoked: the tokens are forgotten on the phone anyway.
    } finally {
      await _store.clear();
    }
  }
}
