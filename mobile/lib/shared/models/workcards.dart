// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'workcards.freezed.dart';
part 'workcards.g.dart';

/// `WorkCardListItem`: GET /workcards/.
@freezed
abstract class WorkCardListItem with _$WorkCardListItem {
  @apiJson
  const factory WorkCardListItem({
    required WorkCard card,
    required WorkCardProgress progress,
  }) = _WorkCardListItem;

  factory WorkCardListItem.fromJson(Map<String, dynamic> json) =>
      _$WorkCardListItemFromJson(json);
}

/// `WorkCardDetail`: GET /workcards/{id}/.
@freezed
abstract class WorkCardDetail with _$WorkCardDetail {
  @apiJson
  const factory WorkCardDetail({
    required WorkCard card,
    required WorkCardProgress progress,
    required List<CaseDetail> cases,
  }) = _WorkCardDetail;

  factory WorkCardDetail.fromJson(Map<String, dynamic> json) =>
      _$WorkCardDetailFromJson(json);
}

/// `WorkCard`.
@freezed
abstract class WorkCard with _$WorkCard {
  @apiJson
  const factory WorkCard({
    required int id,
    required int enrollmentId,
    required int studentId,
    required int courseId,
    required int? termId,
    required String cardNo,
    required String courseNameAr,
    required String courseNameEn,
    required String termName,
  }) = _WorkCard;

  factory WorkCard.fromJson(Map<String, dynamic> json) =>
      _$WorkCardFromJson(json);
}

/// `WorkCardProgress`.
@freezed
abstract class WorkCardProgress with _$WorkCardProgress {
  @apiJson
  const factory WorkCardProgress({
    required List<Progress> items,
    required int completed,
    @JsonKey(name: 'required') required int requiredCount,
  }) = _WorkCardProgress;

  factory WorkCardProgress.fromJson(Map<String, dynamic> json) =>
      _$WorkCardProgressFromJson(json);
}

/// `Progress`.
@freezed
abstract class Progress with _$Progress {
  @apiJson
  const factory Progress({
    required int caseTypeId,
    required int completed,
    @JsonKey(name: 'required') required int requiredCount,
  }) = _Progress;

  factory Progress.fromJson(Map<String, dynamic> json) =>
      _$ProgressFromJson(json);
}

/// `CaseDetail`: GET /cases/{id}/ and POST /cases/{id}/complete/.
@freezed
abstract class CaseDetail with _$CaseDetail {
  @apiJson
  const factory CaseDetail({
    @JsonKey(name: 'case') required Case caseRecord,
    required List<CaseStep> steps,
    required bool readyToComplete,
  }) = _CaseDetail;

  factory CaseDetail.fromJson(Map<String, dynamic> json) =>
      _$CaseDetailFromJson(json);
}

/// `Case`.
@freezed
abstract class Case with _$Case {
  @apiJson
  const factory Case({
    required int id,
    required int workCardId,
    required int studentId,
    required int? courseId,
    required int patientId,
    required int caseTypeId,
    required int clinicId,
    required int? tooth,
    required int? referralId,
    required int exerciseNo,
    @JsonKey(unknownEnumValue: CaseStatus.unknown) required CaseStatus status,
    required int? completedById,
    required DateTime? completedAt,
    required DateTime? createdAt,
  }) = _Case;

  factory Case.fromJson(Map<String, dynamic> json) => _$CaseFromJson(json);
}

/// `Step`: POST /steps/{id}/submit|approve|return/.
@freezed
abstract class CaseStep with _$CaseStep {
  @apiJson
  const factory CaseStep({
    required int id,
    required int caseId,
    required int order,
    required String nameAr,
    required String nameEn,
    @JsonKey(unknownEnumValue: StepStatus.unknown) required StepStatus status,
    required bool photoRequired,
    required bool xrayRequired,
    required int? gradingSchemeId,
    required int? studentId,
    required String note,
    required DateTime? submittedAt,
    required int? supervisorId,
    // P1.18: empty while nobody decided on the step, or when the name cannot be read.
    required String supervisorNameAr,
    required String supervisorNameEn,
    required String? gradeValue,
    required String? gradeCode,
    required String comment,
    required DateTime? approvedAt,
    required DateTime? returnedAt,
    required List<int> mediaIds,
  }) = _CaseStep;

  factory CaseStep.fromJson(Map<String, dynamic> json) =>
      _$CaseStepFromJson(json);
}

/// `StepSubmitRequest`.
@freezed
abstract class StepSubmitRequest with _$StepSubmitRequest {
  @requestJson
  const factory StepSubmitRequest({
    @Default('') String note,
    List<int>? mediaIds,
  }) = _StepSubmitRequest;

  factory StepSubmitRequest.fromJson(Map<String, dynamic> json) =>
      _$StepSubmitRequestFromJson(json);
}

/// `StepApproveRequest`.
@freezed
abstract class StepApproveRequest with _$StepApproveRequest {
  @requestJson
  const factory StepApproveRequest({
    String? gradeValue,
    @Default('') String gradeCode,
    @Default('') String comment,
  }) = _StepApproveRequest;

  factory StepApproveRequest.fromJson(Map<String, dynamic> json) =>
      _$StepApproveRequestFromJson(json);
}

/// `StepReturnRequest`.
@freezed
abstract class StepReturnRequest with _$StepReturnRequest {
  @requestJson
  const factory StepReturnRequest({required String comment}) =
      _StepReturnRequest;

  factory StepReturnRequest.fromJson(Map<String, dynamic> json) =>
      _$StepReturnRequestFromJson(json);
}

/// `StepXraysRequest`: POST /steps/{id}/xrays/, X-rays the supervisor adds (SV-16).
@freezed
abstract class StepXraysRequest with _$StepXraysRequest {
  @requestJson
  const factory StepXraysRequest({required List<int> mediaIds}) =
      _StepXraysRequest;

  factory StepXraysRequest.fromJson(Map<String, dynamic> json) =>
      _$StepXraysRequestFromJson(json);
}

/// `ApprovalItem`: GET /approvals/.
@freezed
abstract class ApprovalItem with _$ApprovalItem {
  @apiJson
  const factory ApprovalItem({
    @JsonKey(unknownEnumValue: ApprovalItemType.unknown)
    required ApprovalItemType type,
    required int id,
    required int patientId,
    required int studentId,
    required int clinicId,
    required DateTime? submittedAt,
    required int? caseId,
    required int? stepOrder,
    required String stepNameAr,
    required String stepNameEn,
    // P1.16: empty when the patient or the student is not found.
    required String patientName,
    required String patientFileNo,
    required String studentNameAr,
    required String studentNameEn,
  }) = _ApprovalItem;

  factory ApprovalItem.fromJson(Map<String, dynamic> json) =>
      _$ApprovalItemFromJson(json);
}

/// `CaseToComplete`: GET /cases/to-complete/, an open case whose steps are all approved.
@freezed
abstract class CaseToComplete with _$CaseToComplete {
  @apiJson
  const factory CaseToComplete({
    required int id,
    required int clinicId,
    required int patientId,
    required String patientName,
    required String patientFileNo,
    required int studentId,
    required String studentNameAr,
    required String studentNameEn,
    required int? tooth,
    required int lastStepId,
    required DateTime? approvedAt,
  }) = _CaseToComplete;

  factory CaseToComplete.fromJson(Map<String, dynamic> json) =>
      _$CaseToCompleteFromJson(json);
}
