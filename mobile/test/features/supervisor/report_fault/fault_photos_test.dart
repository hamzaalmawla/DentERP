import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/logged_in_user.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';
import 'package:spu_dental/core/uploads/upload_service.dart';
import 'package:spu_dental/features/supervisor/report_fault/model/fault_photos.dart';

import '../../../core/api/fake_adapter.dart';
import '../../../core/api/test_tokens.dart';
import '../../../core/uploads/upload_fakes.dart';

/// The fault photo on the real upload queue (P2.3b), with a fake POST /media/.
void main() {
  const userA = 7;
  late Directory temp;
  late InMemoryTokenStore tokens;
  Future<int?> user() async => userIdOfToken((await tokens.read())?.access);
  late AppDatabase db;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late FakePicker picker;
  late UploadQueueRepository queue;
  late UploadSender sender;
  late FaultPhotos photos;
  const owner = faultPhotosOwner;

  setUp(() {
    tokens = InMemoryTokenStore(tokensOf(userA));
    temp = Directory.systemTemp.createTempSync('fault_photos_');
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    adapter = FakeAdapter(
      (_) async => const FakeResponse(201, {'id': 501, 'kind': 'photo'}),
    );
    picker = FakePicker(pickedPhoto(temp).path);
    queue = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
    );
    sender = UploadSender(
      database: db,
      userId: user,
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: tokens,
          sessionEvents: events,
          activeRole: () => 'supervisor',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
    photos = QueuedFaultPhotos(
      service: UploadService(picker: picker, queue: queue, sender: sender),
      queue: queue,
    );
  });

  tearDown(() async {
    sender.dispose();
    await db.close();
    await events.close();
    temp.deleteSync(recursive: true);
  });

  test('a fault photo is queued as a photo with no patient and uploaded without one', () async {
    final item = await photos.pick(MediaSource.camera, owner);

    expect(picker.sources, [MediaSource.camera]);
    expect(item!.kind, UploadKind.photo);
    expect(item.patientId, noPatientId);
    final uploaded = await photos
        .watch(owner)
        .firstWhere((items) => items.single.isUploaded);
    expect(uploaded.single.mediaId, 501);
    final form = adapter.to('media/').single.data as FormData;
    expect(Map.fromEntries(form.fields), {'kind': 'photo'});
    expect(form.files.single.key, 'file');
  });

  test('a cancelled picker queues nothing', () async {
    picker.path = null;

    expect(await photos.pick(MediaSource.gallery, owner), isNull);
    expect(await photos.watch(owner).first, isEmpty);
  });

  test('one that was sent, or taken off once uploaded, does not come back', () async {
    Future<int> uploaded() async {
      await photos.pick(MediaSource.camera, owner);
      final items = await photos
          .watch(owner)
          .firstWhere((items) => items.isNotEmpty && items.last.isUploaded);
      return items.single.id;
    }

    await uploaded();
    await photos.release([501]);
    expect(await photos.watch(owner).first, isEmpty);

    adapter.handler = (_) async => const FakeResponse(201, {'id': 502});
    await photos.remove(await uploaded());
    expect(await photos.watch(owner).first, isEmpty);
    expect(await queue.hasUnsent(userA), isFalse);
  });

  test('a photo removed before it uploads leaves the queue', () async {
    // Queued straight on the queue, so the sender is not woken.
    final item = await queue.enqueue(
      userId: userA,
      sourcePath: pickedPhoto(temp).path,
      kind: UploadKind.photo,
      patientId: noPatientId,
      owner: owner,
    );

    await photos.remove(item.id);

    expect(await photos.watch(owner).first, isEmpty);
  });
}
