import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';

import '../api/fake_adapter.dart';
import 'upload_fakes.dart';

/// A fake POST /media/: answers [next] (then 201 with a new id), and remembers each key.
class MediaServer {
  final List<String> keys = [];
  final List<FakeResponse Function(RequestOptions)> next = [];
  bool offline = false;
  int _id = 100;

  late final FakeAdapter adapter = FakeAdapter((options) async {
    if (offline) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }
    keys.add(options.headers['Idempotency-Key'] as String);
    if (next.isNotEmpty) return next.removeAt(0)(options);
    return FakeResponse(201, {'id': ++_id, 'kind': 'photo'});
  });
}

void main() {
  late Directory temp;
  late MediaServer server;
  late AuthSessionEvents events;
  late ApiClient api;
  late DateTime now;
  late List<AppDatabase> databases;
  late List<UploadSender> senders;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('sender_');
    server = MediaServer();
    events = AuthSessionEvents();
    now = DateTime.utc(2026, 12, 11, 9);
    databases = [];
    senders = [];
    api = ApiClient(
      createApiDio(
        baseUrl: 'http://api.test/api/v1/',
        tokenStore: InMemoryTokenStore(const AuthTokens(access: 'a', refresh: 'r')),
        sessionEvents: events,
        activeRole: () => null,
        language: () => 'ar',
        adapter: server.adapter,
      ),
    );
  });

  tearDown(() async {
    for (final sender in senders) {
      sender.dispose();
    }
    for (final db in databases) {
      await db.close();
    }
    await events.close();
    temp.deleteSync(recursive: true);
  });

  /// A database in a file, so a test can close the app and open it again.
  AppDatabase openDatabase() {
    final db = AppDatabase(NativeDatabase(File('${temp.path}/app.sqlite')));
    databases.add(db);
    return db;
  }

  UploadSender senderOn(AppDatabase db) {
    final sender = UploadSender(database: db, api: api, clock: () => now);
    senders.add(sender);
    return sender;
  }

  Future<UploadItem> enqueue(AppDatabase db, {String key = 'key-1', int patientId = 4}) =>
      UploadQueueRepository(
        database: db,
        compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
        storageDirectory: () async => temp,
        clock: () => now,
        newKey: () => key,
      ).enqueue(
        sourcePath: pickedPhoto(temp).path,
        kind: UploadKind.photo,
        patientId: patientId,
        owner: const UploadOwner('step', 12),
      );

  Future<UploadQueueItem> rowOf(AppDatabase db, int id) =>
      (db.select(db.uploadQueue)..where((t) => t.id.equals(id))).getSingle();

  test('sends the photo with its key, keeps the media id and deletes the local file', () async {
    final db = openDatabase();
    final item = await enqueue(db);

    await senderOn(db).wake();

    final row = await rowOf(db, item.id);
    expect(row.state, UploadState.uploaded);
    expect(row.serverMediaId, 101);
    expect(row.attempts, 1);
    expect(File(item.localPath).existsSync(), isFalse);
    expect(server.keys, ['key-1']);
    final form = server.adapter.to('media/').single.data as FormData;
    expect(Map.fromEntries(form.fields), {'kind': 'photo', 'patient_id': '4'});
  });

  test('a fault photo (no patient) is sent without a patient_id', () async {
    final db = openDatabase();
    final item = await enqueue(db, patientId: noPatientId);

    await senderOn(db).wake();

    expect((await rowOf(db, item.id)).state, UploadState.uploaded);
    final form = server.adapter.to('media/').single.data as FormData;
    expect(Map.fromEntries(form.fields), {'kind': 'photo'});
  });

  test('retries with back-off after a network error and reuses the same Idempotency-Key', () async {
    final db = openDatabase();
    final item = await enqueue(db, key: 'same-key');
    final sender = senderOn(db);

    server.offline = true;
    await sender.wake();
    var row = await rowOf(db, item.id);
    expect(row.state, UploadState.pending);
    expect(row.attempts, 1);
    expect(row.nextAttemptAt!.isAtSameMomentAs(now.add(const Duration(seconds: 10))), isTrue);

    // Not due yet: nothing is sent.
    server.offline = false;
    now = now.add(const Duration(seconds: 5));
    await sender.wake();
    expect(server.keys, isEmpty);

    // The server got the file but the answer was lost (a 502 from the proxy).
    now = now.add(const Duration(seconds: 5));
    server.next.add((_) => const FakeResponse(502));
    await sender.wake();
    row = await rowOf(db, item.id);
    expect(row.attempts, 2);
    expect(row.nextAttemptAt!.isAtSameMomentAs(now.add(const Duration(seconds: 20))), isTrue);

    now = now.add(const Duration(seconds: 20));
    await sender.wake();
    row = await rowOf(db, item.id);
    expect(row.state, UploadState.uploaded);
    expect(server.keys, ['same-key', 'same-key']);
    expect(File(item.localPath).existsSync(), isFalse);
  });

  test('back-off doubles from 10 seconds up to 30 minutes', () {
    expect(UploadSender.backoff(1), const Duration(seconds: 10));
    expect(UploadSender.backoff(2), const Duration(seconds: 20));
    expect(UploadSender.backoff(4), const Duration(seconds: 80));
    expect(UploadSender.backoff(30), const Duration(minutes: 30));
  });

  test('a refusal the server will repeat marks the item failed and keeps the file', () async {
    final db = openDatabase();
    final item = await enqueue(db);
    server.next.add((_) => FakeResponse(400, errorBody('unsupported_file_type')));

    await senderOn(db).wake();

    final row = await rowOf(db, item.id);
    expect(row.state, UploadState.failed);
    expect(File(item.localPath).existsSync(), isTrue);
  });

  test('survives an app restart: an item cut off while uploading is sent at start', () async {
    final first = openDatabase();
    final item = await enqueue(first);
    // The app was closed while the item was on its way.
    await (first.update(first.uploadQueue)..where((t) => t.id.equals(item.id))).write(
      const UploadQueueCompanion(state: Value(UploadState.uploading), attempts: Value(1)),
    );
    await first.close();
    databases.remove(first);

    final reopened = openDatabase();
    await senderOn(reopened).start();

    final row = await rowOf(reopened, item.id);
    expect(row.state, UploadState.uploaded);
    expect(row.attempts, 2);
    expect(server.keys, ['key-1']);
  });

  test('items wait their turn: one run at a time, in the order they were picked', () async {
    final db = openDatabase();
    await enqueue(db, key: 'a');
    await enqueue(db, key: 'b');
    final sender = senderOn(db);

    await Future.wait([sender.wake(), sender.wake(), sender.wake()]);

    expect(server.keys, ['a', 'b']);
  });
}
