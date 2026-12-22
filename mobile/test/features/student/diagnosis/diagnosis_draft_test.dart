import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/student/diagnosis/model/draft_store.dart';
import 'package:spu_dental/features/student/diagnosis/model/local_draft.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_providers.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'diagnosis_fixtures.dart';

/// Stores [late] right after the next change of the stored draft.
class _LateWriteStore extends DriftDiagnosisDraftStore {
  _LateWriteStore(super.db);

  LocalDraft? late;

  @override
  Future<LocalDraft?> update(
    int studentId,
    int diagnosisId,
    LocalDraft? Function(LocalDraft draft) change,
  ) async {
    final changed = await super.update(studentId, diagnosisId, change);
    if (late case final draft?) {
      late = null;
      await saveAnswers(draft, wizardLookups);
    }
    return changed;
  }
}

/// The offline draft (ST-05, NFR-10) on a real drift database in memory: a "restart" is a
/// new container on the same database.
void main() {
  late AppDatabase db;
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;
  late FakeConnectivity connectivity;
  late InMemoryTokenStore tokens;
  late ProviderContainer container;

  const target = DiagnosisTarget.ofPatient(patientId);
  final provider = diagnosisWizardViewModelProvider(target);
  const never = Duration(hours: 1);

  ProviderContainer newContainer({Duration syncDelay = never}) {
    final created = ProviderContainer(
      overrides: diagnosisOverrides(
        repository,
        xrays,
        database: db,
        connectivity: connectivity,
        tokens: tokens,
        syncDelay: syncDelay,
      ),
    );
    addTearDown(created.dispose);
    return created;
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
    connectivity = FakeConnectivity();
    tokens = InMemoryTokenStore(tokensOf(studentId));
    container = newContainer();
  });

  DiagnosisWizardState current() => container.read(provider).requireValue;

  /// Lets the database, the fakes and zero-length timers finish.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<DiagnosisWizardViewModel> open() async {
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await settle();
    return container.read(provider.notifier);
  }

  /// Closes the app and opens the wizard again.
  Future<DiagnosisWizardViewModel> restart({Duration syncDelay = never}) async {
    container.dispose();
    container = newContainer(syncDelay: syncDelay);
    return open();
  }

  Future<List<DiagnosisDraft>> rows() => db.select(db.diagnosisDrafts).get();

  int count(String call) =>
      repository.calls.where((c) => c.startsWith('$call ')).length;

  group('kept on the phone', () {
    test('opening alone stores nothing', () async {
      await open();
      expect(await rows(), isEmpty);
      expect(current().draftStatus, DraftStatus.unchanged);
    });

    test('test_us11_a_draft_survives_closing_the_app', () async {
      final viewModel = await open();
      viewModel
        ..setComplaint('ألم')
        ..setAnswer(2, 'no')
        ..addPlanItem(const PlanEntryRequest(treatmentTypeId: 10, teeth: [36]))
        ..chooseSupervisor(3)
        ..goTo(WizardStep.chart);
      await settle();
      final row = (await rows()).single;
      expect(row.patientId, patientId);
      expect(row.serverDiagnosisId, diagnosisId);
      expect(row.synced, isFalse);
      expect(current().draftStatus, DraftStatus.onPhone);

      final before = current().form;
      await restart();
      expect(current().form, before);
      expect(current().step, WizardStep.chart);
      expect(repository.saved, isEmpty);
    });

    test('nothing is lost when the wizard closes right after a change', () async {
      final viewModel = await open();
      viewModel.setComplaint('ألم في الرحى');
      await restart();
      expect(current().form.chiefComplaint, 'ألم في الرحى');
    });

    test('the last of many quick changes is the one kept', () async {
      final viewModel = await open();
      for (var i = 0; i < 30; i++) {
        viewModel.setComplaint('ألم $i');
      }
      await restart();
      expect(current().form.chiefComplaint, 'ألم 29');
      expect(await rows(), hasLength(1));
    });

    test('nfr10_restored_without_a_network, with the red alerts', () async {
      repository.record = aPatient(withAlert: true);
      final viewModel = await open();
      viewModel.setComplaint('ألم');
      await settle();
      repository.offline();
      await restart();
      expect(current().form.chiefComplaint, 'ألم');
      expect(current().patientName, 'سامر الخطيب');
      expect(current().alerts, [recordedAlert]);
      expect(current().canEdit, isTrue);
      expect(current().draftStatus, DraftStatus.onPhone);
    });

    test('restored without a network when opened by its id', () async {
      (await open()).setComplaint('ألم');
      await settle();
      repository.offline();
      container.dispose();
      container = newContainer();
      final byId = diagnosisWizardViewModelProvider(
        const DiagnosisTarget.ofDiagnosis(diagnosisId),
      );
      container.listen(byId, (_, _) {});
      expect((await container.read(byId.future)).form.chiefComplaint, 'ألم');
    });

    test('without a network and without a draft the error shows', () async {
      repository.offline();
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
    });

    test('an uploaded X-ray is kept, and one taken off stays off', () async {
      final viewModel = await open();
      await viewModel.addXray(MediaSource.camera);
      await viewModel.addXray(MediaSource.camera);
      xrays
        ..setState(1, UploadState.uploaded, mediaId: 70)
        ..setState(2, UploadState.uploaded, mediaId: 71);
      await settle();
      viewModel.removeXray(70);
      await restart();
      expect(current().form.xrayMediaIds, [71]);
    });

    test('a database that cannot save says so and the wizard works on', () async {
      final viewModel = await open();
      await db.customStatement('DROP TABLE diagnosis_drafts');
      viewModel.setComplaint('ألم');
      await settle();
      expect(current().draftStatus, DraftStatus.notOnPhone);
      expect(current().wouldLoseAnswers, isTrue);
      expect(current().form.chiefComplaint, 'ألم');
    });
  });

  group('one phone, two students', () {
    test('a draft is never shown to another student', () async {
      (await open()).setComplaint('سرّ الطالب السابع');
      await settle();

      // Student 8 logs in, and now has the same patient and diagnosis.
      await tokens.save(tokensOf(8));
      repository.stored = aDiagnosis().copyWith(studentId: 8);
      await restart();
      expect(current().form.chiefComplaint, isEmpty);

      repository.offline();
      container.dispose();
      container = newContainer();
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
    });

    test('nor sent for them; its own student finds it again', () async {
      (await open()).setComplaint('ألم');
      await settle();
      await tokens.save(tokensOf(8));
      connectivity
        ..change(ConnectivityStatus.offline)
        ..change(ConnectivityStatus.online);
      await settle();
      expect(repository.saved, isEmpty);

      await tokens.save(tokensOf(studentId));
      await restart();
      expect(current().form.chiefComplaint, 'ألم');
    });

    test('with nobody known to be logged in, no draft is shown', () async {
      (await open()).setComplaint('ألم');
      await settle();
      await tokens.clear();
      repository.offline();
      container.dispose();
      container = newContainer();
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
    });
  });

  group('sent to the server draft', () {
    test('st05_saved_on_change_restored_after_a_restart_then_synced', () async {
      (await open()).setComplaint('ألم');
      await settle();
      expect(repository.saved, isEmpty);
      await restart(syncDelay: Duration.zero);
      await settle();
      expect(repository.saved.single.chiefComplaint, 'ألم');
      expect(repository.stored.chiefComplaint, 'ألم');
      expect((await rows()).single.synced, isTrue);
      expect(current().draftStatus, DraftStatus.sent);
      expect(current().hasChanges, isFalse);
    });

    test('offline it waits on the phone; back online it is sent', () async {
      container.dispose();
      container = newContainer(syncDelay: Duration.zero);
      final viewModel = await open();
      repository.offline();
      connectivity.change(ConnectivityStatus.offline);
      viewModel.setComplaint('ألم');
      await settle();
      expect(current().draftStatus, DraftStatus.onPhone);
      expect((await rows()).single.synced, isFalse);

      repository.online();
      connectivity.change(ConnectivityStatus.online);
      await settle();
      expect(repository.stored.chiefComplaint, 'ألم');
      expect(current().draftStatus, DraftStatus.sent);
      expect((await rows()).single.synced, isTrue);
    });

    test('a closed wizard is sent too once the connection is back', () async {
      (await open()).setComplaint('ألم');
      await settle();
      container.invalidate(provider);
      connectivity
        ..change(ConnectivityStatus.offline)
        ..change(ConnectivityStatus.online);
      await settle();
      expect(repository.stored.chiefComplaint, 'ألم');
    });

    test('only moving between the steps sends nothing', () async {
      container.dispose();
      container = newContainer(syncDelay: Duration.zero);
      (await open()).goTo(WizardStep.chart);
      await settle();
      expect(repository.saved, isEmpty);
    });

    test('a lost answer is not sent twice as new: no duplicates', () async {
      final viewModel = await open();
      viewModel.addPlanItem(const PlanEntryRequest(treatmentTypeId: 10));
      await settle();
      repository.loseAnswer = 'save';
      await viewModel.syncNow();
      await settle();
      expect(current().draftStatus, DraftStatus.onPhone);

      viewModel.setComplaint('ألم');
      await settle();
      await viewModel.syncNow();
      await settle();
      expect(count('open'), 1, reason: 'one diagnosis was started');
      expect(repository.stored.planItems.single.id, 100);
      expect(repository.saved.last.planItems!.single.id, 100);
      expect(current().replaced, isFalse);
      expect(current().draftStatus, DraftStatus.sent);
    });

    test('reopening while a draft is being sent loses nothing', () async {
      final viewModel = await open();
      viewModel.setComplaint('ألم');
      await settle();
      repository.saveGate = Completer<void>();
      final sending = viewModel.syncNow();
      await settle();
      container.invalidate(provider);
      final reopened = container.read(provider.future);
      await settle();
      repository.saveGate!.complete();
      await sending;
      await reopened;
      await settle();
      expect(current().form.chiefComplaint, 'ألم');
      expect(current().replaced, isFalse);
      expect((await rows()).single.synced, isTrue);
    });

    test('drafts left from before are sent once a wizard opens', () async {
      (await open()).setComplaint('ألم');
      await settle();
      container.dispose();
      container = newContainer(syncDelay: Duration.zero);
      // Any wizard starts the sender; here only the sender is started.
      container.read(diagnosisDraftSyncProvider);
      await settle();
      expect(repository.stored.chiefComplaint, 'ألم');
    });

    test('a change made while sending is sent after it', () async {
      final viewModel = await open();
      viewModel.setComplaint('أول');
      await settle();
      repository.saveGate = Completer<void>();
      final sending = viewModel.syncNow();
      await settle();
      expect(current().draftStatus, DraftStatus.sending);
      viewModel.setComplaint('ثانٍ');
      await settle();
      repository.saveGate!.complete();
      await sending;
      await settle();
      expect(current().form.chiefComplaint, 'ثانٍ');
      expect(current().draftStatus, DraftStatus.onPhone);
      expect((await rows()).single.synced, isFalse);
      await viewModel.syncNow();
      expect(repository.stored.chiefComplaint, 'ثانٍ');
    });

    test('a refusal keeps the draft, shows why and can be tried again', () async {
      final viewModel = await open();
      viewModel.setComplaint('ألم');
      await settle();
      repository
        ..failing = 'save'
        ..error = const ApiError(code: 'media_wrong_patient', statusCode: 400);
      await viewModel.syncNow();
      await settle();
      expect(current().draftStatus, DraftStatus.refused);
      expect(current().syncError!.code, 'media_wrong_patient');
      expect((await rows()).single.synced, isFalse);
      repository.online();
      await viewModel.syncNow();
      await settle();
      expect(current().draftStatus, DraftStatus.sent);
      expect(current().syncError, isNull);
    });
  });

  group('the server draft wins when it is newer', () {
    /// An answer waits on the phone while the same draft changes on the server.
    Future<void> changedOnBoth() async {
      (await open()).setComplaint('على الهاتف');
      await settle();
      repository.stored = repository.stored.copyWith(
        chiefComplaint: 'على الخادم',
      );
    }

    test('on opening: its answers are shown and the student is told', () async {
      await changedOnBoth();
      await restart();
      expect(current().form.chiefComplaint, 'على الخادم');
      expect(current().replaced, isTrue);
      expect(repository.saved, isEmpty);

      // Told until the student has read it, also after another restart.
      final viewModel = await restart();
      expect(current().replaced, isTrue);
      viewModel.dismissReplaced();
      await settle();
      await restart();
      expect(current().replaced, isFalse);
      expect(current().form.chiefComplaint, 'على الخادم');
    });

    test('while open: the same, at the next sync', () async {
      await changedOnBoth();
      final revision = current().revision;
      await container.read(provider.notifier).syncNow();
      await settle();
      expect(current().form.chiefComplaint, 'على الخادم');
      expect(current().replaced, isTrue);
      expect(current().revision, revision + 1);
      expect(repository.saved, isEmpty);
    });

    test('a change stored in that very moment is not sent later', () async {
      final store = _LateWriteStore(db);
      container.dispose();
      container = ProviderContainer(
        overrides: [
          ...diagnosisOverrides(repository, xrays, database: db),
          diagnosisDraftStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
      await changedOnBoth();
      store.late = current().draft;
      final viewModel = container.read(provider.notifier);
      await viewModel.syncNow();
      await settle();
      expect((await rows()).single.synced, isTrue);
      await viewModel.syncNow();
      expect(repository.saved, isEmpty);
      expect(repository.stored.chiefComplaint, 'على الخادم');
    });

    test('while closed: the student is told on the next opening', () async {
      await changedOnBoth();
      container.invalidate(provider);
      connectivity
        ..change(ConnectivityStatus.offline)
        ..change(ConnectivityStatus.online);
      await settle();
      expect(repository.saved, isEmpty);
      await restart();
      expect(current().replaced, isTrue);
    });

    test('on submit: nothing is sent', () async {
      repository.stored = aDiagnosis(filled: true);
      final viewModel = await open();
      viewModel
        ..setComplaint('على الهاتف')
        ..chooseSupervisor(3);
      await settle();
      repository.stored = repository.stored.copyWith(
        chiefComplaint: 'على الخادم',
      );
      expect(await viewModel.submit(), isA<DiagnosisReplaced>());
      expect(current().form.chiefComplaint, 'على الخادم');
      expect(current().replaced, isTrue);
      expect(current().submitting, isFalse);
      expect(count('submit'), 0);
    });

    test('with nothing waiting on the phone nobody is told', () async {
      final viewModel = await open();
      viewModel.setComplaint('ألم');
      await settle();
      await viewModel.syncNow();
      repository.stored = repository.stored.copyWith(
        chiefComplaint: 'على الخادم',
      );
      await restart();
      expect(current().form.chiefComplaint, 'على الخادم');
      expect(current().replaced, isFalse);
    });

    test('a diagnosis locked meanwhile is locked here, and told', () async {
      (await open()).setComplaint('على الهاتف');
      await settle();
      repository.stored = aDiagnosis(status: 'submitted', filled: true);
      await restart();
      expect(current().canEdit, isFalse);
      expect(current().replaced, isTrue);
    });
  });

  group('submit and return', () {
    Future<DiagnosisWizardViewModel> filled() async {
      repository.stored = aDiagnosis(filled: true);
      final viewModel = await open();
      viewModel
        ..setComplaint('ألم')
        ..chooseSupervisor(3);
      await settle();
      return viewModel;
    }

    test('a submitted diagnosis leaves no draft on the phone', () async {
      final viewModel = await filled();
      expect(await viewModel.submit(), isA<DiagnosisSubmitted>());
      await settle();
      expect(await rows(), isEmpty);
    });

    test('an answer lost after submitting counts as submitted', () async {
      final viewModel = await filled();
      repository.loseAnswer = 'submit';
      expect(await viewModel.submit(), isA<DiagnosisSubmitFailed>());
      expect(current().canEdit, isTrue);
      expect(await viewModel.submit(), isA<DiagnosisSubmitted>());
      expect(count('submit'), 1);
      expect(await rows(), isEmpty);
    });

    test('a failed submit keeps the draft', () async {
      final viewModel = await filled();
      repository.offline();
      expect(await viewModel.submit(), isA<DiagnosisSubmitFailed>());
      await restart();
      expect(current().form.chiefComplaint, 'ألم');
      expect(current().form.supervisorId, 3);
    });

    test('test_st05_a_returned_diagnosis_is_changed_and_resubmitted', () async {
      expect(await (await filled()).submit(), isA<DiagnosisSubmitted>());
      repository.stored = repository.stored.copyWith(
        status: DiagnosisStatus.returned,
        returnComment: 'أعد فحص اللثة',
      );
      final viewModel = await restart();
      expect(current().status, DiagnosisStatus.returned);
      expect(current().returnComment, 'أعد فحص اللثة');
      expect(current().canEdit, isTrue);
      expect(current().form.chiefComplaint, 'ألم');

      viewModel.setSiteNote(2, 'التهاب معمم');
      await settle();
      repository.offline();
      final again = await restart();
      expect(current().returnComment, 'أعد فحص اللثة');
      expect(current().form.findingOf(2)!.note, 'التهاب معمم');

      repository.online();
      again.chooseSupervisor(8);
      expect(await again.submit(), isA<DiagnosisSubmitted>());
      expect(repository.stored.status, DiagnosisStatus.submitted);
      expect(repository.stored.softTissueFindings.last.note, 'التهاب معمم');
      expect(repository.calls.last, 'submit (12, 8)');
    });

    test('an X-ray taken off stays off after a return', () async {
      final viewModel = await filled();
      await viewModel.addXray(MediaSource.camera);
      xrays.setState(1, UploadState.uploaded, mediaId: 70);
      await settle();
      viewModel.removeXray(70);
      expect(await viewModel.submit(), isA<DiagnosisSubmitted>());
      repository.stored = repository.stored.copyWith(
        status: DiagnosisStatus.returned,
      );
      await restart();
      expect(current().form.xrayMediaIds, isEmpty);
    });

    test('the queue keeps an X-ray until the diagnosis has it', () async {
      final viewModel = await filled();
      await viewModel.addXray(MediaSource.camera);
      await viewModel.addXray(MediaSource.camera);
      xrays
        ..setState(1, UploadState.uploaded, mediaId: 70)
        ..setState(2, UploadState.uploaded, mediaId: 71);
      await settle();
      await viewModel.syncNow();
      expect(xrays.released, isEmpty, reason: 'a draft is not submitted yet');
      viewModel.removeXray(70);
      expect(xrays.released, {70});
      expect(await viewModel.submit(), isA<DiagnosisSubmitted>());
      expect(xrays.released, {70, 71});
    });

    test('also when it was submitted and the answer was lost', () async {
      repository.stored = aDiagnosis(status: 'submitted', xrays: [70]);
      await open();
      expect(xrays.released, {70});
    });
  });

  group('logout', () {
    late DriftDiagnosisDraftStore store;

    LocalDraft draftOf(int student, {int id = diagnosisId}) =>
        LocalDraft.ofServer(
          aDiagnosis(id: id, filled: true).copyWith(studentId: student),
          aPatient(),
        );

    /// Stores [draft] as it is.
    Future<void> put(LocalDraft draft) async {
      await store.saveAnswers(draft, wizardLookups);
      await store.update(draft.studentId, draft.diagnosisId, (_) => draft);
    }

    setUp(() => store = DriftDiagnosisDraftStore(db));

    test('a draft the server has is deleted, whoever wrote it', () async {
      await put(draftOf(7));
      await put(draftOf(8, id: 13));
      expect(await store.hasNeeded(7), isFalse);
      await store.deleteFinished();
      expect(await rows(), isEmpty);
    });

    test('one with something only the phone knows stays', () async {
      final needed = [
        draftOf(7, id: 1).copyWith(synced: false),
        draftOf(7, id: 2).copyWith(replaced: true),
        draftOf(7, id: 3).copyWith(form: completeForm()),
      ];
      for (final draft in needed) {
        expect(draft.isNeeded, isTrue);
      }
      await put(needed.first);
      expect(await store.hasNeeded(7), isTrue);
      expect(await store.hasNeeded(8), isFalse, reason: 'not the work of 8');
      await store.deleteFinished();
      expect((await store.unsynced(7)).single.form, needed.first.form);
      expect(await store.unsynced(8), isEmpty);
    });

    test('a supervisor chosen for a submitted diagnosis keeps nothing', () {
      final draft = draftOf(7).copyWith(form: completeForm());
      expect(draft.isNeeded, isTrue);
      expect(
        draft.copyWith(status: DiagnosisStatus.submitted).isNeeded,
        isFalse,
      );
    });

    test('a draft that cannot be read, or names no student, is left', () async {
      for (final student in [7, null]) {
        await db
            .into(db.diagnosisDrafts)
            .insert(
              DiagnosisDraftsCompanion.insert(
                studentId: Value(student),
                patientId: patientId,
                payload: '{}',
                updatedAt: DateTime(2026),
                synced: const Value(true),
              ),
            );
      }
      await store.deleteFinished();
      expect(await rows(), hasLength(2));
      expect(await store.hasNeeded(7), isFalse);
    });
  });
}
