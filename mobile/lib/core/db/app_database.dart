import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// The app's one local database (design section 10, "Working on a weak network").
///
/// Schema version 1. A later change raises [schemaVersion] and adds a step to
/// [migration]; existing steps are never edited.
@DriftDatabase(tables: [DiagnosisDrafts, UploadQueue, CachedLookups])
class AppDatabase extends _$AppDatabase {
  /// Opens the database on a [QueryExecutor]; tests pass `NativeDatabase.memory()`.
  AppDatabase(super.executor);

  /// Opens the on-device database file `spu_dental`.
  AppDatabase.native() : this(driftDatabase(name: 'spu_dental'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
