// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnoses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Diagnosis _$DiagnosisFromJson(Map<String, dynamic> json) => _Diagnosis(
  id: (json['id'] as num).toInt(),
  patientId: (json['patient_id'] as num).toInt(),
  studentId: (json['student_id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  status: $enumDecode(
    _$DiagnosisStatusEnumMap,
    json['status'],
    unknownValue: DiagnosisStatus.unknown,
  ),
  version: (json['version'] as num).toInt(),
  previousId: (json['previous_id'] as num?)?.toInt(),
  supervisorId: (json['supervisor_id'] as num?)?.toInt(),
  chiefComplaint: json['chief_complaint'] as String,
  medicalHistory: (json['medical_history'] as List<dynamic>)
      .map((e) => HistoryAnswer.fromJson(e as Map<String, dynamic>))
      .toList(),
  toothFindings: (json['tooth_findings'] as List<dynamic>)
      .map((e) => ToothFinding.fromJson(e as Map<String, dynamic>))
      .toList(),
  softTissueFindings: (json['soft_tissue_findings'] as List<dynamic>)
      .map((e) => SoftTissueFinding.fromJson(e as Map<String, dynamic>))
      .toList(),
  softTissueNotes: json['soft_tissue_notes'] as String,
  indexScores: (json['index_scores'] as List<dynamic>)
      .map((e) => IndexScore.fromJson(e as Map<String, dynamic>))
      .toList(),
  xrayFindings: json['xray_findings'] as String,
  xrayMediaIds: (json['xray_media_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  diagnosisText: json['diagnosis_text'] as String,
  planItems: (json['plan_items'] as List<dynamic>)
      .map((e) => PlanItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  returnComment: json['return_comment'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  submittedAt: json['submitted_at'] == null
      ? null
      : DateTime.parse(json['submitted_at'] as String),
  returnedAt: json['returned_at'] == null
      ? null
      : DateTime.parse(json['returned_at'] as String),
  approvedAt: json['approved_at'] == null
      ? null
      : DateTime.parse(json['approved_at'] as String),
);

Map<String, dynamic> _$DiagnosisToJson(
  _Diagnosis instance,
) => <String, dynamic>{
  'id': instance.id,
  'patient_id': instance.patientId,
  'student_id': instance.studentId,
  'clinic_id': instance.clinicId,
  'status': _$DiagnosisStatusEnumMap[instance.status]!,
  'version': instance.version,
  'previous_id': instance.previousId,
  'supervisor_id': instance.supervisorId,
  'chief_complaint': instance.chiefComplaint,
  'medical_history': instance.medicalHistory.map((e) => e.toJson()).toList(),
  'tooth_findings': instance.toothFindings.map((e) => e.toJson()).toList(),
  'soft_tissue_findings': instance.softTissueFindings
      .map((e) => e.toJson())
      .toList(),
  'soft_tissue_notes': instance.softTissueNotes,
  'index_scores': instance.indexScores.map((e) => e.toJson()).toList(),
  'xray_findings': instance.xrayFindings,
  'xray_media_ids': instance.xrayMediaIds,
  'diagnosis_text': instance.diagnosisText,
  'plan_items': instance.planItems.map((e) => e.toJson()).toList(),
  'return_comment': instance.returnComment,
  'created_at': instance.createdAt.toIso8601String(),
  'submitted_at': instance.submittedAt?.toIso8601String(),
  'returned_at': instance.returnedAt?.toIso8601String(),
  'approved_at': instance.approvedAt?.toIso8601String(),
};

const _$DiagnosisStatusEnumMap = {
  DiagnosisStatus.draft: 'draft',
  DiagnosisStatus.submitted: 'submitted',
  DiagnosisStatus.approved: 'approved',
  DiagnosisStatus.returned: 'returned',
  DiagnosisStatus.unknown: 'unknown',
};

_HistoryAnswer _$HistoryAnswerFromJson(Map<String, dynamic> json) =>
    _HistoryAnswer(
      itemId: (json['item_id'] as num).toInt(),
      answer: json['answer'] as String,
      details: json['details'] as String? ?? '',
    );

Map<String, dynamic> _$HistoryAnswerToJson(_HistoryAnswer instance) =>
    <String, dynamic>{
      'item_id': instance.itemId,
      'answer': instance.answer,
      'details': instance.details,
    };

_ToothFinding _$ToothFindingFromJson(Map<String, dynamic> json) =>
    _ToothFinding(
      tooth: (json['tooth'] as num).toInt(),
      codeId: (json['code_id'] as num).toInt(),
    );

Map<String, dynamic> _$ToothFindingToJson(_ToothFinding instance) =>
    <String, dynamic>{'tooth': instance.tooth, 'code_id': instance.codeId};

_SoftTissueFinding _$SoftTissueFindingFromJson(Map<String, dynamic> json) =>
    _SoftTissueFinding(
      siteId: (json['site_id'] as num).toInt(),
      isNormal: json['is_normal'] as bool,
      note: json['note'] as String? ?? '',
    );

Map<String, dynamic> _$SoftTissueFindingToJson(_SoftTissueFinding instance) =>
    <String, dynamic>{
      'site_id': instance.siteId,
      'is_normal': instance.isNormal,
      'note': instance.note,
    };

_IndexScore _$IndexScoreFromJson(Map<String, dynamic> json) => _IndexScore(
  definitionId: (json['definition_id'] as num).toInt(),
  score: (json['score'] as num).toInt(),
);

Map<String, dynamic> _$IndexScoreToJson(_IndexScore instance) =>
    <String, dynamic>{
      'definition_id': instance.definitionId,
      'score': instance.score,
    };

_PlanItem _$PlanItemFromJson(Map<String, dynamic> json) => _PlanItem(
  id: (json['id'] as num).toInt(),
  treatmentTypeId: (json['treatment_type_id'] as num).toInt(),
  departmentId: (json['department_id'] as num).toInt(),
  teeth: (json['teeth'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  note: json['note'] as String,
  status: $enumDecode(
    _$PlanItemStatusEnumMap,
    json['status'],
    unknownValue: PlanItemStatus.unknown,
  ),
);

Map<String, dynamic> _$PlanItemToJson(_PlanItem instance) => <String, dynamic>{
  'id': instance.id,
  'treatment_type_id': instance.treatmentTypeId,
  'department_id': instance.departmentId,
  'teeth': instance.teeth,
  'note': instance.note,
  'status': _$PlanItemStatusEnumMap[instance.status]!,
};

const _$PlanItemStatusEnumMap = {
  PlanItemStatus.planned: 'planned',
  PlanItemStatus.referred: 'referred',
  PlanItemStatus.done: 'done',
  PlanItemStatus.cancelled: 'cancelled',
  PlanItemStatus.unknown: 'unknown',
};

_PlanEntryRequest _$PlanEntryRequestFromJson(Map<String, dynamic> json) =>
    _PlanEntryRequest(
      id: (json['id'] as num?)?.toInt(),
      treatmentTypeId: (json['treatment_type_id'] as num).toInt(),
      teeth: (json['teeth'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      note: json['note'] as String? ?? '',
    );

Map<String, dynamic> _$PlanEntryRequestToJson(_PlanEntryRequest instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'treatment_type_id': instance.treatmentTypeId,
      'teeth': ?instance.teeth,
      'note': instance.note,
    };

_CreateDiagnosisRequest _$CreateDiagnosisRequestFromJson(
  Map<String, dynamic> json,
) => _CreateDiagnosisRequest(
  patientId: (json['patient_id'] as num).toInt(),
  revise: json['revise'] as bool? ?? false,
);

Map<String, dynamic> _$CreateDiagnosisRequestToJson(
  _CreateDiagnosisRequest instance,
) => <String, dynamic>{
  'patient_id': instance.patientId,
  'revise': instance.revise,
};

_DraftUpdateRequest _$DraftUpdateRequestFromJson(Map<String, dynamic> json) =>
    _DraftUpdateRequest(
      chiefComplaint: json['chief_complaint'] as String?,
      medicalHistory: (json['medical_history'] as List<dynamic>?)
          ?.map((e) => HistoryAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
      toothFindings: (json['tooth_findings'] as List<dynamic>?)
          ?.map((e) => ToothFinding.fromJson(e as Map<String, dynamic>))
          .toList(),
      softTissueFindings: (json['soft_tissue_findings'] as List<dynamic>?)
          ?.map((e) => SoftTissueFinding.fromJson(e as Map<String, dynamic>))
          .toList(),
      softTissueNotes: json['soft_tissue_notes'] as String?,
      indexScores: (json['index_scores'] as List<dynamic>?)
          ?.map((e) => IndexScore.fromJson(e as Map<String, dynamic>))
          .toList(),
      xrayFindings: json['xray_findings'] as String?,
      xrayMediaIds: (json['xray_media_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      diagnosisText: json['diagnosis_text'] as String?,
      planItems: (json['plan_items'] as List<dynamic>?)
          ?.map((e) => PlanEntryRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DraftUpdateRequestToJson(
  _DraftUpdateRequest instance,
) => <String, dynamic>{
  'chief_complaint': ?instance.chiefComplaint,
  'medical_history': ?instance.medicalHistory?.map((e) => e.toJson()).toList(),
  'tooth_findings': ?instance.toothFindings?.map((e) => e.toJson()).toList(),
  'soft_tissue_findings': ?instance.softTissueFindings
      ?.map((e) => e.toJson())
      .toList(),
  'soft_tissue_notes': ?instance.softTissueNotes,
  'index_scores': ?instance.indexScores?.map((e) => e.toJson()).toList(),
  'xray_findings': ?instance.xrayFindings,
  'xray_media_ids': ?instance.xrayMediaIds,
  'diagnosis_text': ?instance.diagnosisText,
  'plan_items': ?instance.planItems?.map((e) => e.toJson()).toList(),
};

_DiagnosisSupervisor _$DiagnosisSupervisorFromJson(Map<String, dynamic> json) =>
    _DiagnosisSupervisor(
      id: (json['id'] as num).toInt(),
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
    );

Map<String, dynamic> _$DiagnosisSupervisorToJson(
  _DiagnosisSupervisor instance,
) => <String, dynamic>{
  'id': instance.id,
  'name_ar': instance.nameAr,
  'name_en': instance.nameEn,
};

_DiagnosisToRefer _$DiagnosisToReferFromJson(Map<String, dynamic> json) =>
    _DiagnosisToRefer(
      id: (json['id'] as num).toInt(),
      patientId: (json['patient_id'] as num).toInt(),
      patientName: json['patient_name'] as String,
      patientFileNo: json['patient_file_no'] as String,
      clinicId: (json['clinic_id'] as num).toInt(),
      approvedAt: json['approved_at'] == null
          ? null
          : DateTime.parse(json['approved_at'] as String),
      itemsToRefer: (json['items_to_refer'] as num).toInt(),
    );

Map<String, dynamic> _$DiagnosisToReferToJson(_DiagnosisToRefer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patient_id': instance.patientId,
      'patient_name': instance.patientName,
      'patient_file_no': instance.patientFileNo,
      'clinic_id': instance.clinicId,
      'approved_at': instance.approvedAt?.toIso8601String(),
      'items_to_refer': instance.itemsToRefer,
    };

_SubmitDiagnosisRequest _$SubmitDiagnosisRequestFromJson(
  Map<String, dynamic> json,
) => _SubmitDiagnosisRequest(
  supervisorId: (json['supervisor_id'] as num).toInt(),
);

Map<String, dynamic> _$SubmitDiagnosisRequestToJson(
  _SubmitDiagnosisRequest instance,
) => <String, dynamic>{'supervisor_id': instance.supervisorId};

_ReturnDiagnosisRequest _$ReturnDiagnosisRequestFromJson(
  Map<String, dynamic> json,
) => _ReturnDiagnosisRequest(comment: json['comment'] as String);

Map<String, dynamic> _$ReturnDiagnosisRequestToJson(
  _ReturnDiagnosisRequest instance,
) => <String, dynamic>{'comment': instance.comment};

_AddXraysRequest _$AddXraysRequestFromJson(Map<String, dynamic> json) =>
    _AddXraysRequest(
      mediaIds: (json['media_ids'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$AddXraysRequestToJson(_AddXraysRequest instance) =>
    <String, dynamic>{'media_ids': instance.mediaIds};
