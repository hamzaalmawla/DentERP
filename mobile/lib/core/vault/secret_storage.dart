/// Where the login is kept on this device, encrypted.
abstract class SecretStorage {
  /// The value, or null when there is none or it cannot be read any more.
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}
