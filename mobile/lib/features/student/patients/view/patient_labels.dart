import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';

/// The localized names and chip tones of the statuses on the patient screens.
extension PatientLabels on AppLocalizations {
  String sexName(Sex sex) => switch (sex) {
    Sex.male => patientsSexMale,
    Sex.female => patientsSexFemale,
    Sex.unknown => patientsStatusUnknown,
  };

  String purposeName(AssignmentPurpose purpose) => switch (purpose) {
    AssignmentPurpose.diagnosis => patientsPurposeDiagnosis,
    AssignmentPurpose.treatment => patientsPurposeTreatment,
    AssignmentPurpose.unknown => patientsStatusUnknown,
  };

  String diagnosisStatusName(DiagnosisStatus status) => switch (status) {
    DiagnosisStatus.draft => patientsDiagnosisStatusDraft,
    DiagnosisStatus.submitted => patientsDiagnosisStatusSubmitted,
    DiagnosisStatus.approved => patientsDiagnosisStatusApproved,
    DiagnosisStatus.returned => patientsDiagnosisStatusReturned,
    DiagnosisStatus.unknown => patientsStatusUnknown,
  };

  String planStatusName(PlanItemStatus status) => switch (status) {
    PlanItemStatus.planned => patientsPlanStatusPlanned,
    PlanItemStatus.referred => patientsPlanStatusReferred,
    PlanItemStatus.done => patientsPlanStatusDone,
    PlanItemStatus.cancelled => patientsPlanStatusCancelled,
    PlanItemStatus.unknown => patientsStatusUnknown,
  };

  String referralStatusName(ReferralStatus status) => switch (status) {
    ReferralStatus.sent => patientsReferralStatusSent,
    ReferralStatus.accepted => patientsReferralStatusAccepted,
    ReferralStatus.rejected => patientsReferralStatusRejected,
    ReferralStatus.assigned => patientsReferralStatusAssigned,
    ReferralStatus.inTreatment => patientsReferralStatusInTreatment,
    ReferralStatus.completed => patientsReferralStatusCompleted,
    ReferralStatus.unknown => patientsStatusUnknown,
  };

  String mediaKindName(MediaKind kind) => switch (kind) {
    MediaKind.photo => patientsMediaKindPhoto,
    MediaKind.xray => patientsMediaKindXray,
    MediaKind.unknown => patientsStatusUnknown,
  };
}

StatusTone diagnosisTone(DiagnosisStatus status) => switch (status) {
  DiagnosisStatus.approved => StatusTone.success,
  DiagnosisStatus.submitted => StatusTone.info,
  DiagnosisStatus.returned => StatusTone.danger,
  DiagnosisStatus.draft || DiagnosisStatus.unknown => StatusTone.neutral,
};

StatusTone planTone(PlanItemStatus status) => switch (status) {
  PlanItemStatus.done => StatusTone.success,
  PlanItemStatus.referred => StatusTone.info,
  PlanItemStatus.cancelled => StatusTone.danger,
  PlanItemStatus.planned || PlanItemStatus.unknown => StatusTone.neutral,
};

StatusTone referralTone(ReferralStatus status) => switch (status) {
  ReferralStatus.completed => StatusTone.success,
  ReferralStatus.rejected => StatusTone.danger,
  ReferralStatus.inTreatment || ReferralStatus.assigned => StatusTone.info,
  ReferralStatus.sent || ReferralStatus.accepted => StatusTone.warning,
  ReferralStatus.unknown => StatusTone.neutral,
};
