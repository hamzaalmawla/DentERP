import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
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
      other is DiagnosisTarget &&
      other.patientId == patientId &&
      other.diagnosisId == diagnosisId;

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

/// The API refused it; the student's answers are kept.
final class DiagnosisSubmitFailed extends SubmitOutcome {
  const DiagnosisSubmitFailed(this.error);

  final ApiError error;
}

/// It is on its way already, or cannot be submitted any more.
final class DiagnosisSubmitBusy extends SubmitOutcome {
  const DiagnosisSubmitBusy();
}

/// What the wizard shows.
class DiagnosisWizardState {
  const DiagnosisWizardState({
    required this.form,
    required this.opened,
    required this.status,
    required this.patient,
    required this.lookups,
    this.queued = const [],
    this.addingXray = false,
    this.submitting = false,
    this.checked = const {},
  });

  final DiagnosisForm form;

  /// The form as it was opened, to know whether anything changed.
  final DiagnosisForm opened;
  final DiagnosisStatus status;
  final PatientRecord patient;
  final Lookups lookups;

  /// The X-rays in the upload queue that have not uploaded yet; the uploaded ones are
  /// [DiagnosisForm.xrayMediaIds].
  final List<UploadItem> queued;

  /// An X-ray was picked and is being prepared.
  final bool addingXray;
  final bool submitting;

  /// The steps the student tried to leave or submit: they mark what is missing.
  final Set<WizardStep> checked;

  WizardStep get step => form.step;

  /// A draft or a returned diagnosis; a submitted or approved one is locked.
  bool get canEdit =>
      status == DiagnosisStatus.draft || status == DiagnosisStatus.returned;

  bool get hasChanges => canEdit && !form.sameAnswersAs(opened);

  /// The red banner's items (US-12), with the answers given so far.
  List<MedicalAlert> get alerts => medicalAlerts(form, lookups, patient.alerts);

  Set<DiagnosisProblem> get problems =>
      diagnosisProblems(form, lookups, uploads: queued, addingXray: addingXray);

  Set<DiagnosisProblem> problemsOf(WizardStep step) => {
    for (final problem in problems)
      if (problem.step == step) problem,
  };

  /// What [step] marks now: nothing until the student tried to leave it or to submit.
  Set<DiagnosisProblem> shownProblemsOf(WizardStep step) =>
      checked.contains(step) ? problemsOf(step) : const {};

  DiagnosisWizardState copyWith({
    DiagnosisForm? form,
    DiagnosisForm? opened,
    DiagnosisStatus? status,
    List<UploadItem>? queued,
    bool? addingXray,
    bool? submitting,
    Set<WizardStep>? checked,
  }) => DiagnosisWizardState(
    form: form ?? this.form,
    opened: opened ?? this.opened,
    status: status ?? this.status,
    patient: patient,
    lookups: lookups,
    queued: queued ?? this.queued,
    addingXray: addingXray ?? this.addingXray,
    submitting: submitting ?? this.submitting,
    checked: checked ?? this.checked,
  );
}

/// The diagnosis wizard (ST-05, ST-06, US-11): the eight F1 steps on one
/// [DiagnosisForm], then submit to the chosen supervisor.
class DiagnosisWizardViewModel extends AsyncNotifier<DiagnosisWizardState> {
  DiagnosisWizardViewModel(this.target);

  final DiagnosisTarget target;

  List<UploadItem> _uploads = const [];

  @override
  Future<DiagnosisWizardState> build() async {
    final repository = ref.read(diagnosisRepositoryProvider);
    final lookups = await ref.read(lookupsProvider.future);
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
    final form = DiagnosisForm.fromDiagnosis(diagnosis);
    final opened = DiagnosisWizardState(
      form: form,
      opened: form,
      status: diagnosis.status,
      patient: patient,
      lookups: lookups,
    );
    if (!opened.canEdit) return opened;
    _uploads = const [];
    final subscription = ref
        .read(diagnosisXraysProvider)
        .watch(diagnosis.id)
        .listen(_onUploads);
    ref.onDispose(subscription.cancel);
    return _withUploads(opened);
  }

  void _onUploads(List<UploadItem> items) {
    _uploads = items;
    final s = state.value;
    if (s != null) state = AsyncData(_withUploads(s));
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
    state = AsyncData(s.copyWith(form: change(s.form)));
  }

  // --- Moving between the steps -------------------------------------------------------

  /// Goes to the next step. A step with something missing marks it and stays; an X-ray
  /// still uploading does not hold the student back.
  bool next() {
    final s = state.value;
    if (s == null) return false;
    final checked = {...s.checked, s.step};
    if (s.problemsOf(s.step).any((p) => p.blocksNext)) {
      state = AsyncData(s.copyWith(checked: checked));
      return false;
    }
    state = AsyncData(
      s.copyWith(
        checked: checked,
        form: s.form.copyWith(step: s.step.next),
      ),
    );
    return true;
  }

  void back() {
    if (state.value case final s?) goTo(s.step.previous);
  }

  /// Opens [step] directly (the list of steps, or a line of the review).
  void goTo(WizardStep step) => _edit((form) => form.copyWith(step: step));

  // --- The sections -------------------------------------------------------------------

  void setComplaint(String text) =>
      _edit((form) => form.copyWith(chiefComplaint: text));

  /// Answers question [itemId] with yes, no or a text.
  void setAnswer(int itemId, String answer) => _edit((form) {
    final details = form.answerOf(itemId)?.details ?? '';
    return form.withAnswer(
      HistoryAnswer(itemId: itemId, answer: answer, details: details),
    );
  });

  void setAnswerDetails(int itemId, String details) => _edit((form) {
    final answer = form.answerOf(itemId);
    return answer == null
        ? form
        : form.withAnswer(answer.copyWith(details: details));
  });

  void setToothFindings(List<ToothFinding> findings) =>
      _edit((form) => form.copyWith(toothFindings: findings));

  /// Marks site [siteId] as examined: normal, or with a finding.
  void setSite(int siteId, {required bool isNormal}) => _edit((form) {
    final note = form.findingOf(siteId)?.note ?? '';
    return form.withFinding(
      SoftTissueFinding(siteId: siteId, isNormal: isNormal, note: note),
    );
  });

  void setSiteNote(int siteId, String note) => _edit((form) {
    final finding = form.findingOf(siteId);
    return finding == null
        ? form
        : form.withFinding(finding.copyWith(note: note));
  });

  void setSoftTissueNotes(String text) =>
      _edit((form) => form.copyWith(softTissueNotes: text));

  void setIndexScores(List<IndexScore> scores) =>
      _edit((form) => form.copyWith(indexScores: scores));

  void setXrayFindings(String text) =>
      _edit((form) => form.copyWith(xrayFindings: text));

  void setDiagnosisText(String text) =>
      _edit((form) => form.copyWith(diagnosisText: text));

  void addPlanItem(PlanEntryRequest item) =>
      _edit((form) => form.copyWith(planItems: [...form.planItems, item]));

  void replacePlanItem(int index, PlanEntryRequest item) => _edit(
    (form) => form.copyWith(
      planItems: [
        for (final (i, saved) in form.planItems.indexed)
          i == index ? item : saved,
      ],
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
          .pick(
            source,
            diagnosisId: s.form.diagnosisId,
            patientId: s.form.patientId,
          );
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

  /// Sends a failed X-ray again.
  Future<void> retryXray(int uploadId) =>
      ref.read(diagnosisXraysProvider).retry(uploadId);

  /// Drops an X-ray that has not uploaded.
  Future<void> removeQueuedXray(int uploadId) =>
      ref.read(diagnosisXraysProvider).remove(uploadId);

  /// Takes uploaded X-ray [mediaId] off the diagnosis.
  void removeXray(int mediaId) => _edit(
    (form) => form.copyWith(
      xrayMediaIds: [
        for (final id in form.xrayMediaIds)
          if (id != mediaId) id,
      ],
      removedMediaIds: [...form.removedMediaIds, mediaId],
    ),
  );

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
    final repository = ref.read(diagnosisRepositoryProvider);
    final form = s.form;
    state = AsyncData(s.copyWith(submitting: true));
    try {
      final saved = await repository.save(
        form.diagnosisId,
        form.toRequest(s.lookups),
      );
      // The new plan items have ids now: a second try changes them, not adds them again.
      _afterSubmit(
        (now) => now.copyWith(
          form: now.form.copyWith(
            planItems: DiagnosisForm.planEntriesOf(saved),
          ),
        ),
      );
      final sent = await repository.submit(
        form.diagnosisId,
        form.supervisorId!,
      );
      _afterSubmit(
        (now) => now.copyWith(submitting: false, status: sent.status),
      );
      return DiagnosisSubmitted(sent);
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

  void _afterSubmit(
    DiagnosisWizardState Function(DiagnosisWizardState) change,
  ) {
    if (!ref.mounted) return;
    if (state.value case final now?) state = AsyncData(change(now));
  }

  /// The step of the section the server refused, when its error names one.
  static WizardStep? _stepOf(ApiError error) {
    final sections = error.details['sections'];
    return WizardStep.ofSection(
      sections is List && sections.isNotEmpty
          ? sections.first
          : error.details['field'],
    );
  }
}

final diagnosisWizardViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DiagnosisWizardViewModel, DiagnosisWizardState, DiagnosisTarget>(
      DiagnosisWizardViewModel.new,
      retry: noDiagnosisRetry,
    );
