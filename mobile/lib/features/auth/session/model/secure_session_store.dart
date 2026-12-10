import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/api/token_store.dart';
import '../../../../shared/models/enums.dart';

/// The tokens and the user's roles in the platform's secure storage (Android Keystore,
/// iOS Keychain; design section 10). Implements the API client's [TokenStore] port. The
/// roles are kept so the app opens on the right interface without a network.
class SecureSessionStore implements TokenStore {
  SecureSessionStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessKey = 'auth.access';
  static const _refreshKey = 'auth.refresh';
  static const _rolesKey = 'auth.roles';

  @override
  Future<AuthTokens?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return AuthTokens(access: access, refresh: refresh);
  }

  @override
  Future<void> save(AuthTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.access);
    await _storage.write(key: _refreshKey, value: tokens.refresh);
  }

  /// The roles saved at the last login or profile load; empty when none.
  Future<List<Role>> readRoles() async {
    final value = await _storage.read(key: _rolesKey);
    if (value == null || value.isEmpty) return const <Role>[];
    return value.split(',').map(_role).toList();
  }

  Future<void> saveRoles(List<Role> roles) =>
      _storage.write(key: _rolesKey, value: roles.map((r) => r.json).join(','));

  static Role _role(String json) =>
      Role.values.firstWhere((r) => r.json == json, orElse: () => Role.unknown);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _rolesKey);
  }
}
