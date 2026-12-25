import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart';

import 'database_key.dart';

/// Why the work kept on this phone is not there.
enum LocalDataProblem {
  /// The key is lost or the file is damaged: it cannot be read any more, by anybody. The app
  /// goes on with an empty database.
  lost,

  /// The phone did not give the key, or did not open the file, now. Nothing was changed; the
  /// next start tries again.
  unavailable,
}

/// The encrypted database file `spu_dental.enc.sqlite` (P2.2g, ADR-0XENQ4JJ1SRD7), opened at the
/// first use. Before, the plain `spu_dental.sqlite` of earlier versions is moved into it.
QueryExecutor openEncryptedDatabase({
  required DatabaseKeyStore keys,
  required void Function(LocalDataProblem problem) onProblem,
}) => LazyDatabase(() async {
  try {
    final folder = (await getApplicationDocumentsDirectory()).path;
    final files = DatabaseFiles(folder);
    final (:key, :lost) = await prepareEncryptedDatabase(files, keys);
    if (lost) onProblem(LocalDataProblem.lost);
    return driftDatabase(
      name: 'spu_dental',
      native: DriftNativeOptions(databasePath: () async => files.encrypted, setup: unlockWith(key)),
    );
  } on Object {
    onProblem(LocalDataProblem.unavailable);
    rethrow;
  }
});

/// The database files in [folder].
class DatabaseFiles {
  const DatabaseFiles(this.folder);

  final String folder;

  /// The file of versions without encryption.
  String get plain => '$folder/spu_dental.sqlite';
  String get encrypted => '$folder/spu_dental.enc.sqlite';

  /// The copy that is being encrypted.
  String get copy => '$folder/spu_dental.moving.sqlite';

  /// The last file that could not be read.
  String get unreadable => '$folder/spu_dental.unreadable.sqlite';
}

/// Gives the key to a new connection. A top-level function, as it goes to drift's isolate.
void Function(CommonDatabase) unlockWith(String key) => (db) {
  // An SQLite without encryption ignores the key and would write everything in plain form.
  if (db.select('PRAGMA cipher').isEmpty) throw StateError('SQLite has no encryption.');
  db.execute("PRAGMA key = 'raw:$key'");
};

/// Makes [DatabaseFiles.encrypted] ready to be opened with the returned key. `lost` says that
/// there was a file nobody can read any more; it is set aside. Throws when secure storage does
/// not answer, and then changes nothing.
Future<({String key, bool lost})> prepareEncryptedDatabase(
  DatabaseFiles files,
  DatabaseKeyStore keys,
) async {
  final kept = await keys.read();
  // Made and kept before anything is encrypted with it.
  final key = kept ?? await keys.create();
  final lost = await Isolate.run(() => _prepare(files, key));
  return (key: key, lost: lost);
}

bool _prepare(DatabaseFiles files, String key) {
  _delete(files.copy); // a move that was stopped half way: the plain file is still complete
  if (File(files.encrypted).existsSync()) {
    final readable = _canRead(files.encrypted, key);
    if (!readable) _setAside(files.encrypted, files.unreadable);
    // Left when the phone was switched off right after the move.
    if (readable) _delete(files.plain);
    return !readable;
  }
  if (!File(files.plain).existsSync()) return false;
  try {
    _encryptCopy(files, key);
  } on SqliteException catch (error) {
    if (!_isDamaged(error)) rethrow;
    _delete(files.copy);
    _setAside(files.plain, files.unreadable);
    return true;
  }
  File(files.copy).renameSync(files.encrypted);
  _delete(files.plain);
  return false;
}

/// Makes [DatabaseFiles.copy], encrypted, of the plain file.
void _encryptCopy(DatabaseFiles files, String key) {
  final plain = sqlite3.open(files.plain);
  try {
    // A plain copy without the write-ahead log, which rekey does not take.
    plain.execute('VACUUM INTO ?', [files.copy]);
  } finally {
    plain.close();
  }
  final copy = sqlite3.open(files.copy);
  try {
    if (copy.select('PRAGMA cipher').isEmpty) throw StateError('SQLite has no encryption.');
    copy.execute("PRAGMA rekey = 'raw:$key'");
  } finally {
    copy.close();
  }
  final check = sqlite3.open(files.copy);
  try {
    unlockWith(key)(check);
    final result = check.select('PRAGMA integrity_check').single.values.single;
    if (result != 'ok') throw StateError('The encrypted copy is not complete.');
  } finally {
    check.close();
  }
}

bool _canRead(String path, String key) {
  final db = sqlite3.open(path);
  try {
    unlockWith(key)(db);
    db.select('SELECT count(*) FROM sqlite_master');
    return true;
  } on SqliteException catch (error) {
    if (!_isDamaged(error)) rethrow;
    return false;
  } finally {
    db.close();
  }
}

/// SQLITE_CORRUPT and SQLITE_NOTADB; the second one is also the answer to a wrong key. Any other
/// error (a full disk, a busy file) may be gone at the next start.
bool _isDamaged(SqliteException error) => error.resultCode == 11 || error.resultCode == 26;

void _setAside(String path, String target) {
  _delete(target);
  for (final suffix in _suffixes) {
    final file = File('$path$suffix');
    if (file.existsSync()) file.renameSync('$target$suffix');
  }
}

/// Deletes a database with its journal files, the database itself last.
void _delete(String path) {
  for (final suffix in _suffixes.reversed) {
    final file = File('$path$suffix');
    if (file.existsSync()) file.deleteSync();
  }
}

const _suffixes = ['', '-wal', '-shm', '-journal'];
