// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workcards.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkCardListItem _$WorkCardListItemFromJson(Map<String, dynamic> json) =>
    _WorkCardListItem(
      card: WorkCard.fromJson(json['card'] as Map<String, dynamic>),
      progress: WorkCardProgress.fromJson(
        json['progress'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$WorkCardListItemToJson(_WorkCardListItem instance) =>
    <String, dynamic>{
      'card': instance.card.toJson(),
      'progress': instance.progress.toJson(),
    };

_WorkCardDetail _$WorkCardDetailFromJson(Map<String, dynamic> json) =>
    _WorkCardDetail(
      card: WorkCard.fromJson(json['card'] as Map<String, dynamic>),
      progress: WorkCardProgress.fromJson(
        json['progress'] as Map<String, dynamic>,
      ),
      cases: (json['cases'] as List<dynamic>)
          .map((e) => CaseDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WorkCardDetailToJson(_WorkCardDetail instance) =>
    <String, dynamic>{
      'card': instance.card.toJson(),
      'progress': instance.progress.toJson(),
      'cases': instance.cases.map((e) => e.toJson()).toList(),
    };

_WorkCard _$WorkCardFromJson(Map<String, dynamic> json) => _WorkCard(
  id: (json['id'] as num).toInt(),
  enrollmentId: (json['enrollment_id'] as num).toInt(),
  studentId: (json['student_id'] as num).toInt(),
  courseId: (json['course_id'] as num).toInt(),
  termId: (json['term_id'] as num?)?.toInt(),
  cardNo: json['card_no'] as String,
  courseNameAr: json['course_name_ar'] as String,
  courseNameEn: json['course_name_en'] as String,
  termName: json['term_name'] as String,
);

Map<String, dynamic> _$WorkCardToJson(_WorkCard instance) => <String, dynamic>{
  'id': instance.id,
  'enrollment_id': instance.enrollmentId,
  'student_id': instance.studentId,
  'course_id': instance.courseId,
  'term_id': instance.termId,
  'card_no': instance.cardNo,
  'course_name_ar': instance.courseNameAr,
  'course_name_en': instance.courseNameEn,
  'term_name': instance.termName,
};

_WorkCardProgress _$WorkCardProgressFromJson(Map<String, dynamic> json) =>
    _WorkCardProgress(
      items: (json['items'] as List<dynamic>)
          .map((e) => Progress.fromJson(e as Map<String, dynamic>))
          .toList(),
      completed: (json['completed'] as num).toInt(),
      requiredCount: (json['required'] as num).toInt(),
    );

Map<String, dynamic> _$WorkCardProgressToJson(_WorkCardProgress instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'completed': instance.completed,
      'required': instance.requiredCount,
    };

_Progress _$ProgressFromJson(Map<String, dynamic> json) => _Progress(
  caseTypeId: (json['case_type_id'] as num).toInt(),
  completed: (json['completed'] as num).toInt(),
  requiredCount: (json['required'] as num).toInt(),
);

Map<String, dynamic> _$ProgressToJson(_Progress instance) => <String, dynamic>{
  'case_type_id': instance.caseTypeId,
  'completed': instance.completed,
  'required': instance.requiredCount,
};

_CaseDetail _$CaseDetailFromJson(Map<String, dynamic> json) => _CaseDetail(
  caseRecord: Case.fromJson(json['case'] as Map<String, dynamic>),
  steps: (json['steps'] as List<dynamic>)
      .map((e) => CaseStep.fromJson(e as Map<String, dynamic>))
      .toList(),
  readyToComplete: json['ready_to_complete'] as bool,
);

Map<String, dynamic> _$CaseDetailToJson(_CaseDetail instance) =>
    <String, dynamic>{
      'case': instance.caseRecord.toJson(),
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'ready_to_complete': instance.readyToComplete,
    };

_Case _$CaseFromJson(Map<String, dynamic> json) => _Case(
  id: (json['id'] as num).toInt(),
  workCardId: (json['work_card_id'] as num).toInt(),
  studentId: (json['student_id'] as num).toInt(),
  courseId: (json['course_id'] as num?)?.toInt(),
  patientId: (json['patient_id'] as num).toInt(),
  caseTypeId: (json['case_type_id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  tooth: (json['tooth'] as num?)?.toInt(),
  referralId: (json['referral_id'] as num?)?.toInt(),
  exerciseNo: (json['exercise_no'] as num).toInt(),
  status: $enumDecode(
    _$CaseStatusEnumMap,
    json['status'],
    unknownValue: CaseStatus.unknown,
  ),
  completedById: (json['completed_by_id'] as num?)?.toInt(),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$CaseToJson(_Case instance) => <String, dynamic>{
  'id': instance.id,
  'work_card_id': instance.workCardId,
  'student_id': instance.studentId,
  'course_id': instance.courseId,
  'patient_id': instance.patientId,
  'case_type_id': instance.caseTypeId,
  'clinic_id': instance.clinicId,
  'tooth': instance.tooth,
  'referral_id': instance.referralId,
  'exercise_no': instance.exerciseNo,
  'status': _$CaseStatusEnumMap[instance.status]!,
  'completed_by_id': instance.completedById,
  'completed_at': instance.completedAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$CaseStatusEnumMap = {
  CaseStatus.open: 'open',
  CaseStatus.completed: 'completed',
  CaseStatus.cancelled: 'cancelled',
  CaseStatus.unknown: 'unknown',
};

_CaseStep _$CaseStepFromJson(Map<String, dynamic> json) => _CaseStep(
  id: (json['id'] as num).toInt(),
  caseId: (json['case_id'] as num).toInt(),
  order: (json['order'] as num).toInt(),
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  status: $enumDecode(
    _$StepStatusEnumMap,
    json['status'],
    unknownValue: StepStatus.unknown,
  ),
  photoRequired: json['photo_required'] as bool,
  xrayRequired: json['xray_required'] as bool,
  gradingSchemeId: (json['grading_scheme_id'] as num?)?.toInt(),
  studentId: (json['student_id'] as num?)?.toInt(),
  note: json['note'] as String,
  submittedAt: json['submitted_at'] == null
      ? null
      : DateTime.parse(json['submitted_at'] as String),
  supervisorId: (json['supervisor_id'] as num?)?.toInt(),
  supervisorNameAr: json['supervisor_name_ar'] as String,
  supervisorNameEn: json['supervisor_name_en'] as String,
  gradeValue: json['grade_value'] as String?,
  gradeCode: json['grade_code'] as String?,
  comment: json['comment'] as String,
  approvedAt: json['approved_at'] == null
      ? null
      : DateTime.parse(json['approved_at'] as String),
  returnedAt: json['returned_at'] == null
      ? null
      : DateTime.parse(json['returned_at'] as String),
  mediaIds: (json['media_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$CaseStepToJson(_CaseStep instance) => <String, dynamic>{
  'id': instance.id,
  'case_id': instance.caseId,
  'order': instance.order,
  'name_ar': instance.nameAr,
  'name_en': instance.nameEn,
  'status': _$StepStatusEnumMap[instance.status]!,
  'photo_required': instance.photoRequired,
  'xray_required': instance.xrayRequired,
  'grading_scheme_id': instance.gradingSchemeId,
  'student_id': instance.studentId,
  'note': instance.note,
  'submitted_at': instance.submittedAt?.toIso8601String(),
  'supervisor_id': instance.supervisorId,
  'supervisor_name_ar': instance.supervisorNameAr,
  'supervisor_name_en': instance.supervisorNameEn,
  'grade_value': instance.gradeValue,
  'grade_code': instance.gradeCode,
  'comment': instance.comment,
  'approved_at': instance.approvedAt?.toIso8601String(),
  'returned_at': instance.returnedAt?.toIso8601String(),
  'media_ids': instance.mediaIds,
};

const _$StepStatusEnumMap = {
  StepStatus.pending: 'pending',
  StepStatus.submitted: 'submitted',
  StepStatus.approved: 'approved',
  StepStatus.returned: 'returned',
  StepStatus.unknown: 'unknown',
};

_StepSubmitRequest _$StepSubmitRequestFromJson(Map<String, dynamic> json) =>
    _StepSubmitRequest(
      note: json['note'] as String? ?? '',
      mediaIds: (json['media_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$StepSubmitRequestToJson(_StepSubmitRequest instance) =>
    <String, dynamic>{'note': instance.note, 'media_ids': ?instance.mediaIds};

_StepApproveRequest _$StepApproveRequestFromJson(Map<String, dynamic> json) =>
    _StepApproveRequest(
      gradeValue: json['grade_value'] as String?,
      gradeCode: json['grade_code'] as String? ?? '',
      comment: json['comment'] as String? ?? '',
    );

Map<String, dynamic> _$StepApproveRequestToJson(_StepApproveRequest instance) =>
    <String, dynamic>{
      'grade_value': ?instance.gradeValue,
      'grade_code': instance.gradeCode,
      'comment': instance.comment,
    };

_StepReturnRequest _$StepReturnRequestFromJson(Map<String, dynamic> json) =>
    _StepReturnRequest(comment: json['comment'] as String);

Map<String, dynamic> _$StepReturnRequestToJson(_StepReturnRequest instance) =>
    <String, dynamic>{'comment': instance.comment};

_StepXraysRequest _$StepXraysRequestFromJson(Map<String, dynamic> json) =>
    _StepXraysRequest(
      mediaIds: (json['media_ids'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$StepXraysRequestToJson(_StepXraysRequest instance) =>
    <String, dynamic>{'media_ids': instance.mediaIds};

_ApprovalItem _$ApprovalItemFromJson(Map<String, dynamic> json) =>
    _ApprovalItem(
      type: $enumDecode(
        _$ApprovalItemTypeEnumMap,
        json['type'],
        unknownValue: ApprovalItemType.unknown,
      ),
      id: (json['id'] as num).toInt(),
      patientId: (json['patient_id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
      caseId: (json['case_id'] as num?)?.toInt(),
      stepOrder: (json['step_order'] as num?)?.toInt(),
      stepNameAr: json['step_name_ar'] as String,
      stepNameEn: json['step_name_en'] as String,
      patientName: json['patient_name'] as String,
      patientFileNo: json['patient_file_no'] as String,
      studentNameAr: json['student_name_ar'] as String,
      studentNameEn: json['student_name_en'] as String,
    );

Map<String, dynamic> _$ApprovalItemToJson(_ApprovalItem instance) =>
    <String, dynamic>{
      'type': _$ApprovalItemTypeEnumMap[instance.type]!,
      'id': instance.id,
      'patient_id': instance.patientId,
      'student_id': instance.studentId,
      'clinic_id': instance.clinicId,
      'submitted_at': instance.submittedAt?.toIso8601String(),
      'case_id': instance.caseId,
      'step_order': instance.stepOrder,
      'step_name_ar': instance.stepNameAr,
      'step_name_en': instance.stepNameEn,
      'patient_name': instance.patientName,
      'patient_file_no': instance.patientFileNo,
      'student_name_ar': instance.studentNameAr,
      'student_name_en': instance.studentNameEn,
    };

const _$ApprovalItemTypeEnumMap = {
  ApprovalItemType.diagnosis: 'diagnosis',
  ApprovalItemType.step: 'step',
  ApprovalItemType.unknown: 'unknown',
};

_CaseToComplete _$CaseToCompleteFromJson(Map<String, dynamic> json) =>
    _CaseToComplete(
      id: (json['id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      patientId: (json['patient_id'] as num).toInt(),
      patientName: json['patient_name'] as String,
      patientFileNo: json['patient_file_no'] as String,
      studentId: (json['student_id'] as num).toInt(),
      studentNameAr: json['student_name_ar'] as String,
      studentNameEn: json['student_name_en'] as String,
      tooth: (json['tooth'] as num?)?.toInt(),
      lastStepId: (json['last_step_id'] as num).toInt(),
      approvedAt: json['approved_at'] == null
          ? null
          : DateTime.parse(json['approved_at'] as String),
    );

Map<String, dynamic> _$CaseToCompleteToJson(_CaseToComplete instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clinic_id': instance.clinicId,
      'patient_id': instance.patientId,
      'patient_name': instance.patientName,
      'patient_file_no': instance.patientFileNo,
      'student_id': instance.studentId,
      'student_name_ar': instance.studentNameAr,
      'student_name_en': instance.studentNameEn,
      'tooth': instance.tooth,
      'last_step_id': instance.lastStepId,
      'approved_at': instance.approvedAt?.toIso8601String(),
    };
