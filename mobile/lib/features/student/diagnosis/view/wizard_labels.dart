import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../model/diagnosis_checks.dart';
import '../model/wizard_step.dart';

/// The texts of the wizard's steps and of what is missing in them.
extension DiagnosisWizardLabels on AppLocalizations {
  String wizardStepName(WizardStep step) => switch (step) {
    WizardStep.complaint => diagnosisStepComplaint,
    WizardStep.history => diagnosisStepHistory,
    WizardStep.chart => diagnosisStepChart,
    WizardStep.softTissue => diagnosisStepSoftTissue,
    WizardStep.indices => diagnosisStepIndices,
    WizardStep.xrays => diagnosisStepXrays,
    WizardStep.diagnosis => diagnosisStepDiagnosis,
    WizardStep.review => diagnosisStepReview,
  };

  String diagnosisProblemText(DiagnosisProblem problem) => switch (problem) {
    DiagnosisProblem.complaintMissing => diagnosisComplaintMissing,
    DiagnosisProblem.historyUnanswered => diagnosisHistoryMissing,
    DiagnosisProblem.softTissueUnexamined => diagnosisSoftTissueMissing,
    DiagnosisProblem.xrayWaiting => diagnosisXrayWaiting,
    DiagnosisProblem.xrayFailed => diagnosisXrayFailed,
    DiagnosisProblem.diagnosisMissing => diagnosisTextMissing,
    DiagnosisProblem.planMissing => diagnosisPlanMissing,
    DiagnosisProblem.supervisorMissing => diagnosisSupervisorMissing,
  };

  /// The first of [problems] in the form's order, with its step unless that is the checklist,
  /// where the student already is.
  String diagnosisIncompleteText(Set<DiagnosisProblem> problems) {
    final first = DiagnosisProblem.values.firstWhere(problems.contains);
    final text = diagnosisProblemText(first);
    return first.step.isChecklist
        ? text
        : diagnosisIncompleteStep(wizardStepName(first.step), text);
  }

  String indexKindName(IndexKind kind) => switch (kind) {
    IndexKind.calculus => clinicalIndexCalculus,
    IndexKind.plaque => clinicalIndexPlaque,
    IndexKind.unknown => clinicalIndexOther,
  };

  /// The supervisor's name in the app's language; the other one when it is empty.
  String supervisorName(DiagnosisSupervisor supervisor) {
    final (name, other) = localeName == 'ar'
        ? (supervisor.nameAr, supervisor.nameEn)
        : (supervisor.nameEn, supervisor.nameAr);
    return name.trim().isEmpty ? other : name;
  }

  /// Teeth as a list in the reading direction's punctuation.
  String teethList(Iterable<int> teeth) =>
      diagnosisTeeth(teeth.join(localeName == 'ar' ? '، ' : ', '));
}
