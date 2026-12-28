import '../../../../shared/models/enums.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';

/// What the case screen shows (ST-08): the case with its steps in order, its patient and
/// the name of its case type.
class CaseFile {
  CaseFile({
    required this.detail,
    required this.patient,
    required this.caseTypeName,
  }) : steps = List<CaseStep>.unmodifiable(
         <CaseStep>[...detail.steps]
           ..sort((a, b) => a.order.compareTo(b.order)),
       );

  final CaseDetail detail;

  /// Null when the student may no longer read the patient: completing or transferring a
  /// case ends the assignment (BR-03).
  final PatientRecord? patient;

  /// Null when the lookups do not have the case type.
  final String? caseTypeName;

  /// The steps in their template order.
  final List<CaseStep> steps;

  Case get caseRecord => detail.caseRecord;

  bool get isOpen => caseRecord.status == CaseStatus.open;

  /// A case counts as done only when it is complete (US-08, BR-09), not when its steps
  /// are all approved.
  bool get isDone => caseRecord.status == CaseStatus.completed;

  /// Every step is approved, but no supervisor has confirmed the case complete yet.
  bool get waitsForConfirmation => isOpen && detail.readyToComplete;

  int get approvedSteps =>
      steps.where((s) => s.status == StepStatus.approved).length;

  CaseStep? step(int id) {
    for (final step in steps) {
      if (step.id == id) return step;
    }
    return null;
  }

  /// A step before [step] is not approved. The server refuses [step] then, unless the
  /// course allows any order (BR-06), which the API does not tell the app.
  bool earlierStepWaiting(CaseStep step) =>
      steps.any((s) => s.order < step.order && s.status != StepStatus.approved);

  /// The step to do now: the first one returned, or else the first not sent whose earlier
  /// steps are all approved. Null when the case is closed or waits for a supervisor.
  CaseStep? get nextStep {
    if (!isOpen) return null;
    for (final step in steps) {
      if (step.status == StepStatus.returned) return step;
    }
    for (final step in steps) {
      if (step.status == StepStatus.pending && !earlierStepWaiting(step)) return step;
    }
    return null;
  }

  /// The case after the server answered with [changed] for one of its steps.
  CaseFile withStep(CaseStep changed) => CaseFile(
    detail: detail.copyWith(
      steps: [for (final s in detail.steps) s.id == changed.id ? changed : s],
    ),
    patient: patient,
    caseTypeName: caseTypeName,
  );
}
