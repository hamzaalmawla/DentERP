import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/logged_in_user.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/core/local_work/local_work.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/uploads_providers.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_providers.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/student/diagnosis/model/local_draft.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';

import '../../features/student/diagnosis/diagnosis_fixtures.dart'
    show FakeConnectivity, FakeDiagnosisRepository, aDiagnosis, aPatient, wizardLookups;
import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
import '../uploads/upload_fakes.dart';

/// A [LocalWork] whose storage is broken.
class _BrokenWork implements LocalWork {
  @override
  Future<bool> hasUnsent(int userId) async => throw StateError('disk');

  @override
  Future<List<KeptWork>> kept(int userId) async => throw StateError('disk');

  @override
  Future<void> deleteFinished() async => throw StateError('disk');

  @override
  Future<void> resume() async => throw StateError('disk');
}

/// Two users on one phone (ST-15, NFR-10): the real login, session, token refresh, upload
/// queue, sender and draft store, as `app.dart` plugs them together, with a fake server.
void main() {
  const userA = 7;
  const userB = 8;
  const step = UploadOwner('step', 21);

  late Directory temp;
  late AppDatabase db;
  late FakeAdapter server;
  late FakeDiagnosisRepository diagnoses;
  late ProviderContainer container;
  late bool online;
  late bool refreshRefused;
  late int nextLogin;

  /// Who each image was sent as.
  late List<(String key, int? user)> uploads;

  ProviderContainer openApp() {
    final created = ProviderContainer(
      overrides: [
        localWorkOverride,
        tokenStoreProvider.overrideWith((ref) => ref.watch(secureSessionStoreProvider)),
        appDatabaseProvider.overrideWithValue(db),
        connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
        lookupsProvider.overrideWith((ref) async => wizardLookups),
        diagnosisRepositoryProvider.overrideWithValue(diagnoses),
        uploadQueueProvider.overrideWith(
          (ref) => UploadQueueRepository(
            database: db,
            userId: ref.watch(loggedInUserProvider),
            compressor: ImageCompressor(encoder: FakeEncoder(1024)),
          ),
        ),
      ],
    );
    created.read(dioProvider).httpClientAdapter = server;
    return created;
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    temp = Directory.systemTemp.createTempSync('shared_phone_');
    db = AppDatabase(NativeDatabase.memory());
    diagnoses = FakeDiagnosisRepository();
    online = false;
    refreshRefused = false;
    uploads = [];
    var mediaId = 500;
    server = FakeAdapter((options) async {
      if (options.path.endsWith('auth/login/')) {
        final tokens = tokensOf(nextLogin);
        return FakeResponse(200, {
          'access': tokens.access,
          'refresh': tokens.refresh,
          'must_change_password': false,
          'roles': ['student'],
        });
      }
      if (options.path.endsWith('auth/logout/')) return const FakeResponse(204);
      if (options.path.endsWith('auth/refresh/')) {
        return FakeResponse(401, errorBody('token_invalid'));
      }
      if (options.path.endsWith('media/')) {
        if (refreshRefused) return FakeResponse(401, errorBody('token_not_valid'));
        if (!online) {
          throw DioException.connectionError(requestOptions: options, reason: 'offline');
        }
        final token = (options.headers['Authorization'] as String).substring('Bearer '.length);
        uploads.add((options.headers['Idempotency-Key'] as String, userIdOfToken(token)));
        return FakeResponse(201, {'id': ++mediaId});
      }
      return FakeResponse(404, errorBody('not_found'));
    });
    container = openApp();
  });

  tearDown(() async {
    container.dispose();
    await pumpEventQueue();
    await db.close();
    temp.deleteSync(recursive: true);
  });

  /// Lets the database, the files and the fake server finish.
  Future<void> settle() async {
    for (var i = 0; i < 15; i++) {
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  AuthSessionController session() => container.read(authSessionProvider.notifier);

  Future<void> login(int user) async {
    nextLogin = user;
    container.read(authSessionProvider);
    await session().ready;
    session().loggedIn(await container.read(authRepositoryProvider).login('user', 'pw'));
    await settle();
  }

  Future<void> logout() async {
    await session().logout();
    await settle();
    expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
  }

  Future<UploadItem> pick(int user) => container
      .read(uploadQueueProvider)
      .enqueue(
        userId: user,
        sourcePath: pickedPhoto(temp).path,
        kind: UploadKind.photo,
        patientId: 51,
        owner: step,
      );

  Future<List<UploadItem>> shown() => container.read(uploadQueueProvider).watchOwner(step).first;

  Future<void> writeDraft(int user, String complaint) async {
    final draft = LocalDraft.ofServer(aDiagnosis().copyWith(studentId: user), aPatient());
    await container
        .read(diagnosisDraftStoreProvider)
        .saveAnswers(
          draft.copyWith(form: draft.form.copyWith(chiefComplaint: complaint)),
          wizardLookups,
        );
  }

  test('user B neither sends nor sees the work of user A, and it goes on when A is back', () async {
    diagnoses.offline();
    await login(userA);
    final image = await pick(userA);
    await writeDraft(userA, 'ألم');
    expect(await session().hasUnsentWork(), isTrue);
    await logout();

    online = true;
    diagnoses.online();
    diagnoses.calls.clear();
    await login(userB);
    expect(uploads, isEmpty);
    expect(await shown(), isEmpty);
    expect(await session().hasUnsentWork(), isFalse, reason: 'nothing of B waits');
    final store = container.read(diagnosisDraftStoreProvider);
    expect(await store.ofPatient(userB, 51), isNull);
    expect(await store.unsynced(userB), isEmpty);
    expect(diagnoses.calls, isEmpty);
    await logout();
    expect(await imageIn(db, image.id), isNotNull);

    // No screen is opened: logging in is enough.
    await login(userA);
    expect(uploads.map((u) => u.$2), [userA]);
    expect((await shown()).single.isUploaded, isTrue);
    expect(diagnoses.saved.single.chiefComplaint, 'ألم');
  });

  test('it also goes on after the app was closed', () async {
    await login(userA);
    await pick(userA);
    await logout();
    container.dispose();
    container = openApp();
    online = true;
    await login(userB);
    expect(uploads, isEmpty);
    await logout();
    container.dispose();
    container = openApp();
    await login(userA);
    expect(uploads.map((u) => u.$2), [userA]);
  });

  test('an uploaded image whose record is not submitted survives the logout', () async {
    online = true;
    await login(userA);
    await pick(userA);
    await container.read(uploadSenderProvider).wake();
    final mediaId = (await shown()).single.mediaId!;
    expect(await session().hasUnsentWork(), isTrue);
    await logout();
    await login(userB);
    await logout();

    await login(userA);
    expect((await shown()).single.mediaId, mediaId);
    // Now the step is submitted with it: nothing is left to warn about or to keep.
    await container.read(uploadQueueProvider).release([mediaId]);
    expect(await session().hasUnsentWork(), isFalse);
    await logout();
    expect(await db.select(db.uploadQueue).get(), isEmpty);
    expect(uploads, hasLength(1), reason: 'sent once');
  });

  test('logout deletes the draft the server has', () async {
    await login(userA);
    await writeDraft(userA, 'ألم');
    await container.read(diagnosisDraftSyncProvider).syncAll();
    await settle();
    expect((await db.select(db.diagnosisDrafts).getSingle()).synced, isTrue);
    expect(await session().hasUnsentWork(), isFalse);
    await logout();
    expect(await db.select(db.diagnosisDrafts).get(), isEmpty);
  });

  test('what nobody can open any more is listed for its user, who can delete it', () async {
    diagnoses.offline();
    await login(userA);
    final image = await pick(userA);
    await writeDraft(userA, 'ألم');
    Future<List<KeptWork>> kept(int user) async => [
      for (final work in container.read(localWorkProvider)) ...await work.kept(user),
    ];
    await logout();
    await login(userB);
    expect(await kept(userB), isEmpty);
    await logout();

    await login(userA);
    final works = await kept(userA);
    expect(works.map((w) => (w.key, w.kind, w.place)), [
      ('upload.${image.id}', KeptKind.photo, KeptPlace.caseStep),
      ('draft.${aDiagnosis().id}', KeptKind.answers, KeptPlace.diagnosis),
    ]);
    await works.first.delete();
    expect(await session().hasUnsentWork(), isTrue, reason: 'the answers wait');
    await works.last.delete();
    expect(await kept(userA), isEmpty);
    expect(await session().hasUnsentWork(), isFalse);
    expect(await db.select(db.uploadQueue).get(), isEmpty);
    expect(await db.select(db.uploadImages).get(), isEmpty);
    expect(await db.select(db.diagnosisDrafts).get(), isEmpty);
  });

  test('a forced logout keeps the unsent work and deletes the rest', () async {
    diagnoses.offline();
    online = true;
    await login(userA);
    await pick(userA);
    await container.read(uploadSenderProvider).wake();
    await container.read(uploadQueueProvider).release([(await shown()).single.mediaId!]);
    await writeDraft(userA, 'ألم');
    final waiting = await pick(userA);

    // The server refuses the token of the next upload, and the refresh token.
    refreshRefused = true;
    await container.read(uploadSenderProvider).wake();
    await settle();

    expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
    expect((await db.select(db.uploadQueue).getSingle()).id, waiting.id);
    expect(await imageIn(db, waiting.id), isNotNull);
    expect(await db.select(db.diagnosisDrafts).get(), hasLength(1));

    refreshRefused = false;
    diagnoses.online();
    await login(userB);
    expect(uploads, hasLength(1));
    await logout();
    await login(userA);
    expect(uploads.map((u) => u.$2), [userA, userA]);
    expect(diagnoses.saved.single.chiefComplaint, 'ألم');
  });

  test('a broken storage stops neither the login nor the logout', () async {
    container.dispose();
    container = ProviderContainer(
      overrides: [
        localWorkProvider.overrideWithValue([_BrokenWork()]),
        tokenStoreProvider.overrideWith((ref) => ref.watch(secureSessionStoreProvider)),
      ],
    );
    container.read(dioProvider).httpClientAdapter = server;
    await login(userA);
    expect(container.read(authSessionProvider), isA<AuthLoggedIn>());
    expect(await session().hasUnsentWork(), isFalse);
    await logout();
  });
}
