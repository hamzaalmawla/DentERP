import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_cipher.dart';
import 'secret_storage.dart';
import 'storage_state.dart';

/// On a phone: the platform's secure storage (Android Keystore, iOS Keychain), and a database
/// that is encrypted as a whole. A browser has browser_vault.dart instead.
SecretStorage deviceSecrets() => const PhoneSecrets();

LocalCipher deviceCipher() => const PlainCipher();

StorageState deviceStorageState() => const PhoneStorageState();

class PhoneSecrets implements SecretStorage {
  const PhoneSecrets([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
