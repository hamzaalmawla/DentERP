/// The access and refresh tokens of the logged-in user (design section 7: the access token
/// lasts 15 minutes, the refresh token 30 days and is rotated on each use).
class AuthTokens {
  const AuthTokens({required this.access, required this.refresh});

  final String access;
  final String refresh;

  @override
  bool operator ==(Object other) =>
      other is AuthTokens && other.access == access && other.refresh == refresh;

  @override
  int get hashCode => Object.hash(access, refresh);

  @override
  String toString() => 'AuthTokens(access: ***, refresh: ***)';
}

/// Where the tokens are kept. A port: the auth feature implements it with secure storage
/// (design section 10) and overrides `tokenStoreProvider`; the API client only uses this
/// interface.
abstract class TokenStore {
  /// The saved tokens, or null when nobody is logged in.
  Future<AuthTokens?> read();

  Future<void> save(AuthTokens tokens);

  /// Forgets the tokens (log out).
  Future<void> clear();
}

/// Keeps the tokens in memory only. Used by tests, and as the default until the auth
/// feature provides secure storage.
class InMemoryTokenStore implements TokenStore {
  InMemoryTokenStore([this._tokens]);

  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> read() async => _tokens;

  @override
  Future<void> save(AuthTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
