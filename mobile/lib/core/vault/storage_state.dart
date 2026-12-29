/// What this device knows about its own storage. A browser may clear it at any time, and its key
/// can get lost apart from the database (ADR-7ZADWZVWJH4CF). A phone does neither: its database
/// looks after its own key (encrypted_database.dart).
abstract class StorageState {
  /// Whether the key is newer than what the database may hold, so nothing in it opens.
  Future<bool> isKeyNewToDatabase();

  /// The database holds nothing any more from before the key.
  Future<void> databaseIsClean();

  /// True once: for the first login since the storage was empty.
  Future<bool> takeFirstLogin();

  /// Asks the browser not to clear the storage by itself. It may refuse.
  Future<void> askToKeep();
}

class PhoneStorageState implements StorageState {
  const PhoneStorageState();

  @override
  Future<bool> isKeyNewToDatabase() async => false;

  @override
  Future<void> databaseIsClean() async {}

  @override
  Future<bool> takeFirstLogin() async => false;

  @override
  Future<void> askToKeep() async {}
}
