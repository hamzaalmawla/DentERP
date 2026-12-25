import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/logged_in_user.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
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
  const userA = 7;
  late Directory temp;
  late InMemoryTokenStore tokens;
  Future<int?> user() async => userIdOfToken((await tokens.read())?.access);
  late MediaServer server;
  late AuthSessionEvents events;
  late ApiClient api;
  late DateTime now;
  late List<AppDatabase> databases;
  late List<UploadSender> senders;

  setUp(() {
    tokens = InMemoryTokenStore(tokensOf(userA));
    temp = Directory.systemTemp.createTempSync('sender_');
    server = MediaServer();
    events = AuthSessionEvents();
    now = DateTime.utc(2026, 12, 11, 9);
    databases = [];
    senders = [];
    api = ApiClient(
      createApiDio(
        baseUrl: 'http://api.test/api/v1/',
        tokenStore: tokens,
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
    final sender = UploadSender(database: db, api: api, userId: user, clock: () => now);
    senders.add(sender);
    return sender;
  }

  Future<UploadItem> enqueue(
    AppDatabase db, {
    String key = 'key-1',
    int patientId = 4,
    int userId = userA,
  }) =>
      UploadQueueRepository(
        database: db,
        userId: user,
        compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
        clock: () => now,
        newKey: () => key,
      ).enqueue(
        userId: userId,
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
    expect(await imageIn(db, item.id), isNull);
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
    expect(await imageIn(db, item.id), isNull);
  });

  test('an image still in a file of an earlier version is sent, with its key', () async {
    final db = openDatabase();
    final item = await enqueue(db, key: 'old-key');
    await db.delete(db.uploadImages).go();
    final file = pickedPhoto(temp, 'old.jpg');
    await db.update(db.uploadQueue).write(UploadQueueCompanion(localPath: Value(file.path)));

    await senderOn(db).wake();

    expect((await rowOf(db, item.id)).state, UploadState.uploaded);
    expect(server.keys, ['old-key']);
    expect(file.existsSync(), isFalse);
  });

  test('an image that is gone fails, and nothing is sent', () async {
    final db = openDatabase();
    final item = await enqueue(db);
    await db.delete(db.uploadImages).go();

    await senderOn(db).wake();

    expect((await rowOf(db, item.id)).state, UploadState.failed);
    expect(server.keys, isEmpty);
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
    expect(await imageIn(db, item.id), isNotNull);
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

  group('a phone two users share', () {
    const userB = 8;

    /// Who each key was sent as.
    Map<String, int?> sentAs() => {
      for (final request in server.adapter.to('media/'))
        request.headers['Idempotency-Key'] as String: userIdOfToken(
          (request.headers['Authorization'] as String).substring('Bearer '.length),
        ),
    };

    test('user B sends none of the images of user A; they go when A logs in again', () async {
      final db = openDatabase();
      final a = await enqueue(db, key: 'a');
      final b = await enqueue(db, key: 'b', userId: userB);
      final sender = senderOn(db);

      await tokens.save(tokensOf(userB));
      await sender.start();
      await sender.wake(now: true);
      expect(sentAs(), {'b': userB});
      expect((await rowOf(db, a.id)).state, UploadState.pending);
      expect((await rowOf(db, a.id)).attempts, 0);
      expect(await imageIn(db, a.id), isNotNull);
      expect((await rowOf(db, b.id)).state, UploadState.uploaded);

      await tokens.save(tokensOf(userA));
      await sender.wake(now: true);
      expect(sentAs(), {'b': userB, 'a': userA});
      expect((await rowOf(db, a.id)).state, UploadState.uploaded);
    });

    test('with nobody logged in nothing is sent', () async {
      final db = openDatabase();
      await enqueue(db);
      await tokens.clear();
      await senderOn(db).wake(now: true);
      expect(server.keys, isEmpty);
    });

    test('a change of user in the middle of a run stops before the next image', () async {
      final db = openDatabase();
      await enqueue(db, key: 'a1');
      final second = await enqueue(db, key: 'a2');
      await enqueue(db, key: 'b1', userId: userB);
      server.next.add((_) {
        // User A logged out, and B in, while the first image was on its way.
        tokens.save(tokensOf(userB)).ignore();
        return const FakeResponse(201, {'id': 101});
      });

      await senderOn(db).wake();

      expect(sentAs(), {'a1': userA, 'b1': userB});
      expect((await rowOf(db, second.id)).state, UploadState.pending);
      expect((await rowOf(db, second.id)).attempts, 0);
    });

    test('an image on its way when its user logs out keeps its answer', () async {
      final db = openDatabase();
      final a = await enqueue(db, key: 'a');
      server.next.add((_) {
        tokens.clear().ignore();
        return const FakeResponse(201, {'id': 101});
      });

      await senderOn(db).wake();

      final row = await rowOf(db, a.id);
      expect(row.state, UploadState.uploaded);
      expect(row.serverMediaId, 101);
      expect(row.released, isFalse);
    });

    test('an image whose user logs out just before it leaves waits as if never tried', () async {
      final db = openDatabase();
      final a = await enqueue(db, key: 'a');
      var reads = 0;
      final sender = UploadSender(
        database: db,
        api: api,
        // The user is still there at both checks, and gone when the request leaves.
        userId: () async {
          if (++reads == 2) await tokens.save(tokensOf(userB));
          return reads <= 2 ? userA : userB;
        },
        clock: () => now,
      );
      senders.add(sender);

      await sender.wake();

      expect(server.keys, isEmpty);
      final row = await rowOf(db, a.id);
      expect(row.state, UploadState.pending);
      expect(row.attempts, 0);
      expect(row.nextAttemptAt, isNull);
    });

    test('an image without a user (version 1) is never sent', () async {
      final db = openDatabase();
      final a = await enqueue(db);
      await (db.update(
        db.uploadQueue,
      )..where((t) => t.id.equals(a.id))).write(const UploadQueueCompanion(userId: Value(null)));

      final sender = senderOn(db);
      await sender.start();
      await sender.wake(now: true);

      expect(server.keys, isEmpty);
      expect((await rowOf(db, a.id)).state, UploadState.pending);
      expect(await imageIn(db, a.id), isNotNull);
    });

    test('a user who logs in while a run is ending is not forgotten', () async {
      final db = openDatabase();
      await enqueue(db, key: 'a');
      await enqueue(db, key: 'b', userId: userB);
      final sender = senderOn(db);

      final first = sender.wake();
      while (server.keys.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      await tokens.save(tokensOf(userB));
      await Future.wait([first, sender.wake(now: true)]);

      expect(sentAs(), {'a': userA, 'b': userB});
    });
  });
}
