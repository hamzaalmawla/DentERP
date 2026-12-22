import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:spu_dental/features/student/cases/model/step_draft.dart';
import 'package:spu_dental/features/student/cases/model/step_photos.dart';
import 'package:spu_dental/features/student/cases/viewmodel/step_submit_view_model.dart';

import '../../../core/api/fake_adapter.dart';
import '../../../core/api/test_tokens.dart';
import '../../../core/uploads/upload_fakes.dart';
import 'cases_fixtures.dart';

/// The step's images on the real upload queue (P2.3b), with a fake POST /media/.
void main() {
  const userA = 7;
  late Directory temp;
  late InMemoryTokenStore tokens;
  Future<int?> user() async => userIdOfToken((await tokens.read())?.access);
  late AppDatabase db;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late UploadSender sender;
  late StepPhotos photos;
  late bool offline;

  setUp(() {
    tokens = InMemoryTokenStore(tokensOf(userA));
    temp = Directory.systemTemp.createTempSync('step_photos_');
    db = AppDatabase(NativeDatabase.memory());
    events = AuthSessionEvents();
    offline = false;
    adapter = FakeAdapter((options) async {
      if (offline) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        );
      }
      return const FakeResponse(201, {'id': 501});
    });
    final queue = UploadQueueRepository(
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
          activeRole: () => 'student',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
    photos = QueuedStepPhotos(
      service: UploadService(
        picker: FakePicker(pickedPhoto(temp).path),
        queue: queue,
        sender: sender,
      ),
      queue: queue,
    );
  });

  tearDown(() async {
    sender.dispose();
    await db.close();
    await events.close();
    temp.deleteSync(recursive: true);
  });

  test('an X-ray is queued for the step and sent with its patient', () async {
    await photos.pick(
      stepId: 21,
      patientId: 51,
      kind: UploadKind.xray,
      source: MediaSource.gallery,
    );

    final items = await photos
        .watch(21)
        .firstWhere((items) => items.single.isUploaded);
    expect(items.single.mediaId, 501);
    expect(await photos.watch(22).first, isEmpty);
    final form = adapter.to('media/').single.data as FormData;
    expect(Map.fromEntries(form.fields), {'kind': 'xray', 'patient_id': '51'});
  });

  test(
    'test_us06_upload_retries_after_loss_then_the_step_can_be_sent',
    () async {
      final repository = FakeCasesRepository();
      final container = ProviderContainer(
        overrides: casesOverrides(repository, photos),
      );
      addTearDown(container.dispose);
      final provider = stepSubmitViewModelProvider((caseId: 9, stepId: 21));
      final sub = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      final viewModel = container.read(provider.notifier);

      offline = true;
      await viewModel.addPhoto(UploadKind.photo, MediaSource.camera);
      await photos
          .watch(21)
          .firstWhere(
            (i) =>
                i.single.attempts == 1 && i.single.state == UploadState.pending,
          );
      await pumpEventQueue();
      expect(sub.read().requireValue.draft!.problems, {
        StepProblem.uploadWaiting,
      });
      expect(await viewModel.submit(), isA<StepSubmitNotReady>());
      expect(repository.submitted, isEmpty);

      // The connection comes back: the app wakes the sender.
      offline = false;
      await sender.wake(now: true);
      await photos.watch(21).firstWhere((i) => i.single.isUploaded);
      await pumpEventQueue();
      expect(sub.read().requireValue.canSubmit, isTrue);
      expect(await viewModel.submit(), isA<StepSubmitDone>());
      expect(repository.submitted.single.$2.mediaIds, [501]);

      // Both tries carried the same key, so the server keeps one file.
      final keys = adapter
          .to('media/')
          .map((r) => r.headers['Idempotency-Key'])
          .toSet();
      expect(adapter.to('media/').length, 2);
      expect(keys, hasLength(1));
    },
  );
}
