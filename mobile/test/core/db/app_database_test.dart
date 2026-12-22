import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schema version is 2', () {
    expect(db.schemaVersion, 2);
  });

  test('diagnosis drafts round-trip a row', () async {
    final updatedAt = DateTime.utc(2026, 12, 10, 9, 30);
    final id = await db.into(db.diagnosisDrafts).insert(
          DiagnosisDraftsCompanion.insert(
            patientId: 42,
            payload: '{"complaint":"pain"}',
            updatedAt: updatedAt,
          ),
        );

    final row = await (db.select(db.diagnosisDrafts)..where((t) => t.id.equals(id))).getSingle();
    expect(row.patientId, 42);
    expect(row.serverDiagnosisId, isNull);
    expect(row.payload, '{"complaint":"pain"}');
    expect(row.updatedAt.isAtSameMomentAs(updatedAt), isTrue);
    expect(row.synced, isFalse);

    await (db.update(db.diagnosisDrafts)..where((t) => t.id.equals(id))).write(
      const DiagnosisDraftsCompanion(serverDiagnosisId: Value(7), synced: Value(true)),
    );
    final synced = await (db.select(db.diagnosisDrafts)..where((t) => t.id.equals(id))).getSingle();
    expect(synced.serverDiagnosisId, 7);
    expect(synced.synced, isTrue);
  });

  test('upload queue round-trips a row with defaults', () async {
    final createdAt = DateTime.utc(2026, 12, 10, 10);
    final id = await db.into(db.uploadQueue).insert(
          UploadQueueCompanion.insert(
            localPath: '/app/uploads/a.jpg',
            kind: UploadKind.xray,
            patientId: 42,
            owner: '{"type":"diagnosis","id":7}',
            idempotencyKey: 'key-1',
            createdAt: createdAt,
          ),
        );

    final row = await (db.select(db.uploadQueue)..where((t) => t.id.equals(id))).getSingle();
    expect(row.localPath, '/app/uploads/a.jpg');
    expect(row.kind, UploadKind.xray);
    expect(row.patientId, 42);
    expect(row.owner, '{"type":"diagnosis","id":7}');
    expect(row.idempotencyKey, 'key-1');
    expect(row.state, UploadState.pending);
    expect(row.attempts, 0);
    expect(row.nextAttemptAt, isNull);
    expect(row.serverMediaId, isNull);
    expect(row.userId, isNull);
    expect(row.released, isFalse);
    expect(row.createdAt.isAtSameMomentAs(createdAt), isTrue);
  });

  test('the upload idempotency key is unique', () async {
    UploadQueueCompanion item(String path) => UploadQueueCompanion.insert(
          localPath: path,
          kind: UploadKind.photo,
          patientId: 1,
          owner: '{}',
          idempotencyKey: 'same-key',
          createdAt: DateTime.utc(2026, 12, 10),
        );

    await db.into(db.uploadQueue).insert(item('/a.jpg'));
    await expectLater(db.into(db.uploadQueue).insert(item('/b.jpg')), throwsA(isA<SqliteException>()));
    expect(await db.select(db.uploadQueue).get(), hasLength(1));
  });

  test('cached lookups round-trip a row and replace by key', () async {
    final fetchedAt = DateTime.utc(2026, 12, 10, 8);
    await db.into(db.cachedLookups).insert(
          CachedLookupsCompanion.insert(key: 'lookups', version: const Value('"v1"'), payload: '{}', fetchedAt: fetchedAt),
        );
    await db.into(db.cachedLookups).insertOnConflictUpdate(
          CachedLookupsCompanion.insert(
            key: 'lookups',
            version: const Value('"v2"'),
            payload: '{"tooth_codes":[]}',
            fetchedAt: fetchedAt,
          ),
        );

    final rows = await db.select(db.cachedLookups).get();
    expect(rows, hasLength(1));
    expect(rows.single.key, 'lookups');
    expect(rows.single.version, '"v2"');
    expect(rows.single.payload, '{"tooth_codes":[]}');
    expect(rows.single.fetchedAt.isAtSameMomentAs(fetchedAt), isTrue);
  });
}
