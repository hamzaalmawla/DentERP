import 'dart:io';
import 'dart:typed_data';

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

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
import 'upload_fakes.dart';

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
  late UploadService service;
  const owner = UploadOwner('diagnosis', 3);

  setUp(() {
    tokens = InMemoryTokenStore(tokensOf(userA));
    temp = Directory.systemTemp.createTempSync('service_');
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 55}));
    picker = FakePicker(pickedPhoto(temp).path);
    queue = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
      storageDirectory: () async => temp,
    );
    sender = UploadSender(
      database: db,
      userId: user,
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: tokens,
          sessionEvents: events,
          activeRole: () => null,
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
    service = UploadService(picker: picker, queue: queue, sender: sender);
  });

  tearDown(() async {
    sender.dispose();
    await db.close();
    await events.close();
    temp.deleteSync(recursive: true);
  });

  test('pick from the camera, queue, and the sender uploads it', () async {
    final item = await service.pickAndQueue(
      source: MediaSource.camera,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    expect(picker.sources, [MediaSource.camera]);
    expect(item!.isWaiting, isTrue);
    final uploaded = await queue.watchOwner(owner).firstWhere((items) => items.single.isUploaded);
    expect(uploaded.single.mediaId, 55);
  });

  test('a cancelled picker queues nothing', () async {
    picker.path = null;

    final item = await service.pickAndQueue(
      source: MediaSource.gallery,
      kind: UploadKind.xray,
      patientId: 4,
      owner: owner,
    );

    expect(item, isNull);
    expect(await db.select(db.uploadQueue).get(), isEmpty);
  });

  test('retry sends a failed item again', () async {
    adapter.handler = (_) async => FakeResponse(400, errorBody('file_empty'));
    final item = await service.pickAndQueue(
      source: MediaSource.gallery,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );
    await queue.watchOwner(owner).firstWhere((i) => i.single.isFailed);

    adapter.handler = (_) async => const FakeResponse(201, {'id': 56});
    await service.retry(item!.id);

    final sent = await queue.watchOwner(owner).firstWhere((i) => i.single.isUploaded);
    expect(sent.single.mediaId, 56);
  });

  test('an image belongs to the user who opened the picker', () async {
    picker.onPick = () => tokens.save(tokensOf(8));

    final item = await service.pickAndQueue(
      source: MediaSource.camera,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    expect(item, isNotNull);
    await pumpEventQueue();
    expect((await db.select(db.uploadQueue).getSingle()).userId, userA);
    expect(adapter.requests, isEmpty);
  });

  test('an image the app has as bytes is queued and leaves no other copy', () async {
    Set<String> copies() => {
      for (final entry in Directory.systemTemp.listSync())
        if (entry.path.contains('image_')) entry.path,
    };
    final before = copies();

    await service.queueBytes(
      bytes: Uint8List.fromList(List.filled(64, 9)),
      kind: UploadKind.xray,
      patientId: 4,
      owner: owner,
    );

    final uploaded = await queue.watchOwner(owner).firstWhere((items) => items.single.isUploaded);
    expect(uploaded.single.kind, UploadKind.xray);
    expect(copies().difference(before), isEmpty);
    expect(picker.sources, isEmpty);
  });

  test('with nobody logged in bytes are not queued', () async {
    await tokens.clear();

    final item = await service.queueBytes(
      bytes: Uint8List(64),
      kind: UploadKind.xray,
      patientId: 4,
      owner: owner,
    );

    expect(item, isNull);
    expect(await db.select(db.uploadQueue).get(), isEmpty);
  });

  test('with nobody logged in no picker opens', () async {
    await tokens.clear();

    final item = await service.pickAndQueue(
      source: MediaSource.camera,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    expect(item, isNull);
    expect(picker.sources, isEmpty);
  });
}
