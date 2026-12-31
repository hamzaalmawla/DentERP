import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/image_compressor.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/diagnosis_repository.dart';
import '../model/draft_sync.dart';
import '../model/local_draft.dart';
import '../model/wizard_step.dart';
import 'diagnosis_providers.dart';

/// Which diagnosis the wizard opens: the one in progress of a patient (started when there
/// is none), or one named by its id (from a notification or the list of returned items).
class DiagnosisTarget {
  const DiagnosisTarget.ofPatient(int this.patientId) : diagnosisId = null;
  const DiagnosisTarget.ofDiagnosis(int this.diagnosisId) : patientId = null;

  final int? patientId;
  final int? diagnosisId;

  @override
  bool operator ==(Object other) =>
      other is DiagnosisTarget && other.patientId == patientId && other.diagnosisId == diagnosisId;

  @override
  int get hashCode => Object.hash(patientId, diagnosisId);
}

/// What happened when the student asked for an X-ray.
enum XrayPick {
  /// Queued; it shows "waiting to upload" until sent.
  added,

  /// The picker was closed without an image, or the diagnosis cannot be changed now.
  cancelled,

  /// The camera is not allowed (`uploadsCameraPermissionDenied`).
  cameraDenied,

  /// The image cannot be made small enough (`uploadsTooLarge`).
  tooLarge,
}

/// The answer to "Submit".
sealed class SubmitOutcome {
  const SubmitOutcome();
}

/// The diagnosis is with the supervisor.
final class DiagnosisSubmitted extends SubmitOutcome {
  const DiagnosisSubmitted(this.diagnosis);

  final Diagnosis diagnosis;
}

/// Something is missing or still uploading; nothing was sent.
final class DiagnosisIncomplete extends SubmitOutcome {
  const DiagnosisIncomplete(this.problems);

  final Set<DiagnosisProblem> problems;
}

/// Not sent: the server's draft was newer and took the place of the answers. The wizard
/// says so ([DiagnosisWizardState.replaced]).
final class DiagnosisReplaced extends SubmitOutcome {
  const DiagnosisReplaced();
}

/// The API refused it; the student's answers are kept.
final class DiagnosisSubmitFailed extends SubmitOutcome {
  const DiagnosisSubmitFailed(this.error);

  final ApiError error;
}

/// It is on its way already, or cannot be submitted any more.
final class DiagnosisSubmitBusy extends SubmitOutcome {
  const DiagnosisSubmitBusy();
}

/// Where the student's answers are.
enum DraftStatus {
  /// Nothing was changed since the wizard was opened.
  unchanged,

  /// On the phone; sent when there is a connection.
  onPhone,

  /// On the phone, and on their way to the server.
  sending,

  /// The server has them.
  sent,

  /// On the phone; the server refused them ([DiagnosisWizardState.syncError]).
  refused,

  /// The phone could not store them: only this open wizard has them.
  notOnPhone,
}

/// What the wizard shows.
class DiagnosisWizardState {
  const DiagnosisWizardState({
    required this.draft,
    required this.lookups,
    this.draftStatus = DraftStatus.unchanged,
    this.syncError,
    this.revision = 0,
    this.queued = const [],
    this.addingXray = false,
    this.submitting = false,
    this.checked = const {},
  });

  /// The answers and what the phone knows of the server's draft.
  final LocalDraft draft;
  final Lookups lookups;

  final DraftStatus draftStatus;

  /// Why the server refused the draft.
  final ApiError? syncError;

  /// Goes up when the answers were replaced from outside, so the fields start again.
  final int revision;

  /// The X-rays in the upload queue that have not uploaded yet; the uploaded ones are
  /// [DiagnosisForm.xrayMediaIds].
  final List<UploadItem> queued;

  /// An X-ray was picked and is being prepared.
  final bool addingXray;
  final bool submitting;

  /// The steps the student tried to leave or submit: they mark what is missing.
  final Set<WizardStep> checked;

  DiagnosisForm get form => draft.form;
  WizardStep get step => form.step;
  DiagnosisStatus get status => draft.status;
  String get patientName => draft.patientName;

  /// What the supervisor wrote when returning it; empty when it was not returned.
  String get returnComment => status == DiagnosisStatus.returned ? draft.returnComment : '';

  /// The server's newer draft took the place of answers that were not sent.
  bool get replaced => draft.replaced;

  /// A draft or a returned diagnosis; a submitted or approved one is locked.
  bool get canEdit => draft.canEdit;

  /// Whether there are answers the server does not have.
  bool get hasChanges => canEdit && !form.sameOnServer(draft.onServer, lookups);

  /// Whether closing the wizard now would lose answers.
  bool get wouldLoseAnswers => draftStatus == DraftStatus.notOnPhone && hasChanges;

  /// The red banner's items (US-12), with the answers given so far.
  List<MedicalAlert> get alerts => medicalAlerts(form, lookups, draft.alerts);

  Set<DiagnosisProblem> get problems =>
      diagnosisProblems(form, lookups, uploads: queued, addingXray: addingXray);

  Set<DiagnosisProblem> problemsOf(WizardStep step) => {
    for (final problem in problems)
      if (problem.step == step) problem,
  };

  /// What [step] marks now: nothing until the student tried to leave it or to submit.
  Set<DiagnosisProblem> shownProblemsOf(WizardStep step) =>
      checked.contains(step) ? problemsOf(step) : const {};

  /// Whether [step] holds anything; an X-ray on its way counts.
  bool isFilled(WizardStep step) =>
      isStepFilled(form, step) || (step == WizardStep.xrays && queued.isNotEmpty);

  /// Whether the student is through with [step]: nothing that holds them back is missing,
  /// and a part that may stay empty was filled, seen, or passed over for a later one.
  bool isDone(WizardStep step) =>
      !problemsOf(step).any((p) => p.blocksNext) &&
      (!step.isOptional ||
          isFilled(step) ||
          checked.contains(step) ||
          WizardStep.parts.any((later) => later.index > step.index && isFilled(later)));

  /// The part to fill in next; null when every part is done.
  WizardStep? get nextPart => WizardStep.parts.where((part) => !isDone(part)).firstOrNull;

  /// Where [step] leads: the next part that is not done, else back to the checklist.
  WizardStep after(WizardStep step) => WizardStep.parts.firstWhere(
    (part) => part.index > step.index && !isDone(part),
    orElse: () => WizardStep.review,
  );

  DiagnosisWizardState copyWith({
    LocalDraft? draft,
    DiagnosisForm? form,
    DraftStatus? draftStatus,
    ApiError? syncError,
    int? revision,
    List<UploadItem>? queued,
    bool? addingXray,
    bool? submitting,
    Set<WizardStep>? checked,
  }) => DiagnosisWizardState(
    draft: (draft ?? this.draft).copyWith(form: form),
    lookups: lookups,
    draftStatus: draftStatus ?? this.draftStatus,
    // An error belongs to its status: a new status without one clears it.
    syncError: draftStatus == null ? this.syncError : syncError,
    revision: revision ?? this.revision,
    queued: queued ?? this.queued,
    addingXray: addingXray ?? this.addingXray,
    submitting: submitting ?? this.submitting,
    checked: checked ?? this.checked,
  );
}

/// The diagnosis wizard (ST-05, ST-06, US-11): the parts of F1 on one
/// [DiagnosisForm], then submit to the chosen supervisor. Every change is stored on the
/// phone at once and sent to the server's draft by [DiagnosisDraftSync] (NFR-10).
class DiagnosisWizardViewModel extends AsyncNotifier<DiagnosisWizardState> {
  DiagnosisWizardViewModel(this.target);

  final DiagnosisTarget target;

  List<UploadItem> _uploads = const [];

  @override
  Future<DiagnosisWizardState> build() async {
    final events = _sync.events.listen(_onSync);
    ref.onDispose(events.cancel);
    final lookups = await ref.read(lookupsProvider.future);
    final draft = await _openDraft(lookups);
    final opened = DiagnosisWizardState(
      draft: draft,
      lookups: lookups,
      draftStatus: draft.synced ? DraftStatus.unchanged : DraftStatus.onPhone,
    );
    if (!opened.canEdit || !ref.mounted) return opened;
    if (!draft.synced) _sync.changed(draft.diagnosisId);
    _uploads = const [];
    final subscription = ref
        .read(diagnosisXraysProvider)
        .watch(draft.diagnosisId)
        .listen(_onUploads);
    ref.onDispose(subscription.cancel);
    return _withUploads(opened);
  }

  DiagnosisDraftSync get _sync => ref.read(diagnosisDraftSyncProvider);

  /// The server's diagnosis, with the student's answers on this phone when they are still
  /// the newer ones. Without a network, the draft on the phone alone.
  Future<LocalDraft> _openDraft(Lookups lookups) async {
    final sync = _sync;
    final store = ref.read(diagnosisDraftStoreProvider);
    final repository = ref.read(diagnosisRepositoryProvider);
    final me = await ref.read(loggedInUserProvider)();
    try {
      return await sync.open(me, () => _load(repository), lookups);
    } on ApiError catch (error) {
      if (me == null || !isOfflineError(error)) rethrow;
      LocalDraft? kept;
      try {
        kept = target.patientId != null
            ? await store.ofPatient(me, target.patientId!)
            : await store.ofDiagnosis(me, target.diagnosisId!);
      } on Object {
        kept = null; // The phone cannot read it: show why the server could not either.
      }
      if (kept == null) rethrow;
      return kept;
    }
  }

  Future<(Diagnosis, PatientRecord)> _load(DiagnosisRepository repository) async {
    final Diagnosis diagnosis;
    final PatientRecord patient;
    if (target.patientId case final patientId?) {
      // The patient first: a diagnosis is not started when the rest cannot be shown.
      patient = await repository.patient(patientId);
      diagnosis = await repository.open(patientId);
    } else {
      diagnosis = await repository.diagnosis(target.diagnosisId!);
      patient = await repository.patient(diagnosis.patientId);
    }
    return (diagnosis, patient);
  }

  void _onUploads(List<UploadItem> items) {
    _uploads = items;
    final s = state.value;
    if (s != null) _set(s, _withUploads(s));
  }

  /// Shows [next]. When the form changed since [before], it is stored on the phone at once,
  /// and sent once the student pauses if there are other answers in it.
  void _set(DiagnosisWizardState before, DiagnosisWizardState next) {
    if (next.form == before.form) {
      state = AsyncData(next);
      return;
    }
    final answered = !next.form.sameAnswersAs(before.form);
    state = AsyncData(answered ? next.copyWith(draftStatus: DraftStatus.onPhone) : next);
    _store(next, send: answered).ignore();
  }

  Future<void> _store(DiagnosisWizardState s, {required bool send}) async {
    final sync = _sync;
    try {
      await ref.read(diagnosisDraftStoreProvider).saveAnswers(s.draft, s.lookups);
    } on Object {
      if (!ref.mounted) return;
      if (state.value case final now?) {
        state = AsyncData(now.copyWith(draftStatus: DraftStatus.notOnPhone));
      }
      return;
    }
    if (send) sync.changed(s.draft.diagnosisId);
  }

  void _onSync(DraftSyncEvent event) {
    final s = state.value;
    if (s == null || event.diagnosisId != s.draft.diagnosisId) return;
    switch (event) {
      case DraftSending():
        state = AsyncData(s.copyWith(draftStatus: DraftStatus.sending));
      case DraftSynced(:final draft, replacedNow: true):
        _replace(s, draft);
      case DraftSynced(:final draft):
        // The student may have gone on meanwhile: their answers stay, and wait.
        final upToDate = s.form.sameOnServer(draft.form, s.lookups);
        state = AsyncData(
          s.copyWith(
            draft: draft.copyWith(form: s.form.withPlanIdsOf(draft.onServer)),
            draftStatus: upToDate && draft.synced ? DraftStatus.sent : DraftStatus.onPhone,
          ),
        );
      case DraftSyncFailed(:final error):
        final offline = isOfflineError(error);
        state = AsyncData(
          s.copyWith(
            draftStatus: offline ? DraftStatus.onPhone : DraftStatus.refused,
            syncError: offline ? null : error,
          ),
        );
    }
  }

  /// Shows the server's newer [draft] in place of the answers. What is shown is stored
  /// again: a change made in that moment may have been stored after the replacement, and
  /// must not be sent later as if it were newer.
  void _replace(DiagnosisWizardState s, LocalDraft draft) {
    final next = s.copyWith(
      draft: draft.copyWith(form: draft.form.copyWith(step: s.step)),
      draftStatus: DraftStatus.unchanged,
      revision: s.revision + 1,
      submitting: false,
    );
    if (!next.canEdit) {
      state = AsyncData(next);
      return;
    }
    final shown = _withUploads(next);
    final arrived = !shown.form.sameAnswersAs(next.form);
    state = AsyncData(arrived ? shown.copyWith(draftStatus: DraftStatus.onPhone) : shown);
    _store(shown, send: arrived).ignore();
  }

  /// Sends the draft now (the student tapped "Try again").
  Future<void> syncNow() async {
    if (state.value case final s?) await _sync.syncNow(s.draft.diagnosisId);
  }

  /// The student has read that the server's newer draft replaced their answers.
  void dismissReplaced() {
    final s = state.value;
    if (s == null || !s.replaced) return;
    state = AsyncData(s.copyWith(draft: s.draft.copyWith(replaced: false)));
    _sync.replacementRead(s.draft).ignore();
  }

  /// [s] with the queue as it is now: an uploaded X-ray joins the form by its media id,
  /// unless the student took it off.
  DiagnosisWizardState _withUploads(DiagnosisWizardState s) {
    final form = s.form;
    final known = {...form.xrayMediaIds, ...form.removedMediaIds};
    final arrived = [
      for (final item in _uploads)
        if (item.isUploaded)
          if (item.mediaId case final id? when !known.contains(id)) id,
    ];
    return s.copyWith(
      queued: List.unmodifiable([
        for (final item in _uploads)
          if (!item.isUploaded) item,
      ]),
      form: arrived.isEmpty
          ? form
          : form.copyWith(xrayMediaIds: [...form.xrayMediaIds, ...arrived]),
    );
  }

  /// Loads the diagnosis again (retry after a failed load).
  void retry() => ref.invalidateSelf();

  void _edit(DiagnosisForm Function(DiagnosisForm form) change) {
    final s = state.value;
    if (s == null || !s.canEdit || s.submitting) return;
    _set(s, s.copyWith(form: change(s.form)));
  }

  // --- Moving between the steps -------------------------------------------------------

  /// Goes to the next part not done yet, or back to the checklist. A step with something missing marks it and stays; an X-ray
  /// still uploading does not hold the student back.
  bool next() {
    final s = state.value;
    if (s == null) return false;
    final checked = {...s.checked, s.step};
    if (s.problemsOf(s.step).any((p) => p.blocksNext)) {
      state = AsyncData(s.copyWith(checked: checked));
      return false;
    }
    final left = s.copyWith(checked: checked);
    _set(s, left.copyWith(form: s.form.copyWith(step: left.after(s.step))));
    return true;
  }

  /// Back to the checklist.
  void back() => goTo(WizardStep.review);

  /// Opens [step] from the checklist.
  void goTo(WizardStep step) => _edit((form) => form.copyWith(step: step));

  // --- The sections -------------------------------------------------------------------

  void setComplaint(String text) => _edit((form) => form.copyWith(chiefComplaint: text));

  /// Answers question [itemId] with yes, no or a text.
  void setAnswer(int itemId, String answer) => _edit((form) {
    final details = form.answerOf(itemId)?.details ?? '';
    return form.withAnswer(HistoryAnswer(itemId: itemId, answer: answer, details: details));
  });

  void setAnswerDetails(int itemId, String details) => _edit((form) {
    final answer = form.answerOf(itemId);
    return answer == null ? form : form.withAnswer(answer.copyWith(details: details));
  });

  void setToothFindings(List<ToothFinding> findings) =>
      _edit((form) => form.copyWith(toothFindings: findings));

  /// Marks site [siteId] as examined: normal, or with a finding.
  void setSite(int siteId, {required bool isNormal}) => _edit((form) {
    final note = form.findingOf(siteId)?.note ?? '';
    return form.withFinding(SoftTissueFinding(siteId: siteId, isNormal: isNormal, note: note));
  });

  void setSiteNote(int siteId, String note) => _edit((form) {
    final finding = form.findingOf(siteId);
    return finding == null ? form : form.withFinding(finding.copyWith(note: note));
  });

  void setSoftTissueNotes(String text) => _edit((form) => form.copyWith(softTissueNotes: text));

  void setIndexScores(List<IndexScore> scores) =>
      _edit((form) => form.copyWith(indexScores: scores));

  void setXrayFindings(String text) => _edit((form) => form.copyWith(xrayFindings: text));

  void setDiagnosisText(String text) => _edit((form) => form.copyWith(diagnosisText: text));

  void addPlanItem(PlanEntryRequest item) =>
      _edit((form) => form.copyWith(planItems: [...form.planItems, item]));

  void replacePlanItem(int index, PlanEntryRequest item) => _edit(
    (form) => form.copyWith(
      planItems: [for (final (i, saved) in form.planItems.indexed) i == index ? item : saved],
    ),
  );

  void removePlanItem(int index) => _edit(
    (form) => form.copyWith(
      planItems: [
        for (final (i, saved) in form.planItems.indexed)
          if (i != index) saved,
      ],
    ),
  );

  void chooseSupervisor(int supervisorId) =>
      _edit((form) => form.copyWith(supervisorId: supervisorId));

  // --- X-rays -------------------------------------------------------------------------

  /// Takes or chooses an X-ray and queues it for this diagnosis.
  Future<XrayPick> addXray(MediaSource source) async {
    final s = state.value;
    if (s == null || !s.canEdit || s.submitting || s.addingXray) {
      return XrayPick.cancelled;
    }
    state = AsyncData(s.copyWith(addingXray: true));
    try {
      final item = await ref
          .read(diagnosisXraysProvider)
          .pick(source, diagnosisId: s.form.diagnosisId, patientId: s.form.patientId);
      return item == null ? XrayPick.cancelled : XrayPick.added;
    } on CameraPermissionDeniedException {
      return XrayPick.cameraDenied;
    } on ImageCompressionException {
      return XrayPick.tooLarge;
    } finally {
      if (ref.mounted) {
        if (state.value case final now?) {
          state = AsyncData(now.copyWith(addingXray: false));
        }
      }
    }
  }

  /// Puts X-ray [mediaId], taken from the sensor images, on the diagnosis (ST-16). The
  /// server has it already, so it does not go through the upload queue. Taking the same
  /// image again gives the same id: it is on the diagnosis once, also after it was taken off.
  void attachXray(int mediaId) => _edit(
    (form) => form.xrayMediaIds.contains(mediaId)
        ? form
        : form.copyWith(
            xrayMediaIds: [...form.xrayMediaIds, mediaId],
            removedMediaIds: [
              for (final id in form.removedMediaIds)
                if (id != mediaId) id,
            ],
          ),
  );

  /// Sends a failed X-ray again.
  Future<void> retryXray(int uploadId) => ref.read(diagnosisXraysProvider).retry(uploadId);

  /// Drops an X-ray that has not uploaded.
  Future<void> removeQueuedXray(int uploadId) => ref.read(diagnosisXraysProvider).remove(uploadId);

  /// Takes uploaded X-ray [mediaId] off the diagnosis.
  void removeXray(int mediaId) {
    final s = state.value;
    if (s == null || !s.canEdit || s.submitting) return;
    _edit(
      (form) => form.copyWith(
        xrayMediaIds: [
          for (final id in form.xrayMediaIds)
            if (id != mediaId) id,
        ],
        removedMediaIds: [...form.removedMediaIds, mediaId],
      ),
    );
    ref.read(diagnosisXraysProvider).release([mediaId]).ignore();
  }

  // --- Submit -------------------------------------------------------------------------

  /// Saves every section on the server's draft, then sends it to the chosen supervisor
  /// (ST-06). Nothing is sent while a required section is missing or an X-ray is still
  /// uploading.
  Future<SubmitOutcome> submit() async {
    final s = state.value;
    if (s == null || s.submitting || !s.canEdit) {
      return const DiagnosisSubmitBusy();
    }
    final problems = s.problems;
    if (problems.isNotEmpty) {
      state = AsyncData(s.copyWith(checked: {...WizardStep.values}));
      return DiagnosisIncomplete(problems);
    }
    state = AsyncData(s.copyWith(submitting: true));
    try {
      switch (await _sync.submit(s.draft, s.form.supervisorId!)) {
        case DraftSubmitted(:final diagnosis):
          _afterSubmit(
            (now) => now.copyWith(
              submitting: false,
              draft: now.draft.copyWith(status: diagnosis.status),
            ),
          );
          return DiagnosisSubmitted(diagnosis);
        case DraftOutdated(:final draft):
          if (ref.mounted) {
            if (state.value case final now?) _replace(now, draft);
          }
          return const DiagnosisReplaced();
      }
    } on ApiError catch (error) {
      final step = _stepOf(error);
      _afterSubmit(
        (now) => now.copyWith(
          submitting: false,
          checked: {...WizardStep.values},
          form: step == null ? null : now.form.copyWith(step: step),
        ),
      );
      return DiagnosisSubmitFailed(error);
    }
  }

  void _afterSubmit(DiagnosisWizardState Function(DiagnosisWizardState) change) {
    if (!ref.mounted) return;
    if (state.value case final now?) state = AsyncData(change(now));
  }

  /// The step of the section the server refused, when its error names one.
  static WizardStep? _stepOf(ApiError error) {
    final sections = error.details['sections'];
    return WizardStep.ofSection(
      sections is List && sections.isNotEmpty ? sections.first : error.details['field'],
    );
  }
}

final diagnosisWizardViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DiagnosisWizardViewModel, DiagnosisWizardState, DiagnosisTarget>(
      DiagnosisWizardViewModel.new,
      retry: noDiagnosisRetry,
    );
