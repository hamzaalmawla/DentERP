import '../../../../l10n/app_localizations.dart';
import '../../../../shared/grading/grading.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/case_file.dart';

/// The localized texts of a case and its steps.
extension CaseLabels on AppLocalizations {
  String caseTypeOf(CaseFile file) =>
      file.caseTypeName ?? casesCaseTypeFallback(file.caseRecord.caseTypeId);

  /// "Step 2: Canal preparation", in the app's language (the other when it is empty).
  String stepTitle(CaseStep step) => casesStepTitle(step.order, stepName(step));

  /// "Canal preparation", in the app's language (the other when it is empty).
  String stepName(CaseStep step) {
    final (name, other) = localeName == 'ar'
        ? (step.nameAr, step.nameEn)
        : (step.nameEn, step.nameAr);
    return name.trim().isEmpty ? other : name;
  }

  /// The file number and the tooth, under the patient's name in the header.
  String caseSubtitle(CaseFile file) => [
    if (file.patient case final record?) casesFileNo(record.patient.fileNo),
    if (file.caseRecord.tooth case final tooth?) casesTooth(tooth),
  ].join(' · ');

  /// The supervisor who decided on [step], by name in the app's language (the other when it
  /// is empty), or by number when the API has no name; null while nobody decided.
  String? stepSupervisor(CaseStep step) {
    final id = step.supervisorId;
    if (id == null) return null;
    final (name, other) = localeName == 'ar'
        ? (step.supervisorNameAr, step.supervisorNameEn)
        : (step.supervisorNameEn, step.supervisorNameAr);
    final shown = name.trim().isEmpty ? other.trim() : name.trim();
    return shown.isEmpty ? casesSupervisor(id) : casesSupervisorName(shown);
  }

  /// The grade the supervisor gave [step]; null while it has none.
  String? stepGrade(CaseStep step) {
    if (step.gradeValue case final value?) {
      final number = num.tryParse(value);
      return casesGrade(number == null ? value : formatGradeBound(number));
    }
    return switch (step.gradeCode?.trim() ?? '') {
      '' => null,
      Grade.passCode => casesGrade(gradingPass),
      Grade.failCode => casesGrade(gradingFail),
      final code => casesGrade(code),
    };
  }
}

StatusChip caseStatusChip(AppLocalizations l10n, CaseStatus status) =>
    switch (status) {
      CaseStatus.open => StatusChip(
        label: l10n.casesStatusOpen,
        tone: StatusTone.info,
      ),
      CaseStatus.completed => StatusChip(
        label: l10n.casesStatusCompleted,
        tone: StatusTone.success,
      ),
      CaseStatus.cancelled => StatusChip(label: l10n.casesStatusCancelled),
      CaseStatus.unknown => StatusChip(label: l10n.casesStatusUnknown),
    };

StatusChip stepStatusChip(
  AppLocalizations l10n,
  StepStatus status, {
  bool onTint = false,
}) =>
    switch (status) {
      StepStatus.pending => StatusChip(label: l10n.casesStepPending),
      StepStatus.submitted => StatusChip(
        label: l10n.casesStepSubmitted,
        tone: StatusTone.info,
      ),
      StepStatus.approved => StatusChip(
        label: l10n.casesStepApproved,
        tone: StatusTone.success,
      ),
      StepStatus.returned => StatusChip(
        label: l10n.casesStepReturned,
        tone: StatusTone.danger,
        onTint: onTint,
      ),
      StepStatus.unknown => StatusChip(label: l10n.casesStatusUnknown),
    };
