import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/app_database.dart';

/// The tables of schema version 1 (P2.1e), as the app made them.
const _version1 = [
  'CREATE TABLE "diagnosis_drafts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"patient_id" INTEGER NOT NULL, "server_diagnosis_id" INTEGER NULL, '
      '"payload" TEXT NOT NULL, "updated_at" INTEGER NOT NULL, '
      '"synced" INTEGER NOT NULL DEFAULT 0 CHECK ("synced" IN (0, 1)))',
  'CREATE TABLE "upload_queue" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      '"local_path" TEXT NOT NULL, "kind" TEXT NOT NULL, "patient_id" INTEGER NOT NULL, '
      '"owner" TEXT NOT NULL, "idempotency_key" TEXT NOT NULL UNIQUE, '
      '"state" TEXT NOT NULL DEFAULT \'pending\', "attempts" INTEGER NOT NULL DEFAULT 0, '
      '"next_attempt_at" INTEGER NULL, "server_media_id" INTEGER NULL, '
      '"created_at" INTEGER NOT NULL)',
  'CREATE TABLE "cached_lookups" ("key" TEXT NOT NULL, "version" TEXT NULL, '
      '"payload" TEXT NOT NULL, "fetched_at" INTEGER NOT NULL, PRIMARY KEY ("key"))',
];

void main() {
  /// A version 1 database with [rows], opened by the app of today.
  AppDatabase openVersion1([List<String> rows = const []]) {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) =>
            [..._version1, ...rows, 'PRAGMA user_version = 1'].forEach(raw.execute),
      ),
    );
    addTearDown(db.close);
    return db;
  }

  String draft(int id, String payload, {int synced = 0}) =>
      'INSERT INTO diagnosis_drafts (id, patient_id, server_diagnosis_id, payload, '
      "updated_at, synced) VALUES ($id, 51, ${id + 10}, '$payload', 1766300000, $synced)";

  test('the schema of a migrated database is the schema of a new one', () async {
    await openVersion1().validateDatabaseSchema();

    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    await fresh.validateDatabaseSchema();
  });

  test('the drafts of version 1 are kept, each with the student in its payload', () async {
    const payload = '{"student_id":7,"form":{"chief_complaint":"ألم"}}';
    final db = openVersion1([
      draft(1, payload),
      draft(2, '{"student_id":8}', synced: 1),
    ]);

    final rows = await db.select(db.diagnosisDrafts).get();

    expect(rows.map((r) => r.studentId), [7, 8]);
    expect(rows.map((r) => r.synced), [false, true]);
    expect(rows.first.payload, payload);
    expect(rows.first.patientId, 51);
    expect(rows.first.serverDiagnosisId, 11);
    expect(rows.first.updatedAt.millisecondsSinceEpoch, 1766300000000);
  });

  test('a draft that names no student is kept without one', () async {
    final db = openVersion1([
      draft(1, 'not json'),
      draft(2, '{"complaint":"pain"}'),
      draft(3, '{"student_id":"x"}'),
      draft(4, '[1]'),
    ]);

    final rows = await db.select(db.diagnosisDrafts).get();

    expect(rows, hasLength(4));
    expect(rows.map((r) => r.studentId), everyElement(isNull));
  });

  test('the queue of version 1 is kept, and no owner is guessed', () async {
    final db = openVersion1([
      // The student of this diagnosis has a draft on the phone; it is still no proof.
      draft(1, '{"student_id":7}'),
      'INSERT INTO upload_queue (local_path, kind, patient_id, owner, idempotency_key, state, '
          "attempts, next_attempt_at, created_at) VALUES ('/a.jpg', 'xray', 51, "
          '\'{"kind":"diagnosis","id":11}\', \'key-1\', \'pending\', 3, 1766300100, 1766300000)',
      'INSERT INTO upload_queue (local_path, kind, patient_id, owner, idempotency_key, state, '
          "server_media_id, created_at) VALUES ('/b.jpg', 'photo', 51, "
          '\'{"kind":"step","id":21}\', \'key-2\', \'uploaded\', 70, 1766300000)',
    ]);

    final rows = await db.select(db.uploadQueue).get();

    expect(rows.map((r) => r.userId), [null, null]);
    expect(rows.map((r) => r.released), [false, false]);
    expect(rows.map((r) => r.idempotencyKey), ['key-1', 'key-2']);
    expect(rows.map((r) => r.localPath), ['/a.jpg', '/b.jpg']);
    expect(rows.map((r) => r.state), [UploadState.pending, UploadState.uploaded]);
    expect(rows.first.attempts, 3);
    expect(rows.first.nextAttemptAt!.millisecondsSinceEpoch, 1766300100000);
    expect(rows.last.serverMediaId, 70);
  });
}
