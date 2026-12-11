import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';
import 'package:spu_dental/core/uploads/upload_service.dart';

import '../api/fake_adapter.dart';
import 'upload_fakes.dart';

void main() {
  late Directory temp;
  late AppDatabase db;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late FakePicker picker;
  late UploadQueueRepository queue;
  late UploadSender sender;
  late UploadService service;
  const owner = UploadOwner('diagnosis', 3);

  setUp(() {
    temp = Directory.systemTemp.createTempSync('service_');
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 55}));
    picker = FakePicker(pickedPhoto(temp).path);
    queue = UploadQueueRepository(
      database: db,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
      storageDirectory: () async => temp,
    );
    sender = UploadSender(
      database: db,
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(const AuthTokens(access: 'a', refresh: 'r')),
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
    await queue.watchItem(item!.id).firstWhere((i) => i.isFailed);

    adapter.handler = (_) async => const FakeResponse(201, {'id': 56});
    await service.retry(item.id);

    expect((await queue.watchItem(item.id).firstWhere((i) => i.isUploaded)).mediaId, 56);
  });
}
