// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'patients.freezed.dart';
part 'patients.g.dart';

/// `PatientRow`: A row of GET /patients/ (a `Paginated<PatientRow>`).
@freezed
abstract class PatientRow with _$PatientRow {
  @apiJson
  const factory PatientRow({
    required int id,
    required String fileNo,
    required String fullName,
    @JsonKey(unknownEnumValue: Sex.unknown) required Sex sex,
    @DateOnlyConverter() required DateTime? dateOfBirth,
    required String? nationalId,
    required String phone,
    required String job,
    required String address,
    required DateTime registeredAt,
    required List<MedicalAlert> alerts,
  }) = _PatientRow;

  factory PatientRow.fromJson(Map<String, dynamic> json) =>
      _$PatientRowFromJson(json);
}

/// `Patient`.
@freezed
abstract class Patient with _$Patient {
  @apiJson
  const factory Patient({
    required int id,
    required String fileNo,
    required String fullName,
    @JsonKey(unknownEnumValue: Sex.unknown) required Sex sex,
    @DateOnlyConverter() required DateTime? dateOfBirth,
    required String? nationalId,
    required String phone,
    required String job,
    required String address,
    required DateTime registeredAt,
  }) = _Patient;

  factory Patient.fromJson(Map<String, dynamic> json) =>
      _$PatientFromJson(json);
}

/// `PatientSummary`.
@freezed
abstract class PatientSummary with _$PatientSummary {
  @apiJson
  const factory PatientSummary({
    required int id,
    required String fileNo,
    required String fullName,
    @JsonKey(unknownEnumValue: Sex.unknown) required Sex sex,
    @DateOnlyConverter() required DateTime? dateOfBirth,
  }) = _PatientSummary;

  factory PatientSummary.fromJson(Map<String, dynamic> json) =>
      _$PatientSummaryFromJson(json);
}

/// `PatientRecord`: GET /patients/{id}/.
@freezed
abstract class PatientRecord with _$PatientRecord {
  @apiJson
  const factory PatientRecord({
    required List<MedicalAlert> alerts,
    required Patient patient,
    required List<Assignment> assignments,
  }) = _PatientRecord;

  factory PatientRecord.fromJson(Map<String, dynamic> json) =>
      _$PatientRecordFromJson(json);
}

/// `MedicalAlert`.
@freezed
abstract class MedicalAlert with _$MedicalAlert {
  @apiJson
  const factory MedicalAlert({
    required int itemId,
    required String question,
    required String details,
  }) = _MedicalAlert;

  factory MedicalAlert.fromJson(Map<String, dynamic> json) =>
      _$MedicalAlertFromJson(json);
}

/// `Assignment`.
@freezed
abstract class Assignment with _$Assignment {
  @apiJson
  const factory Assignment({
    required int id,
    required int studentId,
    required String studentNameAr,
    required String studentNameEn,
    @JsonKey(unknownEnumValue: AssignmentPurpose.unknown)
    required AssignmentPurpose purpose,
    required int? caseId,
    required DateTime startedAt,
  }) = _Assignment;

  factory Assignment.fromJson(Map<String, dynamic> json) =>
      _$AssignmentFromJson(json);
}

/// `TransferRequestRequest`: POST /patients/{id}/transfer/ body.
@freezed
abstract class TransferRequest with _$TransferRequest {
  @requestJson
  const factory TransferRequest({
    required int toStudentId,
    required String reason,
    int? fromStudentId,
  }) = _TransferRequest;

  factory TransferRequest.fromJson(Map<String, dynamic> json) =>
      _$TransferRequestFromJson(json);
}

/// `Transfer`: POST /patients/{id}/transfer/.
@freezed
abstract class Transfer with _$Transfer {
  @apiJson
  const factory Transfer({
    required int id,
    required int patientId,
    required int fromStudentId,
    required int toStudentId,
    required String reason,
    required DateTime at,
    required List<int> movedCaseIds,
  }) = _Transfer;

  factory Transfer.fromJson(Map<String, dynamic> json) =>
      _$TransferFromJson(json);
}

/// `QueueEntry`: GET /diagnosis-queue/ and POST /diagnosis-queue/{id}/assign/.
@freezed
abstract class QueueEntry with _$QueueEntry {
  @apiJson
  const factory QueueEntry({
    required int id,
    required PatientSummary patient,
    required int clinicId,
    @JsonKey(unknownEnumValue: QueueEntryStatus.unknown)
    required QueueEntryStatus status,
    required DateTime sentAt,
    required int? assignedStudentId,
    required DateTime? assignedAt,
  }) = _QueueEntry;

  factory QueueEntry.fromJson(Map<String, dynamic> json) =>
      _$QueueEntryFromJson(json);
}

/// `CancelQueueEntryRequest`: POST /diagnosis-queue/{id}/cancel/ body.
@freezed
abstract class CancelQueueEntryRequest with _$CancelQueueEntryRequest {
  @requestJson
  const factory CancelQueueEntryRequest({required String reason}) =
      _CancelQueueEntryRequest;

  factory CancelQueueEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$CancelQueueEntryRequestFromJson(json);
}

/// `AssignRequest`: POST /diagnosis-queue/{id}/assign/ body.
@freezed
abstract class AssignRequest with _$AssignRequest {
  @requestJson
  const factory AssignRequest({required int studentId}) = _AssignRequest;

  factory AssignRequest.fromJson(Map<String, dynamic> json) =>
      _$AssignRequestFromJson(json);
}
