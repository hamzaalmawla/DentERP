import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// The app's one local database (design section 10, "Working on a weak network").
///
/// Schema version 2. A later change raises [schemaVersion] and adds a step to
/// [migration]; existing steps are never edited.
@DriftDatabase(tables: [DiagnosisDrafts, UploadQueue, CachedLookups])
class AppDatabase extends _$AppDatabase {
  /// Opens the database on a [QueryExecutor]; tests pass `NativeDatabase.memory()`.
  AppDatabase(super.executor);

  /// Opens the on-device database file `spu_dental`.
  AppDatabase.native() : this(driftDatabase(name: 'spu_dental'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // All or nothing: a phone switched off half way starts again from the old version.
        onUpgrade: (m, from, to) => transaction(() async {
          if (from < 2) await _addOwners();
        }),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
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
}
