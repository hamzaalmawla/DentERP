// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referrals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Referral _$ReferralFromJson(Map<String, dynamic> json) => _Referral(
  id: (json['id'] as num).toInt(),
  patientId: (json['patient_id'] as num).toInt(),
  patientName: json['patient_name'] as String,
  patientFileNo: json['patient_file_no'] as String,
  diagnosisId: (json['diagnosis_id'] as num?)?.toInt(),
  fromClinicId: (json['from_clinic_id'] as num).toInt(),
  toClinicId: (json['to_clinic_id'] as num).toInt(),
  referredById: (json['referred_by_id'] as num).toInt(),
  planItemIds: (json['plan_item_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  procedure: json['procedure'] as String,
  note: json['note'] as String,
  status: $enumDecode(
    _$ReferralStatusEnumMap,
    json['status'],
    unknownValue: ReferralStatus.unknown,
  ),
  sentAt: DateTime.parse(json['sent_at'] as String),
  acceptedById: (json['accepted_by_id'] as num?)?.toInt(),
  acceptedAt: json['accepted_at'] == null
      ? null
      : DateTime.parse(json['accepted_at'] as String),
  assignedStudentId: (json['assigned_student_id'] as num?)?.toInt(),
  assignedAt: json['assigned_at'] == null
      ? null
      : DateTime.parse(json['assigned_at'] as String),
  rejectReason: json['reject_reason'] as String,
  rejectedAt: json['rejected_at'] == null
      ? null
      : DateTime.parse(json['rejected_at'] as String),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  ageDays: (json['age_days'] as num).toInt(),
);

Map<String, dynamic> _$ReferralToJson(_Referral instance) => <String, dynamic>{
  'id': instance.id,
  'patient_id': instance.patientId,
  'patient_name': instance.patientName,
  'patient_file_no': instance.patientFileNo,
  'diagnosis_id': instance.diagnosisId,
  'from_clinic_id': instance.fromClinicId,
  'to_clinic_id': instance.toClinicId,
  'referred_by_id': instance.referredById,
  'plan_item_ids': instance.planItemIds,
  'procedure': instance.procedure,
  'note': instance.note,
  'status': _$ReferralStatusEnumMap[instance.status]!,
  'sent_at': instance.sentAt.toIso8601String(),
  'accepted_by_id': instance.acceptedById,
  'accepted_at': instance.acceptedAt?.toIso8601String(),
  'assigned_student_id': instance.assignedStudentId,
  'assigned_at': instance.assignedAt?.toIso8601String(),
  'reject_reason': instance.rejectReason,
  'rejected_at': instance.rejectedAt?.toIso8601String(),
  'completed_at': instance.completedAt?.toIso8601String(),
  'age_days': instance.ageDays,
};

const _$ReferralStatusEnumMap = {
  ReferralStatus.sent: 'sent',
  ReferralStatus.accepted: 'accepted',
  ReferralStatus.rejected: 'rejected',
  ReferralStatus.assigned: 'assigned',
  ReferralStatus.inTreatment: 'in_treatment',
  ReferralStatus.completed: 'completed',
  ReferralStatus.unknown: 'unknown',
};

_ReferralAssigned _$ReferralAssignedFromJson(Map<String, dynamic> json) =>
    _ReferralAssigned(
      id: (json['id'] as num).toInt(),
      patientId: (json['patient_id'] as num).toInt(),
      patientName: json['patient_name'] as String,
      patientFileNo: json['patient_file_no'] as String,
      diagnosisId: (json['diagnosis_id'] as num?)?.toInt(),
      fromClinicId: (json['from_clinic_id'] as num).toInt(),
      toClinicId: (json['to_clinic_id'] as num).toInt(),
      referredById: (json['referred_by_id'] as num).toInt(),
      planItemIds: (json['plan_item_ids'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      procedure: json['procedure'] as String,
      note: json['note'] as String,
      status: $enumDecode(
        _$ReferralStatusEnumMap,
        json['status'],
        unknownValue: ReferralStatus.unknown,
      ),
      sentAt: DateTime.parse(json['sent_at'] as String),
      acceptedById: (json['accepted_by_id'] as num?)?.toInt(),
      acceptedAt: json['accepted_at'] == null
          ? null
          : DateTime.parse(json['accepted_at'] as String),
      assignedStudentId: (json['assigned_student_id'] as num?)?.toInt(),
      assignedAt: json['assigned_at'] == null
          ? null
          : DateTime.parse(json['assigned_at'] as String),
      rejectReason: json['reject_reason'] as String,
      rejectedAt: json['rejected_at'] == null
          ? null
          : DateTime.parse(json['rejected_at'] as String),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
      ageDays: (json['age_days'] as num).toInt(),
      caseId: (json['case_id'] as num).toInt(),
    );

Map<String, dynamic> _$ReferralAssignedToJson(_ReferralAssigned instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patient_id': instance.patientId,
      'patient_name': instance.patientName,
      'patient_file_no': instance.patientFileNo,
      'diagnosis_id': instance.diagnosisId,
      'from_clinic_id': instance.fromClinicId,
      'to_clinic_id': instance.toClinicId,
      'referred_by_id': instance.referredById,
      'plan_item_ids': instance.planItemIds,
      'procedure': instance.procedure,
      'note': instance.note,
      'status': _$ReferralStatusEnumMap[instance.status]!,
      'sent_at': instance.sentAt.toIso8601String(),
      'accepted_by_id': instance.acceptedById,
      'accepted_at': instance.acceptedAt?.toIso8601String(),
      'assigned_student_id': instance.assignedStudentId,
      'assigned_at': instance.assignedAt?.toIso8601String(),
      'reject_reason': instance.rejectReason,
      'rejected_at': instance.rejectedAt?.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
      'age_days': instance.ageDays,
      'case_id': instance.caseId,
    };

_ReferralCreateRequest _$ReferralCreateRequestFromJson(
  Map<String, dynamic> json,
) => _ReferralCreateRequest(
  diagnosisId: (json['diagnosis_id'] as num).toInt(),
  planItemIds: (json['plan_item_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  toClinicId: (json['to_clinic_id'] as num).toInt(),
  procedure: json['procedure'] as String? ?? '',
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$ReferralCreateRequestToJson(
  _ReferralCreateRequest instance,
) => <String, dynamic>{
  'diagnosis_id': instance.diagnosisId,
  'plan_item_ids': instance.planItemIds,
  'to_clinic_id': instance.toClinicId,
  'procedure': instance.procedure,
  'note': instance.note,
};

_ReferralRejectRequest _$ReferralRejectRequestFromJson(
  Map<String, dynamic> json,
) => _ReferralRejectRequest(reason: json['reason'] as String);

Map<String, dynamic> _$ReferralRejectRequestToJson(
  _ReferralRejectRequest instance,
) => <String, dynamic>{'reason': instance.reason};

_ReferralAssignRequest _$ReferralAssignRequestFromJson(
  Map<String, dynamic> json,
) => _ReferralAssignRequest(studentId: (json['student_id'] as num).toInt());

Map<String, dynamic> _$ReferralAssignRequestToJson(
  _ReferralAssignRequest instance,
) => <String, dynamic>{'student_id': instance.studentId};

_Candidate _$CandidateFromJson(Map<String, dynamic> json) => _Candidate(
  studentId: (json['student_id'] as num).toInt(),
  enrollmentId: (json['enrollment_id'] as num).toInt(),
  courseId: (json['course_id'] as num).toInt(),
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  universityId: json['university_id'] as String?,
  completedCount: (json['completed_count'] as num).toInt(),
  requiredCount: (json['required_count'] as num).toInt(),
);

Map<String, dynamic> _$CandidateToJson(_Candidate instance) =>
    <String, dynamic>{
      'student_id': instance.studentId,
      'enrollment_id': instance.enrollmentId,
      'course_id': instance.courseId,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'university_id': instance.universityId,
      'completed_count': instance.completedCount,
      'required_count': instance.requiredCount,
    };
