// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lookups.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Lookups _$LookupsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['grading_schemes'],
    disallowNullValues: const ['grading_schemes'],
  );
  return _Lookups(
    version: (json['version'] as num).toInt(),
    departments: (json['departments'] as List<dynamic>)
        .map((e) => NamedItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    caseTypes: (json['case_types'] as List<dynamic>)
        .map((e) => CaseType.fromJson(e as Map<String, dynamic>))
        .toList(),
    treatmentTypes: (json['treatment_types'] as List<dynamic>)
        .map((e) => TreatmentType.fromJson(e as Map<String, dynamic>))
        .toList(),
    toothCodes: (json['tooth_codes'] as List<dynamic>)
        .map((e) => ToothCode.fromJson(e as Map<String, dynamic>))
        .toList(),
    medicalHistoryItems: (json['medical_history_items'] as List<dynamic>)
        .map((e) => MedicalHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    softTissueSites: (json['soft_tissue_sites'] as List<dynamic>)
        .map((e) => SoftTissueSite.fromJson(e as Map<String, dynamic>))
        .toList(),
    indexDefinitions: (json['index_definitions'] as List<dynamic>)
        .map((e) => IndexDefinition.fromJson(e as Map<String, dynamic>))
        .toList(),
    checklistItems: (json['checklist_items'] as List<dynamic>)
        .map((e) => NamedItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    faultCategories: (json['fault_categories'] as List<dynamic>)
        .map((e) => FaultCategory.fromJson(e as Map<String, dynamic>))
        .toList(),
    sessions: (json['sessions'] as List<dynamic>)
        .map((e) => Session.fromJson(e as Map<String, dynamic>))
        .toList(),
    settings: LookupSettings.fromJson(json['settings'] as Map<String, dynamic>),
    gradingSchemes:
        (json['grading_schemes'] as List<dynamic>?)
            ?.map((e) => GradingScheme.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <GradingScheme>[],
  );
}

Map<String, dynamic> _$LookupsToJson(_Lookups instance) => <String, dynamic>{
  'version': instance.version,
  'departments': instance.departments.map((e) => e.toJson()).toList(),
  'case_types': instance.caseTypes.map((e) => e.toJson()).toList(),
  'treatment_types': instance.treatmentTypes.map((e) => e.toJson()).toList(),
  'tooth_codes': instance.toothCodes.map((e) => e.toJson()).toList(),
  'medical_history_items': instance.medicalHistoryItems
      .map((e) => e.toJson())
      .toList(),
  'soft_tissue_sites': instance.softTissueSites.map((e) => e.toJson()).toList(),
  'index_definitions': instance.indexDefinitions
      .map((e) => e.toJson())
      .toList(),
  'checklist_items': instance.checklistItems.map((e) => e.toJson()).toList(),
  'fault_categories': instance.faultCategories.map((e) => e.toJson()).toList(),
  'sessions': instance.sessions.map((e) => e.toJson()).toList(),
  'settings': instance.settings.toJson(),
  'grading_schemes': instance.gradingSchemes.map((e) => e.toJson()).toList(),
};

_NamedItem _$NamedItemFromJson(Map<String, dynamic> json) =>
    _NamedItem(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$NamedItemToJson(_NamedItem instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_SoftTissueSite _$SoftTissueSiteFromJson(Map<String, dynamic> json) =>
    _SoftTissueSite(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      area: $enumDecode(
        _$MouthAreaEnumMap,
        json['area'],
        unknownValue: MouthArea.unknown,
      ),
    );

Map<String, dynamic> _$SoftTissueSiteToJson(_SoftTissueSite instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'area': _$MouthAreaEnumMap[instance.area]!,
    };

const _$MouthAreaEnumMap = {
  MouthArea.lips: 'lips',
  MouthArea.cheeks: 'cheeks',
  MouthArea.gums: 'gums',
  MouthArea.tongue: 'tongue',
  MouthArea.floor: 'floor',
  MouthArea.hardPalate: 'hard_palate',
  MouthArea.softPalate: 'soft_palate',
  MouthArea.throat: 'throat',
  MouthArea.other: 'other',
  MouthArea.unknown: 'unknown',
};

_CaseType _$CaseTypeFromJson(Map<String, dynamic> json) => _CaseType(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  kind: $enumDecode(
    _$CaseKindEnumMap,
    json['kind'],
    unknownValue: CaseKind.unknown,
  ),
);

Map<String, dynamic> _$CaseTypeToJson(_CaseType instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'kind': _$CaseKindEnumMap[instance.kind]!,
};

const _$CaseKindEnumMap = {
  CaseKind.clinical: 'clinical',
  CaseKind.lab: 'lab',
  CaseKind.unknown: 'unknown',
};

_TreatmentType _$TreatmentTypeFromJson(Map<String, dynamic> json) =>
    _TreatmentType(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      departmentId: (json['department_id'] as num).toInt(),
      caseTypeId: (json['case_type_id'] as num).toInt(),
    );

Map<String, dynamic> _$TreatmentTypeToJson(_TreatmentType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'department_id': instance.departmentId,
      'case_type_id': instance.caseTypeId,
    };

_ToothCode _$ToothCodeFromJson(Map<String, dynamic> json) => _ToothCode(
  id: (json['id'] as num).toInt(),
  letter: json['letter'] as String,
  meaning: json['meaning'] as String,
  color: json['color'] as String,
);

Map<String, dynamic> _$ToothCodeToJson(_ToothCode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'letter': instance.letter,
      'meaning': instance.meaning,
      'color': instance.color,
    };

_MedicalHistoryItem _$MedicalHistoryItemFromJson(Map<String, dynamic> json) =>
    _MedicalHistoryItem(
      id: (json['id'] as num).toInt(),
      question: json['question'] as String,
      answerType: $enumDecode(
        _$AnswerTypeEnumMap,
        json['answer_type'],
        unknownValue: AnswerType.unknown,
      ),
      isAlert: json['is_alert'] as bool,
    );

Map<String, dynamic> _$MedicalHistoryItemToJson(_MedicalHistoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'answer_type': _$AnswerTypeEnumMap[instance.answerType]!,
      'is_alert': instance.isAlert,
    };

const _$AnswerTypeEnumMap = {
  AnswerType.yesNo: 'yes_no',
  AnswerType.yesNoDetails: 'yes_no_details',
  AnswerType.text: 'text',
  AnswerType.unknown: 'unknown',
};

_IndexDefinition _$IndexDefinitionFromJson(Map<String, dynamic> json) =>
    _IndexDefinition(
      id: (json['id'] as num).toInt(),
      kind: $enumDecode(
        _$IndexKindEnumMap,
        json['kind'],
        unknownValue: IndexKind.unknown,
      ),
      tooth: (json['tooth'] as num).toInt(),
      surface: $enumDecode(
        _$SurfaceEnumMap,
        json['surface'],
        unknownValue: Surface.unknown,
      ),
      minScore: (json['min_score'] as num).toInt(),
      maxScore: (json['max_score'] as num).toInt(),
    );

Map<String, dynamic> _$IndexDefinitionToJson(_IndexDefinition instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$IndexKindEnumMap[instance.kind]!,
      'tooth': instance.tooth,
      'surface': _$SurfaceEnumMap[instance.surface]!,
      'min_score': instance.minScore,
      'max_score': instance.maxScore,
    };

const _$IndexKindEnumMap = {
  IndexKind.calculus: 'calculus',
  IndexKind.plaque: 'plaque',
  IndexKind.unknown: 'unknown',
};

const _$SurfaceEnumMap = {
  Surface.buccal: 'buccal',
  Surface.lingual: 'lingual',
  Surface.unknown: 'unknown',
};

_FaultCategory _$FaultCategoryFromJson(Map<String, dynamic> json) =>
    _FaultCategory(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      blocksChair: json['blocks_chair'] as bool,
    );

Map<String, dynamic> _$FaultCategoryToJson(_FaultCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'blocks_chair': instance.blocksChair,
    };

_Session _$SessionFromJson(Map<String, dynamic> json) => _Session(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  startTime: json['start_time'] as String,
  endTime: json['end_time'] as String,
  clinicId: (json['clinic_id'] as num?)?.toInt(),
  clinicType: $enumDecodeNullable(
    _$ClinicTypeEnumMap,
    json['clinic_type'],
    unknownValue: ClinicType.unknown,
  ),
);

Map<String, dynamic> _$SessionToJson(_Session instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'start_time': instance.startTime,
  'end_time': instance.endTime,
  'clinic_id': instance.clinicId,
  'clinic_type': _$ClinicTypeEnumMap[instance.clinicType],
};

const _$ClinicTypeEnumMap = {
  ClinicType.diagnosis: 'diagnosis',
  ClinicType.treatment: 'treatment',
  ClinicType.lab: 'lab',
  ClinicType.unknown: 'unknown',
};

_LookupSettings _$LookupSettingsFromJson(Map<String, dynamic> json) =>
    _LookupSettings(
      photoMaxMb: (json['photo_max_mb'] as num?)?.toInt(),
      roundMorningStart: json['round_morning_start'] as String?,
      roundMorningEnd: json['round_morning_end'] as String?,
      roundAfternoonStart: json['round_afternoon_start'] as String?,
      roundAfternoonEnd: json['round_afternoon_end'] as String?,
    );

Map<String, dynamic> _$LookupSettingsToJson(_LookupSettings instance) =>
    <String, dynamic>{
      'photo_max_mb': instance.photoMaxMb,
      'round_morning_start': instance.roundMorningStart,
      'round_morning_end': instance.roundMorningEnd,
      'round_afternoon_start': instance.roundAfternoonStart,
      'round_afternoon_end': instance.roundAfternoonEnd,
    };
