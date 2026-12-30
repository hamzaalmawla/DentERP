import '../../../../core/api/token_store.dart';
import '../../../../core/vault/device_vault.dart'
    if (dart.library.js_interop) '../../../../core/vault/browser_vault.dart';
import '../../../../core/vault/secret_storage.dart';
import '../../../../shared/models/enums.dart';

/// The tokens and the user's roles in the secure storage of the device (Android Keystore,
/// in a browser its own encryption; design sections 8 and 10). Implements the API client's
/// [TokenStore] port. The roles, and whether the password is a temporary one, are kept so the
/// app opens on the right screen without waiting for the network.
class SecureSessionStore implements TokenStore {
  SecureSessionStore([SecretStorage? storage]) : _storage = storage ?? deviceSecrets();

  final SecretStorage _storage;

  static const _accessKey = 'auth.access';
  static const _refreshKey = 'auth.refresh';
  static const _rolesKey = 'auth.roles';
  static const _mustChangePasswordKey = 'auth.mustChangePassword';

  @override
  Future<AuthTokens?> read() async {
    final access = await _storage.read(_accessKey);
    final refresh = await _storage.read(_refreshKey);
    if (access == null || refresh == null) return null;
    return AuthTokens(access: access, refresh: refresh);
  }

  @override
  Future<void> save(AuthTokens tokens) async {
    await _storage.write(_accessKey, tokens.access);
    await _storage.write(_refreshKey, tokens.refresh);
  }

  /// The roles saved at the last login or profile load; empty when none.
  Future<List<Role>> readRoles() async {
    final value = await _storage.read(_rolesKey);
    if (value == null || value.isEmpty) return const <Role>[];
    return value.split(',').map(_role).toList();
  }

  Future<void> saveRoles(List<Role> roles) =>
      _storage.write(_rolesKey, roles.map((r) => r.json).join(','));

  /// Whether the user still has a temporary password, as the server last said.
  Future<bool> readMustChangePassword() async =>
      await _storage.read(_mustChangePasswordKey) == 'true';

  Future<void> saveMustChangePassword(bool value) => value
      ? _storage.write(_mustChangePasswordKey, 'true')
      : _storage.delete(_mustChangePasswordKey);

  static Role _role(String json) =>
      Role.values.firstWhere((r) => r.json == json, orElse: () => Role.unknown);

  @override
  Future<void> clear() async {
    await _storage.delete(_accessKey);
    await _storage.delete(_refreshKey);
    await _storage.delete(_rolesKey);
    await _storage.delete(_mustChangePasswordKey);
  }
}
