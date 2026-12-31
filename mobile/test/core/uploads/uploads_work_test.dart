import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/local_work/local_work.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/upload_sender.dart';
import 'package:spu_dental/core/uploads/uploads_work.dart';

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
import 'upload_fakes.dart';

/// What the "Not sent yet" screen is told about the images (P2.2h).
void main() {
  const me = 7;
  late AppDatabase db;
  late AuthSessionEvents events;
  late UploadSender sender;
  late FakeAdapter server;
  late UploadsWork work;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    server = FakeAdapter((_) async => const FakeResponse(201, {'id': 55}));
    Future<int?> user() async => me;
    sender = UploadSender(
      database: db,
      userId: user,
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(tokensOf(me)),
          sessionEvents: events,
          activeRole: () => null,
          language: () => 'ar',
          adapter: server,
        ),
      ),
    );
    work = UploadsWork(
      UploadQueueRepository(
        database: db,
        userId: user,
        compressor: ImageCompressor(encoder: FakeEncoder(1024)),
      ),
      sender,
    );
  });

  tearDown(() async {
    sender.dispose();
    await db.close();
    await events.close();
  });

  Future<int> put(UploadOwner owner, {int? user = me}) async {
    final id = await db
        .into(db.uploadQueue)
        .insert(
          UploadQueueCompanion.insert(
            userId: Value(user),
            localPath: '',
            kind: UploadKind.photo,
            patientId: 4,
            owner: owner.key,
            idempotencyKey: '$owner$user',
            createdAt: DateTime(2026, 12, 14),
          ),
        );
    await db
        .into(db.uploadImages)
        .insert(UploadImagesCompanion.insert(uploadId: Value(id), bytes: tinyImage));
    return id;
  }

  test('each image says what it is for and whether a screen can still open it', () async {
    final opened = DateTime(2026, 12, 1).millisecondsSinceEpoch;
    await put(const UploadOwner('step', 12));
    await put(const UploadOwner('diagnosis', 3));
    await put(const UploadOwner('maintenance_round', 11, part: 2));
    await put(const UploadOwner('maintenance_repair', 70));
    await put(const UploadOwner('fault_report', 0));
    await put(UploadOwner('maintenance_repair', opened));
    await put(const UploadOwner('of_a_later_version', 1));

    final kept = await work.kept(me);
    expect(kept.map((k) => (k.place, k.canFinish, k.ticketId)), [
      (KeptPlace.caseStep, true, null),
      (KeptPlace.diagnosis, true, null),
      (KeptPlace.round, true, null),
      (KeptPlace.repair, true, 70),
      (KeptPlace.faultReport, true, null),
      (KeptPlace.repair, false, null),
      (KeptPlace.other, false, null),
    ]);
    expect(await kept.first.preview!(), tinyImage);
    expect(kept.any((k) => k.namesNoUser), isFalse);
  });

  test('one that names no user shows no picture; taken over, it is sent', () async {
    await put(const UploadOwner('step', 12), user: null);
    final kept = (await work.kept(me)).single;
    expect(kept.namesNoUser, isTrue);
    expect(kept.preview, isNull);
    expect(await work.hasUnsent(me), isFalse, reason: 'the logout does not warn about it');

    await kept.claim!();
    await sender.wake();
    expect(server.to('media/'), hasLength(1));
    final row = await db.select(db.uploadQueue).getSingle();
    expect((row.userId, row.serverMediaId), (me, 55));
    expect((await work.kept(me)).single.namesNoUser, isFalse);
  });
}
