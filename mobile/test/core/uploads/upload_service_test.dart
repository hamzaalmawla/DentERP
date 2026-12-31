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
import 'package:spu_dental/core/uploads/image_temp_folders.dart';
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
  late Directory work;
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
    work = Directory('${temp.path}/work')..createSync();
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 55}));
    picker = FakePicker(pickedPhoto(temp).path);
    queue = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024 * 1024)),
      folders: ImageTempFolders(root: work),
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

  group("the picker's copy", () {
    Future<UploadItem?> pick() => service.pickAndQueue(
      source: MediaSource.gallery,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    test('is deleted once the compressed image is queued', () async {
      picker.onDelete = () async {
        expect(await db.select(db.uploadImages).get(), hasLength(1));
      };
      expect(await pick(), isNotNull);
      expect(picker.deleted, [picker.path]);
    });

    test('is deleted when the image is refused or nobody is logged in any more', () async {
      picker.onPick = tokens.clear;
      final service = UploadService(
        picker: picker,
        queue: queue,
        sender: sender,
        openPickerFirst: true,
      );
      await tokens.clear();
      expect(
        await service.pickAndQueue(
          source: MediaSource.camera,
          kind: UploadKind.photo,
          patientId: 4,
          owner: owner,
        ),
        isNull,
      );
      expect(picker.deleted, hasLength(1));

      await tokens.save(tokensOf(userA));
      picker
        ..onPick = null
        ..path = '${temp.path}/not_an_image';
      await expectLater(pick(), throwsA(isA<ImageCompressionException>()));
      expect(picker.deleted, hasLength(2));
    });

    test('a cancelled picker has none', () async {
      picker.path = null;
      expect(await pick(), isNull);
      expect(picker.deleted, isEmpty);
    });
  });

  group('in a browser', () {
    late UploadService browser;

    setUp(() {
      browser = UploadService(picker: picker, queue: queue, sender: sender, openPickerFirst: true);
    });

    Future<UploadItem?> pick() => browser.pickAndQueue(
      source: MediaSource.camera,
      kind: UploadKind.photo,
      patientId: 4,
      owner: owner,
    );

    test('the picker opens inside the tap: Safari ignores it after any wait', () async {
      final picked = pick();

      expect(picker.sources, [MediaSource.camera]);
      expect(await picked, isNotNull);
    });

    test('an image belongs to the user who opened the picker', () async {
      picker.onPick = () => tokens.save(tokensOf(8));

      expect(await pick(), isNotNull);
      expect((await db.select(db.uploadQueue).getSingle()).userId, userA);
    });

    test('with nobody logged in the image is not queued', () async {
      await tokens.clear();

      expect(await pick(), isNull);
      expect(await db.select(db.uploadQueue).get(), isEmpty);
    });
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
    await service.queueBytes(
      bytes: Uint8List.fromList(List.filled(64, 9)),
      kind: UploadKind.xray,
      patientId: 4,
      owner: owner,
    );

    final uploaded = await queue.watchOwner(owner).firstWhere((items) => items.single.isUploaded);
    expect(uploaded.single.kind, UploadKind.xray);
    expect(work.listSync(), isEmpty);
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
