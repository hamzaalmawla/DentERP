// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'referrals.freezed.dart';
part 'referrals.g.dart';

/// `Referral`: GET, POST /referrals/ and accept/reject.
@freezed
abstract class Referral with _$Referral {
  @apiJson
  const factory Referral({
    required int id,
    required int patientId,
    required String patientName,
    required String patientFileNo,
    required int? diagnosisId,
    required int fromClinicId,
    required int toClinicId,
    required int referredById,
    required List<int> planItemIds,
    required String procedure,
    required String note,
    @JsonKey(unknownEnumValue: ReferralStatus.unknown)
    required ReferralStatus status,
    required DateTime sentAt,
    required int? acceptedById,
    required DateTime? acceptedAt,
    required int? assignedStudentId,
    required DateTime? assignedAt,
    required String rejectReason,
    required DateTime? rejectedAt,
    required DateTime? completedAt,
    required int ageDays,
  }) = _Referral;

  factory Referral.fromJson(Map<String, dynamic> json) =>
      _$ReferralFromJson(json);
}

/// `ReferralAssigned`: POST /referrals/{id}/assign/.
@freezed
abstract class ReferralAssigned with _$ReferralAssigned {
  @apiJson
  const factory ReferralAssigned({
    required int id,
    required int patientId,
    required String patientName,
    required String patientFileNo,
    required int? diagnosisId,
    required int fromClinicId,
    required int toClinicId,
    required int referredById,
    required List<int> planItemIds,
    required String procedure,
    required String note,
    @JsonKey(unknownEnumValue: ReferralStatus.unknown)
    required ReferralStatus status,
    required DateTime sentAt,
    required int? acceptedById,
    required DateTime? acceptedAt,
    required int? assignedStudentId,
    required DateTime? assignedAt,
    required String rejectReason,
    required DateTime? rejectedAt,
    required DateTime? completedAt,
    required int ageDays,
    required int caseId,
  }) = _ReferralAssigned;

  factory ReferralAssigned.fromJson(Map<String, dynamic> json) =>
      _$ReferralAssignedFromJson(json);
}

/// `ReferralCreateRequest`.
@freezed
abstract class ReferralCreateRequest with _$ReferralCreateRequest {
  @requestJson
  const factory ReferralCreateRequest({
    required int diagnosisId,
    required List<int> planItemIds,
    required int toClinicId,
    @Default('') String procedure,
    @Default('') String note,
  }) = _ReferralCreateRequest;

  factory ReferralCreateRequest.fromJson(Map<String, dynamic> json) =>
      _$ReferralCreateRequestFromJson(json);
}

/// `ReferralRejectRequest`.
@freezed
abstract class ReferralRejectRequest with _$ReferralRejectRequest {
  @requestJson
  const factory ReferralRejectRequest({required String reason}) =
      _ReferralRejectRequest;

  factory ReferralRejectRequest.fromJson(Map<String, dynamic> json) =>
      _$ReferralRejectRequestFromJson(json);
}

/// `ReferralAssignRequest`.
@freezed
abstract class ReferralAssignRequest with _$ReferralAssignRequest {
  @requestJson
  const factory ReferralAssignRequest({required int studentId}) =
      _ReferralAssignRequest;

  factory ReferralAssignRequest.fromJson(Map<String, dynamic> json) =>
      _$ReferralAssignRequestFromJson(json);
}

/// `Candidate`: GET /referrals/{id}/eligible-students/.
@freezed
abstract class Candidate with _$Candidate {
  @apiJson
  const factory Candidate({
    required int studentId,
    required int enrollmentId,
    required int courseId,
    required String nameAr,
    required String nameEn,
    required String? universityId,
    required int completedCount,
    required int requiredCount,
  }) = _Candidate;

  factory Candidate.fromJson(Map<String, dynamic> json) =>
      _$CandidateFromJson(json);
}
