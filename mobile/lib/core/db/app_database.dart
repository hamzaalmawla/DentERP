import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import 'database_key.dart';
import 'encrypted_database.dart' if (dart.library.js_interop) 'browser_database.dart';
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
  AppDatabase(super.executor, {this._plainImages});

  /// Opens the encrypted on-device database (P2.2g).
  AppDatabase.encrypted({
    required DatabaseKeyStore keys,
    required void Function(LocalDataProblem problem) onProblem,
  }) : this(
         openEncryptedDatabase(keys: keys, onProblem: onProblem),
         plainImages: kIsWeb
             ? null
             : () async =>
                   Directory('${(await getApplicationSupportDirectory()).path}/uploads'),
       );

  /// Where versions before 3 kept the waiting images as files.
  final Future<Directory> Function()? _plainImages;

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

  /// Takes the image files of versions before 3 into the database, one by one, and deletes
  /// them. A file that cannot be moved now keeps its row and is tried again at the next start.
  Future<void> _moveImagesIn() async {
    if (_plainImages == null) return;
    try {
      final folder = await _plainImages();
      final rows = await (select(uploadQueue)..where((t) => t.localPath.equals('').not())).get();
      for (final row in rows) {
        final image = await _imageFile(row.localPath, folder)?.readAsBytes();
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
      if (folder.existsSync()) await folder.delete(recursive: true);
    } on Object {
      // Never a reason not to open: the sender still finds the files that are left.
    }
  }

  /// The image at [path], or the one with the same name in [folder]: the rows hold the whole
  /// path, and on iOS an update of the app can change the part before the folder.
  File? _imageFile(String path, Directory folder) {
    final file = File(path);
    if (file.existsSync()) return file;
    final moved = File('${folder.path}/${file.uri.pathSegments.last}');
    return moved.existsSync() ? moved : null;
  }
}
