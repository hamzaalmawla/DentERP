import 'package:drift/drift.dart';

import '../vault/device_vault.dart' if (dart.library.js_interop) '../vault/browser_vault.dart';
import '../vault/storage_state.dart';
import 'database_key.dart';
import 'encrypted_database.dart' if (dart.library.js_interop) 'browser_database.dart';
import 'local_data_problem.dart';
import 'plain_images.dart' if (dart.library.js_interop) 'plain_images_browser.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// The app's one local database (design section 10, "Working on a weak network").
///
/// Schema version 3. A later change raises [schemaVersion] and adds a step to
/// [migration]; existing steps are never edited.
@DriftDatabase(tables: [DiagnosisDrafts, UploadQueue, UploadImages, CachedLookups])
class AppDatabase extends _$AppDatabase {
  /// Opens the database on a [QueryExecutor]; tests pass `NativeDatabase.memory()`.
  AppDatabase(super.executor, {this._plainImages, this._state, this._onProblem});

  /// Opens the database of this device: encrypted on a phone (P2.2g), the browser's on the web.
  AppDatabase.onDevice({
    required DatabaseKeyStore keys,
    required void Function(LocalDataProblem problem) onProblem,
  }) : this(
         openAppDatabase(keys: keys, onProblem: onProblem),
         plainImages: plainImageFolder,
         state: deviceStorageState(),
         onProblem: onProblem,
       );

  /// Where versions before 3 kept the waiting images as files.
  final Future<PlainImageFolder> Function()? _plainImages;

  final StorageState? _state;
  final void Function(LocalDataProblem problem)? _onProblem;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // All or nothing: a phone switched off half way starts again from the old version.
        onUpgrade: (m, from, to) => transaction(() async {
          if (from < 2) await _addOwners();
          if (from < 3) await _addImages();
        }),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          await _dropWhatNobodyCanRead();
          await _moveImagesIn();
        },
      );

  /// Version 2 (P2.2f): drafts and uploads know their user. In SQL, not with the table
  /// classes, so that a later change of a table does not change this step.
  Future<void> _addOwners() async {
    await customStatement('ALTER TABLE diagnosis_drafts ADD COLUMN student_id INTEGER NULL');
    await customStatement(
      'UPDATE diagnosis_drafts SET student_id = '
      "CASE WHEN json_valid(payload) AND json_type(payload, '\$.student_id') = 'integer' "
      "THEN json_extract(payload, '\$.student_id') END",
    );
    // Version 1 did not keep who picked an image, and nobody is guessed.
    await customStatement('ALTER TABLE upload_queue ADD COLUMN user_id INTEGER NULL');
    await customStatement(
      'ALTER TABLE upload_queue ADD COLUMN released INTEGER NOT NULL DEFAULT 0 '
      'CHECK ("released" IN (0, 1))',
    );
  }

  /// Version 3 (P2.2g): the waiting images are in the database, which is encrypted.
  Future<void> _addImages() => customStatement(
    'CREATE TABLE upload_images (upload_id INTEGER NOT NULL, bytes BLOB NOT NULL, '
    'PRIMARY KEY (upload_id))',
  );

  /// In a browser the key can be newer than the work here: the old one is gone, or the work is
  /// from before there was a key. It never opens again, so it is deleted, and the user is told
  /// (ADR-7ZADWZVWJH4CF). Without an answer about the key nothing is deleted and nothing opens.
  Future<void> _dropWhatNobodyCanRead() async {
    final state = _state;
    if (state == null) return;
    try {
      if (!await state.isKeyNewToDatabase()) return;
      // Overwrites what it deletes: it can be plain.
      await customStatement('PRAGMA secure_delete = ON');
      final deleted = await transaction(
        () async =>
            await delete(uploadImages).go() +
            await delete(uploadQueue).go() +
            await delete(diagnosisDrafts).go(),
      );
      await state.databaseIsClean();
      if (deleted == 0) return;
      // This message says it; the one of the first login would say it again.
      await state.takeFirstLogin();
      _onProblem?.call(LocalDataProblem.lost);
    } on Object {
      _onProblem?.call(LocalDataProblem.unavailable);
      rethrow;
    }
  }

  /// Takes the image files of versions before 3 into the database, one by one, and deletes
  /// them. A file that cannot be moved now keeps its row and is tried again at the next start.
  Future<void> _moveImagesIn() async {
    if (_plainImages == null) return;
    try {
      final folder = await _plainImages();
      final rows = await (select(uploadQueue)..where((t) => t.localPath.equals('').not())).get();
      for (final row in rows) {
        final image = await readPlainImage(row.localPath, folder);
        await transaction(() async {
          if (image != null) {
            await into(uploadImages).insertOnConflictUpdate(
              UploadImagesCompanion.insert(uploadId: Value(row.id), bytes: image),
            );
          }
          await (update(uploadQueue)..where((t) => t.id.equals(row.id))).write(
            const UploadQueueCompanion(localPath: Value('')),
          );
        });
      }
      // No row names a file any more, so whatever is left there is left over.
      await deletePlainImages(folder);
    } on Object {
      // Never a reason not to open: the sender still finds the files that are left.
    }
  }
}
