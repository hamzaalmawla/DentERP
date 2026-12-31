import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import 'diagnosis_form.dart';
import 'wizard_step.dart';

/// What stops the diagnosis from being submitted. The required sections are the server's
/// (docs/decisions.md, P1.4 item 5): the dental chart, the indices and the X-rays may stay
/// empty.
enum DiagnosisProblem {
  complaintMissing(WizardStep.complaint),

  /// A yes / no question has no answer. A text question may stay blank.
  historyUnanswered(WizardStep.history),

  /// A soft tissue site is marked neither normal nor with a finding.
  softTissueUnexamined(WizardStep.softTissue),

  /// An X-ray has not reached the server yet ("waiting to upload").
  xrayWaiting(WizardStep.xrays),

  /// An X-ray failed to upload: try it again or remove it.
  xrayFailed(WizardStep.xrays),
  diagnosisMissing(WizardStep.diagnosis),
  planMissing(WizardStep.diagnosis),
  supervisorMissing(WizardStep.review);

  const DiagnosisProblem(this.step);

  /// The step where the student solves it.
  final WizardStep step;

  /// Whether it also stops the student from moving on to the next step. An X-ray uploads
  /// while they go on; it only has to be there when the diagnosis is submitted.
  bool get blocksNext => step != WizardStep.xrays;
}

/// The yes / no questions with no answer yet, by id.
Set<int> unansweredQuestions(DiagnosisForm form, Lookups lookups) => {
  for (final item in lookups.medicalHistoryItems)
    if (isYesNo(item) && !const {answerYes, answerNo}.contains(form.answerOf(item.id)?.answer))
      item.id,
};

/// The soft tissue sites not examined yet, by id.
Set<int> unexaminedSites(DiagnosisForm form, Lookups lookups) => {
  for (final site in lookups.softTissueSites)
    if (form.findingOf(site.id) == null) site.id,
};

/// Everything that stops [form] from being submitted; empty when it can be sent.
/// [uploads] are its X-rays in the upload queue; [addingXray] while one is being prepared.
Set<DiagnosisProblem> diagnosisProblems(
  DiagnosisForm form,
  Lookups lookups, {
  List<UploadItem> uploads = const [],
  bool addingXray = false,
}) => {
  if (form.chiefComplaint.trim().isEmpty) DiagnosisProblem.complaintMissing,
  if (unansweredQuestions(form, lookups).isNotEmpty) DiagnosisProblem.historyUnanswered,
  if (unexaminedSites(form, lookups).isNotEmpty) DiagnosisProblem.softTissueUnexamined,
  if (addingXray || uploads.any((u) => u.isWaiting)) DiagnosisProblem.xrayWaiting,
  if (uploads.any((u) => u.isFailed)) DiagnosisProblem.xrayFailed,
  if (form.diagnosisText.trim().isEmpty) DiagnosisProblem.diagnosisMissing,
  if (form.planItems.isEmpty) DiagnosisProblem.planMissing,
  if (form.supervisorId == null) DiagnosisProblem.supervisorMissing,
};

/// Whether [step] holds anything the student filled in.
bool isStepFilled(DiagnosisForm form, WizardStep step) => switch (step) {
  WizardStep.complaint => form.chiefComplaint.trim().isNotEmpty,
  WizardStep.history => form.medicalHistory.isNotEmpty,
  WizardStep.chart => form.toothFindings.isNotEmpty,
  WizardStep.softTissue =>
    form.softTissueFindings.isNotEmpty || form.softTissueNotes.trim().isNotEmpty,
  WizardStep.indices => form.indexScores.isNotEmpty,
  WizardStep.xrays => form.xrayMediaIds.isNotEmpty || form.xrayFindings.trim().isNotEmpty,
  WizardStep.diagnosis => form.diagnosisText.trim().isNotEmpty || form.planItems.isNotEmpty,
  WizardStep.review => form.supervisorId != null,
};

/// Whether the answer to alert question [item] makes it a medical alert: a yes, or any
/// text for a text question (the server's rule, docs/decisions.md, P1.4 item 8).
bool isMedicalAlert(DiagnosisForm form, MedicalHistoryItem item) {
  if (!item.isAlert) return false;
  final answer = form.answerOf(item.id)?.answer.trim() ?? '';
  return isYesNo(item) ? answer == answerYes : answer.isNotEmpty;
}

/// The red banner of the wizard (US-12): an alert question answered in [form] counts as
/// answered there, so the banner follows the student's answers at once; one not answered
/// yet keeps the alert the patient's [recorded] list has for it.
List<MedicalAlert> medicalAlerts(DiagnosisForm form, Lookups lookups, List<MedicalAlert> recorded) {
  final saved = {for (final alert in recorded) alert.itemId: alert};
  final alerts = <MedicalAlert>[];
  for (final item in lookups.medicalHistoryItems) {
    final kept = saved.remove(item.id);
    final answer = form.answerOf(item.id);
    if (answer == null) {
      if (kept != null) alerts.add(kept);
    } else if (isMedicalAlert(form, item)) {
      alerts.add(
        MedicalAlert(
          itemId: item.id,
          question: item.question,
          details: isYesNo(item) ? answer.details.trim() : answer.answer.trim(),
        ),
      );
    }
  }
  // Questions that are no longer asked: the patient's record still names them.
  return [...alerts, ...saved.values];
}
