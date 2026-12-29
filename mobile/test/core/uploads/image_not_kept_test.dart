import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_bytes.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';
import 'package:spu_dental/core/uploads/upload_service.dart';

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
import 'upload_fakes.dart';

/// The browser's side of the port, without a browser.
class _FakeImageBytes implements ImageBytes {
  bool room = true;
  int? asked;

  @override
  Future<Uint8List> compress(String source) async => Uint8List.fromList([1, 2, 3]);

  @override
  Future<Uint8List> compressBytes(Uint8List bytes) async => bytes;

  @override
  Future<bool> hasRoomFor(int size) async {
    asked = size;
    return room;
  }
}

/// NFR-10: an image that the storage does not take is never lost in silence (P2.11d).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const owner = UploadOwner('step', 1);
  late AppDatabase db;
  late _FakeImageBytes images;
  late UploadQueueRepository queue;
  late UploadService service;
  late FakeAdapter adapter;
  var told = 0;

  setUp(() {
    told = 0;
    db = AppDatabase(NativeDatabase.memory());
    images = _FakeImageBytes();
    adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 55}));
    final events = AuthSessionEvents();
    Future<int?> user() async => 7;
    queue = UploadQueueRepository(
      database: db,
      userId: user,
      compressor: ImageCompressor(encoder: FakeEncoder(1024)),
      images: images,
    );
    final sender = UploadSender(
      database: db,
      userId: user,
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(tokensOf(7)),
          sessionEvents: events,
          activeRole: () => null,
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
    service = UploadService(
      picker: FakePicker('blob:http://app.test/1'),
      queue: queue,
      sender: sender,
      onNotKept: () => told++,
    );
    addTearDown(() async {
      sender.dispose();
      await db.close();
      await events.close();
    });
  });

  Future<UploadItem?> pick() => service.pickAndQueue(
    source: MediaSource.camera,
    kind: UploadKind.photo,
    patientId: 4,
    owner: owner,
  );

  test('the image of a browser is queued and sent like that of a phone', () async {
    expect(await pick(), isNotNull);

    final sent = await queue.watchOwner(owner).firstWhere((items) => items.single.isUploaded);
    expect(sent.single.mediaId, 55);
    expect(images.asked, 3);
    expect(told, 0);
  });

  test('without room nothing is queued or sent, and the user is told', () async {
    images.room = false;

    expect(await pick(), isNull);

    expect(told, 1);
    expect(await db.select(db.uploadQueue).get(), isEmpty);
    expect(adapter.requests, isEmpty);
  });

  test('a write that fails leaves no row behind, and the user is told', () async {
    await db.customStatement(
      'CREATE TRIGGER full BEFORE INSERT ON upload_images '
      "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
    );

    expect(await pick(), isNull);

    expect(told, 1);
    expect(await db.select(db.uploadQueue).get(), isEmpty);
  });

  test('the same for an image the app has as bytes', () async {
    images.room = false;

    final item = await service.queueBytes(
      bytes: Uint8List(8),
      kind: UploadKind.xray,
      patientId: 4,
      owner: owner,
    );

    expect(item, isNull);
    expect(told, 1);
  });
}
