// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'diagnoses.freezed.dart';
part 'diagnoses.g.dart';

/// `Diagnosis`: GET, PATCH /diagnoses/{id}/ and its actions.
@freezed
abstract class Diagnosis with _$Diagnosis {
  @apiJson
  const factory Diagnosis({
    required int id,
    required int patientId,
    required int studentId,
    required int clinicId,
    @JsonKey(unknownEnumValue: DiagnosisStatus.unknown)
    required DiagnosisStatus status,
    required int version,
    required int? previousId,
    required int? supervisorId,
    required String chiefComplaint,
    required List<HistoryAnswer> medicalHistory,
    required List<ToothFinding> toothFindings,
    required List<SoftTissueFinding> softTissueFindings,
    required String softTissueNotes,
    required List<IndexScore> indexScores,
    required String xrayFindings,
    required List<int> xrayMediaIds,
    required String diagnosisText,
    required List<PlanItem> planItems,
    required String returnComment,
    required DateTime createdAt,
    required DateTime? submittedAt,
    required DateTime? returnedAt,
    required DateTime? approvedAt,
  }) = _Diagnosis;

  factory Diagnosis.fromJson(Map<String, dynamic> json) =>
      _$DiagnosisFromJson(json);
}

/// `HistoryAnswer`: also the HistoryAnswerRequest schema.
@freezed
abstract class HistoryAnswer with _$HistoryAnswer {
  @apiJson
  const factory HistoryAnswer({
    required int itemId,
    required String answer,
    @Default('') String details,
  }) = _HistoryAnswer;

  factory HistoryAnswer.fromJson(Map<String, dynamic> json) =>
      _$HistoryAnswerFromJson(json);
}

/// `ToothFinding`: also the ToothFindingRequest schema.
@freezed
abstract class ToothFinding with _$ToothFinding {
  @apiJson
  const factory ToothFinding({required int tooth, required int codeId}) =
      _ToothFinding;

  factory ToothFinding.fromJson(Map<String, dynamic> json) =>
      _$ToothFindingFromJson(json);
}

/// `SoftTissueFinding`: also the SoftTissueFindingRequest schema.
@freezed
abstract class SoftTissueFinding with _$SoftTissueFinding {
  @apiJson
  const factory SoftTissueFinding({
    required int siteId,
    required bool isNormal,
    @Default('') String note,
  }) = _SoftTissueFinding;

  factory SoftTissueFinding.fromJson(Map<String, dynamic> json) =>
      _$SoftTissueFindingFromJson(json);
}

/// `IndexScore`: also the IndexScoreRequest schema.
@freezed
abstract class IndexScore with _$IndexScore {
  @apiJson
  const factory IndexScore({required int definitionId, required int score}) =
      _IndexScore;

  factory IndexScore.fromJson(Map<String, dynamic> json) =>
      _$IndexScoreFromJson(json);
}

/// `PlanItem`.
@freezed
abstract class PlanItem with _$PlanItem {
  @apiJson
  const factory PlanItem({
    required int id,
    required int treatmentTypeId,
    required int departmentId,
    required List<int> teeth,
    required String note,
    @JsonKey(unknownEnumValue: PlanItemStatus.unknown)
    required PlanItemStatus status,
  }) = _PlanItem;

  factory PlanItem.fromJson(Map<String, dynamic> json) =>
      _$PlanItemFromJson(json);
}

/// `PlanEntryRequest`.
@freezed
abstract class PlanEntryRequest with _$PlanEntryRequest {
  @requestJson
  const factory PlanEntryRequest({
    int? id,
    required int treatmentTypeId,
    List<int>? teeth,
    @Default('') String note,
  }) = _PlanEntryRequest;

  factory PlanEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$PlanEntryRequestFromJson(json);
}

/// `CreateRequest`: POST /diagnoses/ body.
@freezed
abstract class CreateDiagnosisRequest with _$CreateDiagnosisRequest {
  @requestJson
  const factory CreateDiagnosisRequest({
    required int patientId,
    @Default(false) bool revise,
  }) = _CreateDiagnosisRequest;

  factory CreateDiagnosisRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateDiagnosisRequestFromJson(json);
}

/// `PatchedDraftUpdateRequest`: PATCH /diagnoses/{id}/ body: only the sections set are sent.
@freezed
abstract class DraftUpdateRequest with _$DraftUpdateRequest {
  @requestJson
  const factory DraftUpdateRequest({
    String? chiefComplaint,
    List<HistoryAnswer>? medicalHistory,
    List<ToothFinding>? toothFindings,
    List<SoftTissueFinding>? softTissueFindings,
    String? softTissueNotes,
    List<IndexScore>? indexScores,
    String? xrayFindings,
    List<int>? xrayMediaIds,
    String? diagnosisText,
    List<PlanEntryRequest>? planItems,
  }) = _DraftUpdateRequest;

  factory DraftUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$DraftUpdateRequestFromJson(json);
}

/// `DiagnosisSupervisor`: GET /diagnoses/{id}/supervisors/.
@freezed
abstract class DiagnosisSupervisor with _$DiagnosisSupervisor {
  @apiJson
  const factory DiagnosisSupervisor({
    required int id,
    required String nameAr,
    required String nameEn,
  }) = _DiagnosisSupervisor;

  factory DiagnosisSupervisor.fromJson(Map<String, dynamic> json) =>
      _$DiagnosisSupervisorFromJson(json);
}

/// `DiagnosisToRefer`: GET /diagnoses/to-refer/.
@freezed
abstract class DiagnosisToRefer with _$DiagnosisToRefer {
  @apiJson
  const factory DiagnosisToRefer({
    required int id,
    required int patientId,
    required String patientName,
    required String patientFileNo,
    required int clinicId,
    required DateTime? approvedAt,
    required int itemsToRefer,
  }) = _DiagnosisToRefer;

  factory DiagnosisToRefer.fromJson(Map<String, dynamic> json) =>
      _$DiagnosisToReferFromJson(json);
}

/// `SubmitRequest`: POST /diagnoses/{id}/submit/ body.
@freezed
abstract class SubmitDiagnosisRequest with _$SubmitDiagnosisRequest {
  @requestJson
  const factory SubmitDiagnosisRequest({required int supervisorId}) =
      _SubmitDiagnosisRequest;

  factory SubmitDiagnosisRequest.fromJson(Map<String, dynamic> json) =>
      _$SubmitDiagnosisRequestFromJson(json);
}

/// `ReturnRequest`: POST /diagnoses/{id}/return/ body.
@freezed
abstract class ReturnDiagnosisRequest with _$ReturnDiagnosisRequest {
  @requestJson
  const factory ReturnDiagnosisRequest({required String comment}) =
      _ReturnDiagnosisRequest;

  factory ReturnDiagnosisRequest.fromJson(Map<String, dynamic> json) =>
      _$ReturnDiagnosisRequestFromJson(json);
}

/// `AddXraysRequest`: POST /diagnoses/{id}/xrays/, X-rays the supervisor adds (SV-16).
@freezed
abstract class AddXraysRequest with _$AddXraysRequest {
  @requestJson
  const factory AddXraysRequest({required List<int> mediaIds}) =
      _AddXraysRequest;

  factory AddXraysRequest.fromJson(Map<String, dynamic> json) =>
      _$AddXraysRequestFromJson(json);
}
