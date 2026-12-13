import '../../../../shared/grading/grading.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';

/// What the supervisor reads before deciding on a step (SV-07): the step inside its case,
/// the patient, and the lookups that name the case type and hold the step's grading scheme.
class StepReview {
  const StepReview({
    required this.detail,
    required this.stepId,
    required this.patient,
    required this.lookups,
  });

  final CaseDetail detail;
  final int stepId;
  final PatientRecord patient;
  final Lookups lookups;

  Case get caseRecord => detail.caseRecord;

  /// The step under review, or null when the case no longer has it.
  CaseStep? get step {
    for (final step in detail.steps) {
      if (step.id == stepId) return step;
    }
    return null;
  }

  /// The case type's name, or null when the lookups do not have it.
  String? get caseTypeName {
    for (final type in lookups.caseTypes) {
      if (type.id == caseRecord.caseTypeId) return type.name;
    }
    return null;
  }

  /// A step with a grading scheme is approved with a grade; one without is not graded.
  bool get needsGrade => step?.gradingSchemeId != null;

  /// The step's grading scheme from the lookups (P1.15), or null.
  GradingScheme? get scheme {
    final id = step?.gradingSchemeId;
    return id == null ? null : lookups.gradingScheme(id);
  }

  /// The step names a scheme the lookups do not have (inactive, or an old cache).
  bool get schemeMissing => needsGrade && scheme == null;

  bool get caseOpen => caseRecord.status == CaseStatus.open;

  /// Only a submitted step of an open case can be approved or returned (US-07).
  bool get canDecide => step?.status == StepStatus.submitted && caseOpen;

  /// Approve is allowed with [grade] when the step can be decided and, if it is graded,
  /// [grade] fits its scheme by the server's rule (`invalid_grade` otherwise).
  bool canApproveWith(Grade? grade) {
    if (!canDecide) return false;
    if (!needsGrade) return true;
    final scheme = this.scheme;
    return scheme != null && grade != null && isValidGrade(scheme, grade);
  }

  /// Every step is approved and the case is still open (SV-08, US-16).
  bool get canComplete => detail.readyToComplete && caseOpen;

  /// The grade the step was given, read back from it.
  Grade? get givenGrade {
    final step = this.step;
    if (step == null) return null;
    if (step.gradeValue case final value?) return Grade.numeric(value);
    if (step.gradeCode case final code? when code.isNotEmpty) {
      return Grade.code(code);
    }
    return null;
  }

  /// The review after the server answered with [changed] for the step: the step replaced,
  /// and `ready_to_complete` worked out by the server's rule (every step approved, case open).
  StepReview withStep(CaseStep changed) {
    final steps = [
      for (final s in detail.steps) s.id == changed.id ? changed : s,
    ];
    return withDetail(
      detail.copyWith(
        steps: steps,
        readyToComplete:
            caseOpen && steps.every((s) => s.status == StepStatus.approved),
      ),
    );
  }

  StepReview withDetail(CaseDetail detail) => StepReview(
    detail: detail,
    stepId: stepId,
    patient: patient,
    lookups: lookups,
  );
}

/// The approve body for [grade]: a number goes as `grade_value`, a code or pass / fail as
/// `grade_code`; no grade for a step without a scheme.
StepApproveRequest approveRequest(Grade? grade) => switch (grade) {
  null => const StepApproveRequest(),
  Grade(:final value?) => StepApproveRequest(gradeValue: value),
  Grade(:final code) => StepApproveRequest(gradeCode: code),
};

/// A return needs a comment (US-07); blank text does not count.
bool isReturnCommentValid(String comment) => comment.trim().isNotEmpty;
