import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_key.dart';
import 'package:spu_dental/core/db/encrypted_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:sqlite3/common.dart' show CommonDatabase, ResultSet;
import 'package:sqlite3/sqlite3.dart';

import '../uploads/upload_fakes.dart';

/// Secure storage that does not answer.
class _NoAnswer extends DatabaseKeyStore {
  @override
  Future<String?> read() async => throw StateError('locked');
}

/// A connection on which every statement that is executed fails, as sqlite3 reports it.
class _Refuses implements CommonDatabase {
  @override
  ResultSet select(String sql, [List<Object?> parameters = const []]) => ResultSet(
    ['cipher'],
    null,
    [
      ['chacha20'],
    ],
  );

  @override
  void execute(String sql, [List<Object?> parameters = const []]) => throw SqliteException(
    extendedResultCode: 26,
    message: 'file is not a database',
    operation: 'executing',
    causingStatement: sql,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const name = 'سامر الخطيب';
  const latinName = 'Samer Alkhatib';
  final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, ...utf8.encode('IMAGE-CONTENT')]);
  late Directory folder;
  late Directory images;
  late DatabaseFiles files;
  final keys = DatabaseKeyStore();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    folder = Directory.systemTemp.createTempSync('encrypted_');
    images = Directory('${folder.path}/uploads')..createSync();
    files = DatabaseFiles(folder.path);
    addTearDown(() => folder.deleteSync(recursive: true));
  });

  Set<String> databaseFiles() => {
    for (final file in folder.listSync().whereType<File>()) file.uri.pathSegments.last,
  };

  /// Whether any file of the database holds [text], or the JPEG's bytes.
  bool anyFileHas(List<int> bytes) {
    final wanted = latin1.decode(bytes);
    return folder
        .listSync(recursive: true)
        .whereType<File>()
        .any((file) => latin1.decode(file.readAsBytesSync()).contains(wanted));
  }

  /// The plain database of schema version 2, with a draft and a waiting image, as a phone in
  /// use leaves it: the last writes are still in its write-ahead log.
  void leavePlainDatabase({void Function()? beforeClose}) {
    File('${images.path}/key-1.jpg').writeAsBytesSync(jpeg);
    final raw = sqlite3.open(files.plain)
      ..execute('PRAGMA journal_mode = WAL')
      ..execute(
        'CREATE TABLE "diagnosis_drafts" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
        '"student_id" INTEGER NULL, "patient_id" INTEGER NOT NULL, '
        '"server_diagnosis_id" INTEGER NULL, "payload" TEXT NOT NULL, '
        '"updated_at" INTEGER NOT NULL, '
        '"synced" INTEGER NOT NULL DEFAULT 0 CHECK ("synced" IN (0, 1)))',
      )
      ..execute(
        'CREATE TABLE "upload_queue" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
        '"user_id" INTEGER NULL, "local_path" TEXT NOT NULL, "kind" TEXT NOT NULL, '
        '"patient_id" INTEGER NOT NULL, "owner" TEXT NOT NULL, '
        '"idempotency_key" TEXT NOT NULL UNIQUE, "state" TEXT NOT NULL DEFAULT \'pending\', '
        '"attempts" INTEGER NOT NULL DEFAULT 0, "next_attempt_at" INTEGER NULL, '
        '"server_media_id" INTEGER NULL, '
        '"released" INTEGER NOT NULL DEFAULT 0 CHECK ("released" IN (0, 1)), '
        '"created_at" INTEGER NOT NULL)',
      )
      ..execute(
        'CREATE TABLE "cached_lookups" ("key" TEXT NOT NULL, "version" TEXT NULL, '
        '"payload" TEXT NOT NULL, "fetched_at" INTEGER NOT NULL, PRIMARY KEY ("key"))',
      )
      ..execute('PRAGMA user_version = 2')
      ..execute(
        'INSERT INTO diagnosis_drafts (student_id, patient_id, payload, updated_at) '
        'VALUES (7, 51, ?, 1766300000)',
        ['{"name":"$name $latinName"}'],
      )
      ..execute(
        'INSERT INTO upload_queue (user_id, local_path, kind, patient_id, owner, '
        "idempotency_key, created_at) VALUES (7, ?, 'xray', 51, '{}', 'key-1', 1766300000)",
        ['${images.path}/key-1.jpg'],
      );
    beforeClose?.call();
    raw.close();
  }

  Future<AppDatabase> open(String key) async {
    final db = AppDatabase(
      NativeDatabase(File(files.encrypted), setup: unlockWith(key)),
      plainImages: () async => images,
    );
    return db;
  }

  /// Starts the app: prepares the files and opens the database.
  Future<({AppDatabase db, bool lost})> start() async {
    final (:key, :lost) = await prepareEncryptedDatabase(files, keys);
    final db = await open(key);
    await db.customSelect('SELECT 1').get();
    return (db: db, lost: lost);
  }

  Future<void> expectAllMoved(AppDatabase db) async {
    final draft = await db.select(db.diagnosisDrafts).getSingle();
    expect((draft.studentId, draft.patientId), (7, 51));
    expect(draft.payload, contains(name));
    final row = await db.select(db.uploadQueue).getSingle();
    expect((row.idempotencyKey, row.userId, row.state), ('key-1', 7, UploadState.pending));
    expect(await imageIn(db, row.id), jpeg);
  }

  test('a plain database is moved with every row and image, and is gone', () async {
    leavePlainDatabase();
    expect(anyFileHas(utf8.encode(latinName)), isTrue);

    final (:db, :lost) = await start();
    await expectAllMoved(db);
    await db.validateDatabaseSchema();
    await db.close();

    expect(lost, isFalse);
    expect(databaseFiles(), {'spu_dental.enc.sqlite'});
    expect(images.existsSync(), isFalse);
    for (final text in [name, latinName, 'IMAGE-CONTENT', 'SQLite format 3']) {
      expect(anyFileHas(utf8.encode(text)), isFalse, reason: text);
    }
    expect(anyFileHas(jpeg.sublist(0, 4)), isFalse);

    final again = await start();
    expect(again.lost, isFalse);
    await expectAllMoved(again.db);
    await again.db.close();
  });

  test('what is still in the plain write-ahead log is moved too', () async {
    // As after a crash: the files as they were while the connection was open.
    final crashed = Directory('${folder.path}/crashed')..createSync();
    leavePlainDatabase(
      beforeClose: () {
        expect(File('${files.plain}-wal').lengthSync(), greaterThan(0));
        for (final suffix in ['', '-wal']) {
          File('${files.plain}$suffix').copySync('${crashed.path}/spu_dental.sqlite$suffix');
        }
      },
    );
    files = DatabaseFiles(crashed.path);

    final (:db, lost: _) = await start();
    await expectAllMoved(db);
    await db.close();
  });

  group('a move that stops half way loses nothing', () {
    test('before the copy is complete', () async {
      leavePlainDatabase();
      File(files.copy).writeAsBytesSync([1, 2, 3]);

      final (:db, :lost) = await start();
      expect(lost, isFalse);
      await expectAllMoved(db);
      await db.close();
      expect(databaseFiles(), {'spu_dental.enc.sqlite'});
    });

    test('after the copy took its place, before the plain file was deleted', () async {
      leavePlainDatabase();
      final plain = File(files.plain).readAsBytesSync();
      await prepareEncryptedDatabase(files, keys);
      File(files.plain).writeAsBytesSync(plain);

      final (:db, :lost) = await start();
      expect(lost, isFalse);
      await expectAllMoved(db);
      await db.close();
      expect(File(files.plain).existsSync(), isFalse);
    });

    test('between two images', () async {
      leavePlainDatabase();
      final first = await start();
      // The state after the row was written and before its file was deleted.
      images.createSync();
      File('${images.path}/key-1.jpg').writeAsBytesSync(jpeg);
      await first.db.close();

      final (:db, lost: _) = await start();
      await expectAllMoved(db);
      await db.close();
      expect(images.existsSync(), isFalse);
    });
  });

  test('a row whose image file is gone keeps its place without an image', () async {
    leavePlainDatabase();
    File('${images.path}/key-1.jpg').deleteSync();

    final (:db, lost: _) = await start();
    final row = await db.select(db.uploadQueue).getSingle();
    expect(row.localPath, isEmpty);
    expect(await imageIn(db, row.id), isNull);
    await db.close();
  });

  // The folder of an iOS app has another path after an update of the app.
  test('an image is found by its name when the folder has another path now', () async {
    leavePlainDatabase();
    final raw = sqlite3.open(files.plain)
      ..execute('UPDATE upload_queue SET local_path = ?', [
        '/var/mobile/Containers/Data/Application/OLD/Library/Application Support/uploads/key-1.jpg',
      ]);
    raw.close();

    final (:db, lost: _) = await start();
    await expectAllMoved(db);
    expect((await db.select(db.uploadQueue).getSingle()).localPath, isEmpty);
    await db.close();
    expect(images.existsSync(), isFalse);
  });

  test('a damaged plain database is deleted, not kept in plain form', () async {
    // No SQLite file, but with what it held still readable in it.
    File(files.plain).writeAsBytesSync(utf8.encode('$latinName ' * 500));
    for (final suffix in ['-wal', '-shm', '-journal']) {
      File('${files.plain}$suffix').writeAsBytesSync(utf8.encode(latinName));
    }

    final (:db, :lost) = await start();
    expect(lost, isTrue);
    expect(await db.select(db.diagnosisDrafts).get(), isEmpty);
    await db.close();
    expect(databaseFiles(), {'spu_dental.enc.sqlite'});
    expect(anyFileHas(utf8.encode(latinName)), isFalse);

    final next = await start();
    expect(next.lost, isFalse);
    await next.db.close();
  });

  group('an error of the database does not hold the key', () {
    final key = 'ab' * 32;
    Matcher withoutKey(int code) => throwsA(
      isA<SqliteException>()
          .having((e) => e.resultCode, 'resultCode', code)
          .having((e) => e.message, 'message', isNotEmpty)
          .having((e) => '$e', 'text', isNot(contains(key))),
    );

    test('when the key is given', () {
      expect(() => unlockWith(key)(_Refuses()), withoutKey(26));
    });

    test('when a copy is encrypted', () {
      final other = sqlite3.open(files.plain)
        ..execute('CREATE TABLE t (a)')
        ..execute('BEGIN EXCLUSIVE');
      final raw = sqlite3.open(files.plain);
      try {
        expect(() => encryptWith(key)(raw), withoutKey(5)); // SQLITE_BUSY
      } finally {
        raw.close();
        other.close();
      }
    });
  });

  test('a new image and draft are not readable in the file or its log', () async {
    final (:db, lost: _) = await start();
    await db.customStatement('PRAGMA journal_mode = WAL');
    final source = File('${folder.path}/picked')..writeAsBytesSync([1]);
    final queue = UploadQueueRepository(
      database: db,
      userId: () async => 7,
      compressor: ImageCompressor(encoder: _WritesJpeg(jpeg)),
    );
    final item = await queue.enqueue(
      userId: 7,
      sourcePath: source.path,
      kind: UploadKind.xray,
      patientId: 51,
      owner: const UploadOwner('step', 1),
    );
    await db
        .into(db.diagnosisDrafts)
        .insert(
          DiagnosisDraftsCompanion.insert(
            studentId: const Value(7),
            patientId: 51,
            payload: latinName,
            updatedAt: DateTime(2026),
          ),
        );

    expect(await imageIn(db, item.id), jpeg);
    expect(anyFileHas(utf8.encode(latinName)), isFalse);
    expect(anyFileHas(utf8.encode('IMAGE-CONTENT')), isFalse);
    await db.close();
  });

  group('a key that is lost', () {
    for (final (title, change) in [
      ('gone', () => const FlutterSecureStorage().deleteAll()),
      (
        'another one',
        () => const FlutterSecureStorage().write(
          key: DatabaseKeyStore.storageKey,
          value: 'ab' * 32,
        ),
      ),
      (
        'damaged',
        () => const FlutterSecureStorage().write(key: DatabaseKeyStore.storageKey, value: "x'; --"),
      ),
    ]) {
      test('$title: the app starts empty, says so once, and goes on', () async {
        leavePlainDatabase();
        await (await start()).db.close();
        await change();

        final (:db, :lost) = await start();
        expect(lost, isTrue);
        expect(await db.select(db.diagnosisDrafts).get(), isEmpty);
        await db.close();
        expect(databaseFiles(), {'spu_dental.enc.sqlite', 'spu_dental.unreadable.sqlite'});

        final next = await start();
        expect(next.lost, isFalse);
        await next.db.close();
      });
    }
  });

  test('secure storage that does not answer changes nothing', () async {
    leavePlainDatabase();
    final (:db, lost: _) = await start();
    await db.close();
    final before = File(files.encrypted).readAsBytesSync();

    await expectLater(prepareEncryptedDatabase(files, _NoAnswer()), throwsStateError);

    expect(File(files.encrypted).readAsBytesSync(), before);
    final again = await start();
    await expectAllMoved(again.db);
    await again.db.close();
  });

  test('the key is random, kept in secure storage and nowhere else', () async {
    final first = await keys.create();
    expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(await keys.read(), first);
    expect(await keys.create(), isNot(first));
  });
}

class _WritesJpeg implements ImageEncoder {
  const _WritesJpeg(this.bytes);

  final Uint8List bytes;

  @override
  Future<int> encode({
    required String source,
    required String target,
    required int maxSide,
    required int quality,
  }) async {
    await File(target).writeAsBytes(bytes);
    return bytes.length;
  }
}
