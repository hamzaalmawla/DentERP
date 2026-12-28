import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The key of the encrypted database (P2.2g): 256 random bits as 64 hex characters, one for the
/// phone, in the platform's secure storage. It is never logged.
class DatabaseKeyStore {
  DatabaseKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(aOptions: _android);

  static const storageKey = 'core.db.key';

  /// By default the plugin answers a failed read by deleting what it could not read, and then
  /// says that there is nothing. A new key would follow, and the drafts and images would be lost.
  /// Here every failure is an error and nothing is deleted. The namespace gives this key its own
  /// preferences, Keystore entry and algorithm markers: the plugin keeps the options of the
  /// first use of a storage, and the default storage, which resets itself, cannot reach it.
  /// Never change the namespace: the key would not be found any more.
  static const _android = AndroidOptions(
    storageNamespace: 'spu_dental_db_key',
    resetOnError: false,
    migrateOnAlgorithmChange: false,
  );
  static final _valid = RegExp(r'^[0-9a-f]{64}$');

  final FlutterSecureStorage _storage;

  /// The key, or null when there is none (any more). Throws when secure storage fails.
  Future<String?> read() async {
    final key = await _storage.read(key: storageKey);
    return key != null && _valid.hasMatch(key) ? key : null;
  }

  /// Makes and keeps a new key. Throws when secure storage did not keep it, so that nothing is
  /// encrypted with a key that is gone at the next start.
  Future<String> create() async {
    final random = Random.secure();
    final key = [
      for (var i = 0; i < 32; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _storage.write(key: storageKey, value: key);
    if (await read() != key) throw StateError('The database key was not kept.');
    return key;
  }
}
