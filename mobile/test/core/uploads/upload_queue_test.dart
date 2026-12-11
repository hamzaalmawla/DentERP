import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';

import 'upload_fakes.dart';

void main() {
  late Directory temp;
  late Directory appStorage;
  late AppDatabase db;
  late UploadQueueRepository queue;
  late int keys;
  const step = UploadOwner('step', 12);

  setUp(() {
    temp = Directory.systemTemp.createTempSync('queue_');
    appStorage = Directory('${temp.path}/app')..createSync();
    db = AppDatabase(NativeDatabase.memory());
    keys = 0;
    queue = UploadQueueRepository(
      database: db,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
      storageDirectory: () async => appStorage,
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
      sourcePath: picked.path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );

    expect(item.state, UploadState.pending);
    expect(item.isWaiting, isTrue);
    expect(item.localPath, '${appStorage.path}/uploads/key-1.jpg');
    expect(File(item.localPath).lengthSync(), lessThanOrEqualTo(defaultMaxUploadBytes));
    expect(picked.existsSync(), isTrue, reason: 'the picker copy is not touched');
    final row = await db.select(db.uploadQueue).getSingle();
    expect(row.idempotencyKey, 'key-1');
    expect(row.owner, '{"kind":"step","id":12}');
  });

  test('every item gets a different idempotency key', () async {
    final real = UploadQueueRepository(
      database: db,
      compressor: ImageCompressor(encoder: FakeEncoder(1024)),
      storageDirectory: () async => appStorage,
    );
    for (var i = 0; i < 3; i++) {
      await real.enqueue(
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
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );
    await queue.enqueue(
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: const UploadOwner('diagnosis', 12),
    );
    await queue.enqueue(
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.xray,
      patientId: 4,
      owner: step,
    );
    await pumpEventQueue();

    expect(seen.last, [UploadState.pending, UploadState.pending]);
    final items = await queue.watchOwner(step).first;
    expect(items.map((i) => i.kind), [UploadKind.photo, UploadKind.xray]);
    expect((await queue.watchItem(first.id).first).isWaiting, isTrue);
  });

  test('an image that cannot be compressed is not queued', () async {
    final tooBig = UploadQueueRepository(
      database: db,
      compressor: ImageCompressor(encoder: FakeEncoder(500 * 1024 * 1024)),
      storageDirectory: () async => appStorage,
    );

    await expectLater(
      tooBig.enqueue(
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
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: 4,
      owner: step,
    );

    await queue.remove(item.id);

    expect(await db.select(db.uploadQueue).get(), isEmpty);
    expect(File(item.localPath).existsSync(), isFalse);
  });
}
