import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/logged_in_user.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';

import '../api/test_tokens.dart';
import 'upload_fakes.dart';

void main() {
  const userA = 7;
  late Directory temp;
  late InMemoryTokenStore tokens;
  Future<int?> user() async => userIdOfToken((await tokens.read())?.access);
  late AppDatabase db;
  late UploadQueueRepository queue;
  late int keys;
  const step = UploadOwner('step', 12);

  setUp(() {
    tokens = InMemoryTokenStore(tokensOf(userA));
    temp = Directory.systemTemp.createTempSync('queue_');
    db = AppDatabase(NativeDatabase.memory());
    keys = 0;
    queue = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
      clock: () => DateTime.utc(2026, 12, 11, 9),
      newKey: () => 'key-${++keys}',
    );
  });

  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });

  test('a picked photo is compressed into app storage and queued with its own key', () async {
    final picked = pickedPhoto(temp);

    final item = await queue.enqueue(
      userId: userA,
      sourcePath: picked.path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );

    expect(item.state, UploadState.pending);
    expect(item.isWaiting, isTrue);
    expect((await imageIn(db, item.id))!.length, lessThanOrEqualTo(defaultMaxUploadBytes));
    expect(picked.existsSync(), isTrue, reason: 'only UploadService deletes the picker copy');
    final row = await db.select(db.uploadQueue).getSingle();
    expect(row.idempotencyKey, 'key-1');
    expect(row.owner, '{"kind":"step","id":12}');
  });

  test('an owner is read back as it was stored', () {
    for (final owner in const [step, UploadOwner('maintenance_round', 12, part: 2)]) {
      expect(UploadOwner.parse(owner.key), owner);
    }
    // Stored by versions before the part.
    expect(step.key, '{"kind":"step","id":12}');
    expect(UploadOwner.parse('x'), isNull);
    expect(UploadOwner.parse('[1]'), isNull);
  });

  test('every item gets a different idempotency key', () async {
    final real = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024)),
    );
    for (var i = 0; i < 3; i++) {
      await real.enqueue(
        userId: userA,
        sourcePath: pickedPhoto(temp).path,
        kind: UploadKind.xray,
        patientId: 4,
        owner: step,
      );
    }
    final rows = await db.select(db.uploadQueue).get();
    expect(rows.map((r) => r.idempotencyKey).toSet(), hasLength(3));
    expect(rows.first.idempotencyKey, hasLength(32));
  });

  test('watchOwner shows the items of one record in order, and each change', () async {
    final seen = <List<UploadState>>[];
    final subscription = queue
        .watchOwner(step)
        .listen((items) => seen.add(items.map((i) => i.state).toList()));
    addTearDown(subscription.cancel);

    final first = await queue.enqueue(
      userId: userA,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );
    await queue.enqueue(
      userId: userA,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: const UploadOwner('diagnosis', 12),
    );
    await queue.enqueue(
      userId: userA,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.xray,
      patientId: 4,
      owner: step,
    );
    await pumpEventQueue();

    expect(seen.last, [UploadState.pending, UploadState.pending]);
    final items = await queue.watchOwner(step).first;
    expect(items.map((i) => i.kind), [UploadKind.photo, UploadKind.xray]);
    expect(items.first.id, first.id);
    expect(items.first.isWaiting, isTrue);
  });

  test('an image that cannot be compressed is not queued', () async {
    final tooBig = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(500 * 1024 * 1024)),
    );

    await expectLater(
      tooBig.enqueue(
        userId: userA,
        sourcePath: pickedPhoto(temp).path,
        kind: UploadKind.photo,
        patientId: 4,
        owner: step,
      ),
      throwsA(isA<ImageCompressionException>()),
    );
    expect(await db.select(db.uploadQueue).get(), isEmpty);
  });

  test('remove deletes a waiting item and its file', () async {
    final item = await queue.enqueue(
      userId: userA,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );

    await queue.remove(item.id);

    expect(await db.select(db.uploadQueue).get(), isEmpty);
    expect(await imageIn(db, item.id), isNull);
  });

  group('a phone two users share', () {
    const userB = 8;

    Future<UploadItem> pick({int userId = userA, UploadOwner owner = step}) => queue.enqueue(
      userId: userId,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    Future<void> set(int id, UploadQueueCompanion values) =>
        (db.update(db.uploadQueue)..where((t) => t.id.equals(id))).write(values);

    Future<void> uploaded(int id, int mediaId) => set(
      id,
      UploadQueueCompanion(state: const Value(UploadState.uploaded), serverMediaId: Value(mediaId)),
    );

    test('each sees their own images of the same record only', () async {
      final a = await pick();
      final b = await pick(userId: userB);

      expect((await queue.watchOwner(step).first).map((i) => i.id), [a.id]);
      await tokens.save(tokensOf(userB));
      expect((await queue.watchOwner(step).first).map((i) => i.id), [b.id]);
      await tokens.clear();
      expect(await queue.watchOwner(step).first, isEmpty);
    });

    test('a list left open turns empty for the next user', () async {
      final a = await pick();
      final seen = <List<int>>[];
      final open = queue
          .watchOwner(step)
          .listen((items) => seen.add([for (final item in items) item.id]));
      addTearDown(open.cancel);
      await pumpEventQueue();
      expect(seen, [
        [a.id],
      ]);

      await tokens.save(tokensOf(userB));
      await uploaded(a.id, 70);
      await pumpEventQueue();

      expect(seen.last, isEmpty);
    });

    test('nobody can retry or remove the image of somebody else', () async {
      final a = await pick();
      await set(a.id, const UploadQueueCompanion(state: Value(UploadState.failed)));
      await tokens.save(tokensOf(userB));

      await queue.retry(a.id);
      await queue.remove(a.id);

      final row = await db.select(db.uploadQueue).getSingle();
      expect(row.state, UploadState.failed);
      expect(await imageIn(db, a.id), isNotNull);
    });

    test('an image is unsent until its record is submitted, also when uploaded', () async {
      expect(await queue.hasUnsent(userA), isFalse);
      final a = await pick();
      expect(await queue.hasUnsent(userA), isTrue);
      expect(await queue.hasUnsent(userB), isFalse);

      await uploaded(a.id, 70);
      expect(await queue.hasUnsent(userA), isTrue);
      await queue.deleteReleased();
      expect((await queue.watchOwner(step).first).single.mediaId, 70);

      await queue.release([70]);
      expect(await queue.hasUnsent(userA), isFalse);
      // The open screen still has it; the logout deletes it.
      expect(await queue.watchOwner(step).first, hasLength(1));
      await queue.deleteReleased();
      expect(await db.select(db.uploadQueue).get(), isEmpty);
    });

    test('an image the server refused is unsent, and stays', () async {
      final a = await pick();
      await set(a.id, const UploadQueueCompanion(state: Value(UploadState.failed)));
      expect(await queue.hasUnsent(userA), isTrue);
      await queue.deleteReleased();
      expect(await imageIn(db, a.id), isNotNull);
    });

    test('an uploaded image the user took off is not unsent any more', () async {
      final a = await pick();
      await uploaded(a.id, 70);
      await queue.remove(a.id);
      expect(await queue.watchOwner(step).first, hasLength(1));
      expect(await queue.hasUnsent(userA), isFalse);
    });

    test('a form closed unfinished gets back what was neither submitted nor taken off', () async {
      const chair = UploadOwner('maintenance_round', 12, part: 2);
      final left = await pick(owner: chair);
      await pick(owner: const UploadOwner('step', 12));
      await pick(userId: userB, owner: chair);
      final submitted = await pick(owner: chair);
      await uploaded(submitted.id, 70);
      await queue.release([70]);
      final takenOff = await pick(owner: chair);
      await uploaded(takenOff.id, 71);
      await queue.remove(takenOff.id);

      final back = (await queue.watchUnsent('maintenance_round').first).single;
      expect(back.id, left.id);
      expect(back.owner, chair);
    });

    test('kept lists what hasUnsent counts, and drop takes it off, uploaded or not', () async {
      final waiting = await pick();
      final done = await pick();
      await uploaded(done.id, 70);
      final other = await pick(userId: userB);
      expect((await queue.kept(userA)).map((k) => k.item.id), [waiting.id, done.id]);
      expect(await queue.imageOf(waiting.id), isNotNull);
      expect(await queue.imageOf(other.id), isNull, reason: 'not the picture of B');

      await queue.drop(other.id);
      await queue.drop(waiting.id);
      await queue.drop(done.id);

      expect(await queue.kept(userA), isEmpty);
      expect(await queue.hasUnsent(userA), isFalse);
      expect((await db.select(db.uploadQueue).getSingle()).id, other.id);
      expect((await db.select(db.uploadImages).getSingle()).uploadId, other.id);
    });

    test('retry does not send an uploaded image again', () async {
      final a = await pick();
      await uploaded(a.id, 70);
      await queue.retry(a.id);
      expect((await db.select(db.uploadQueue).getSingle()).state, UploadState.uploaded);
    });

    test('an image without a user is listed; one user can take it over or delete it', () async {
      final mine = await pick();
      final gone = await pick();
      for (final id in [mine.id, gone.id]) {
        await set(
          id,
          const UploadQueueCompanion(userId: Value(null), state: Value(UploadState.failed)),
        );
      }
      final kept = await queue.kept(userB);
      expect(kept.map((k) => k.item.id), [mine.id, gone.id]);
      expect(kept.every((k) => !k.hasUser), isTrue);
      expect(await queue.imageOf(mine.id), isNull, reason: 'whose picture is not known');

      await queue.claim(mine.id);
      await queue.drop(gone.id);

      final row = await db.select(db.uploadQueue).getSingle();
      expect((row.id, row.userId, row.state), (mine.id, userA, UploadState.pending));
      expect((await queue.watchOwner(step).first).single.id, mine.id);

      await tokens.save(tokensOf(userB));
      await queue.claim(mine.id);
      expect((await db.select(db.uploadQueue).getSingle()).userId, userA);
    });

    test('a submission answered after the logout still releases its images', () async {
      final a = await pick();
      await uploaded(a.id, 70);
      await tokens.save(tokensOf(userB));
      await queue.release([70]);
      expect(await queue.hasUnsent(userA), isFalse);
    });

    test('an image without a user (version 1) is not shown, counted or deleted', () async {
      final a = await pick();
      await set(
        a.id,
        const UploadQueueCompanion(
          userId: Value(null),
          state: Value(UploadState.uploaded),
          serverMediaId: Value(70),
          released: Value(true),
        ),
      );

      expect(await queue.watchOwner(step).first, isEmpty);
      expect(await queue.hasUnsent(userA), isFalse);
      await queue.remove(a.id);
      await queue.deleteReleased();
      expect(await db.select(db.uploadQueue).get(), hasLength(1));
      expect(await imageIn(db, a.id), isNotNull);
    });
  });
}
