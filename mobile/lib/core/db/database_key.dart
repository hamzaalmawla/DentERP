import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The key of the encrypted database (P2.2g): 256 random bits as 64 hex characters, one for the
/// phone, in the platform's secure storage. It is never logged.
class DatabaseKeyStore {
  DatabaseKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const storageKey = 'core.db.key';
  static final _valid = RegExp(r'^[0-9a-f]{64}$');

  final FlutterSecureStorage _storage;

  /// The key, or null when there is none (any more).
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
