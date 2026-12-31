import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/core/uploads/image_bytes.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';
import 'package:spu_dental/features/student/diagnosis/model/draft_store.dart';
import 'package:spu_dental/features/student/diagnosis/model/local_draft.dart';

import '../../features/student/diagnosis/diagnosis_fixtures.dart';
import '../uploads/upload_fakes.dart';
import 'vault_fakes.dart';

/// Where [part] starts in [all]; -1 when it is not there.
int indexOf(List<int> all, List<int> part) {
  for (var i = 0; i + part.length <= all.length; i++) {
    var j = 0;
    while (j < part.length && all[i + j] == part[j]) {
      j++;
    }
    if (j == part.length) return i;
  }
  return -1;
}

/// POST /media/ that keeps what it was sent.
class _Server implements HttpClientAdapter {
  final List<List<int>> sent = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    sent.add([await for (final part in requestStream!) ...part]);
    return ResponseBody.fromString(
      '{"id": 55}',
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Keeps an image as it is.
class _SameBytes implements ImageBytes {
  @override
  Future<Uint8List> compress(String source) => throw UnimplementedError();

  @override
  Future<Uint8List> compressBytes(Uint8List bytes) async => bytes;

  @override
  Future<bool> hasRoomFor(int size) async => true;
}

/// What the browser keeps (ADR-7ZADWZVWJH4CF): with a cipher, as on the web.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const owner = UploadOwner('step', 1);
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('drafts', () {
    LocalDraft draftOf(int student, {int id = 12}) => LocalDraft.ofServer(
      aDiagnosis(id: id, filled: true).copyWith(studentId: student),
      aPatient(),
    ).copyWith(synced: false);
    DriftDiagnosisDraftStore store([int key = 1]) =>
        DriftDiagnosisDraftStore(db, cipher: FakeCipher(key));

    /// One draft of student 7 that the server does not have.
    Future<void> put() async {
      await store().saveAnswers(draftOf(7), wizardLookups);
      await store().update(7, 12, (draft) => draft.copyWith(synced: false));
    }

    test('the answers are not readable in the database, and open again', () async {
      await put();

      final row = await db.select(db.diagnosisDrafts).getSingle();
      expect(() => jsonDecode(row.payload), throwsFormatException);
      expect((await store().ofDiagnosis(7, 12))!.form, draftOf(7).form);
      expect(await store().hasNeeded(7), isTrue);
    });

    test('a row given to another student or diagnosis does not open', () async {
      await put();
      expect(await store().unsynced(7), hasLength(1));
      expect(await store().unsynced(8), isEmpty);
      await db.update(db.diagnosisDrafts).write(const DiagnosisDraftsCompanion(studentId: Value(8)));
      expect(await store().unsynced(8), isEmpty);
      expect(await store().ofDiagnosis(8, 12), isNull);
    });

    test('one of another key is neither shown nor deleted by the clean-up', () async {
      await put();

      expect(await store(2).unsynced(7), isEmpty);
      await store(2).deleteFinished();
      expect(await db.select(db.diagnosisDrafts).get(), hasLength(1));
    });
  });

  group('images', () {
    final photo = Uint8List.fromList(List.generate(50, (i) => i));
    late _Server server;

    setUp(() => server = _Server());

    UploadQueueRepository queue() => UploadQueueRepository(
      database: db,
      userId: () async => 7,
      compressor: ImageCompressor(encoder: FakeEncoder(1024)),
      images: _SameBytes(),
      cipher: FakeCipher(),
    );
    Future<void> send() async {
      final events = AuthSessionEvents();
      final dio = createApiDio(
        baseUrl: 'http://test/api/v1/',
        tokenStore: InMemoryTokenStore(tokensOf(7)),
        sessionEvents: events,
        activeRole: () => null,
        language: () => 'ar',
      )..httpClientAdapter = server;
      final sender = UploadSender(
        database: db,
        api: ApiClient(dio),
        userId: () async => 7,
        cipher: FakeCipher(),
      );
      await sender.wake(now: true);
      sender.dispose();
      dio.close();
      await events.close();
    }

    Future<UploadItem> add() => queue().enqueueBytes(
      userId: 7,
      bytes: photo,
      kind: UploadKind.photo,
      patientId: 3,
      owner: owner,
    );

    test('a waiting photo is sealed, and the server gets the photo itself', () async {
      await add();
      final kept = (await db.select(db.uploadImages).getSingle()).bytes;
      expect(indexOf(kept, photo), -1);

      await send();
      expect(indexOf(server.sent.single, photo), isNot(-1));
      expect(await db.select(db.uploadImages).get(), isEmpty);
    });

    test('a photo of a form that is finished, or dropped, leaves the browser', () async {
      final dropped = await add();
      expect(await queue().imageOf(dropped.id), photo, reason: 'its user can see which one it is');
      await queue().drop(dropped.id);
      expect(await db.select(db.uploadImages).get(), isEmpty);
      expect(await db.select(db.uploadQueue).get(), isEmpty);
      expect(await queue().hasUnsent(7), isFalse);

      await add();
      await send();
      await queue().release([55]);
      expect(await db.select(db.uploadImages).get(), isEmpty);
      expect(await queue().hasUnsent(7), isFalse);
      await queue().deleteReleased();
      expect(await db.select(db.uploadQueue).get(), isEmpty);
    });

    test('a photo moved to another row is not sent', () async {
      final first = await add();
      final second = await add();
      final bytes = (await (db.select(db.uploadImages)..where((t) => t.uploadId.equals(first.id)))
              .getSingle())
          .bytes;
      await (db.update(db.uploadImages)..where((t) => t.uploadId.equals(second.id))).write(
        UploadImagesCompanion(bytes: Value(bytes)),
      );

      await send();
      expect(server.sent, hasLength(1));
      expect((await queue().watchOwner(owner).first).last.isFailed, isTrue);
    });
  });

  group('a new key', () {
    late Directory folder;
    late FakeStorageState state;
    late List<LocalDataProblem> problems;

    AppDatabase open() => AppDatabase(
      NativeDatabase(File('${folder.path}/db')),
      state: state,
      onProblem: problems.add,
    );
    Future<int> rows(AppDatabase db) async =>
        (await db.select(db.diagnosisDrafts).get()).length +
        (await db.select(db.uploadQueue).get()).length +
        (await db.select(db.uploadImages).get()).length;
    Future<void> fill(AppDatabase db) async {
      await db.into(db.diagnosisDrafts).insert(
        DiagnosisDraftsCompanion.insert(
          patientId: 1,
          payload: 'secret-of-a-patient',
          updatedAt: DateTime(2026),
        ),
      );
      await db.into(db.uploadImages).insert(
        UploadImagesCompanion.insert(uploadId: const Value(1), bytes: Uint8List(9)),
      );
    }

    setUp(() {
      folder = Directory.systemTemp.createTempSync('new_key_');
      state = FakeStorageState();
      problems = [];
    });
    tearDown(() => folder.deleteSync(recursive: true));

    test('on an empty database says nothing, and what comes later stays', () async {
      var db = open();
      expect(await rows(db), 0);
      await fill(db);
      await db.close();

      db = open();
      expect(await rows(db), 2);
      await db.close();
      expect(problems, isEmpty);
      expect(state.firstLogin, isTrue, reason: 'the login still says that the phone is empty');
    });

    test('deletes what was there, says so once, and leaves nothing in the file', () async {
      state.keyIsNew = false;
      var db = open();
      await fill(db);
      await db.close();

      state.keyIsNew = true;
      db = open();
      expect(await rows(db), 0);
      await db.close();
      expect(problems, [LocalDataProblem.lost]);
      expect(state.firstLogin, isFalse, reason: 'it is not said twice');
      final file = File('${folder.path}/db').readAsBytesSync();
      expect(indexOf(file, utf8.encode('secret-of-a-patient')), -1);
    });

    test('that cannot be read deletes nothing and opens nothing', () async {
      state.keyIsNew = false;
      var db = open();
      await fill(db);
      await db.close();

      state.broken = true;
      db = open();
      await expectLater(rows(db), throwsA(anything));
      await db.close();
      expect(problems.toSet(), {LocalDataProblem.unavailable});

      state.broken = false;
      db = open();
      expect(await rows(db), 2);
      await db.close();
    });
  });

  test('the first login on empty storage says that no unsent work is here, once', () async {
    final state = FakeStorageState();
    final container = ProviderContainer(
      overrides: [storageStateProvider.overrideWithValue(state)],
    );
    addTearDown(container.dispose);
    final problems = container.read(localDataProblemProvider.notifier);

    await problems.checkAfterLogin();
    expect(container.read(localDataProblemProvider), LocalDataProblem.empty);
    expect(state.asked, 1, reason: 'the browser is asked to keep the storage');

    problems.dismiss();
    await problems.checkAfterLogin();
    expect(container.read(localDataProblemProvider), isNull);
  });
}
