// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patients.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PatientRow _$PatientRowFromJson(Map<String, dynamic> json) => _PatientRow(
  id: (json['id'] as num).toInt(),
  fileNo: json['file_no'] as String,
  fullName: json['full_name'] as String,
  sex: $enumDecode(_$SexEnumMap, json['sex'], unknownValue: Sex.unknown),
  dateOfBirth: _$JsonConverterFromJson<String, DateTime>(
    json['date_of_birth'],
    const DateOnlyConverter().fromJson,
  ),
  nationalId: json['national_id'] as String?,
  phone: json['phone'] as String,
  job: json['job'] as String,
  address: json['address'] as String,
  registeredAt: DateTime.parse(json['registered_at'] as String),
  alerts: (json['alerts'] as List<dynamic>)
      .map((e) => MedicalAlert.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PatientRowToJson(_PatientRow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'file_no': instance.fileNo,
      'full_name': instance.fullName,
      'sex': _$SexEnumMap[instance.sex]!,
      'date_of_birth': _$JsonConverterToJson<String, DateTime>(
        instance.dateOfBirth,
        const DateOnlyConverter().toJson,
      ),
      'national_id': instance.nationalId,
      'phone': instance.phone,
      'job': instance.job,
      'address': instance.address,
      'registered_at': instance.registeredAt.toIso8601String(),
      'alerts': instance.alerts.map((e) => e.toJson()).toList(),
    };

const _$SexEnumMap = {
  Sex.male: 'male',
  Sex.female: 'female',
  Sex.unknown: 'unknown',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

_Patient _$PatientFromJson(Map<String, dynamic> json) => _Patient(
  id: (json['id'] as num).toInt(),
  fileNo: json['file_no'] as String,
  fullName: json['full_name'] as String,
  sex: $enumDecode(_$SexEnumMap, json['sex'], unknownValue: Sex.unknown),
  dateOfBirth: _$JsonConverterFromJson<String, DateTime>(
    json['date_of_birth'],
    const DateOnlyConverter().fromJson,
  ),
  nationalId: json['national_id'] as String?,
  phone: json['phone'] as String,
  job: json['job'] as String,
  address: json['address'] as String,
  registeredAt: DateTime.parse(json['registered_at'] as String),
);

Map<String, dynamic> _$PatientToJson(_Patient instance) => <String, dynamic>{
  'id': instance.id,
  'file_no': instance.fileNo,
  'full_name': instance.fullName,
  'sex': _$SexEnumMap[instance.sex]!,
  'date_of_birth': _$JsonConverterToJson<String, DateTime>(
    instance.dateOfBirth,
    const DateOnlyConverter().toJson,
  ),
  'national_id': instance.nationalId,
  'phone': instance.phone,
  'job': instance.job,
  'address': instance.address,
  'registered_at': instance.registeredAt.toIso8601String(),
};

_PatientSummary _$PatientSummaryFromJson(Map<String, dynamic> json) =>
    _PatientSummary(
      id: (json['id'] as num).toInt(),
      fileNo: json['file_no'] as String,
      fullName: json['full_name'] as String,
      sex: $enumDecode(_$SexEnumMap, json['sex'], unknownValue: Sex.unknown),
      dateOfBirth: _$JsonConverterFromJson<String, DateTime>(
        json['date_of_birth'],
        const DateOnlyConverter().fromJson,
      ),
    );

Map<String, dynamic> _$PatientSummaryToJson(_PatientSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'file_no': instance.fileNo,
      'full_name': instance.fullName,
      'sex': _$SexEnumMap[instance.sex]!,
      'date_of_birth': _$JsonConverterToJson<String, DateTime>(
        instance.dateOfBirth,
        const DateOnlyConverter().toJson,
      ),
    };

_PatientRecord _$PatientRecordFromJson(Map<String, dynamic> json) =>
    _PatientRecord(
      alerts: (json['alerts'] as List<dynamic>)
          .map((e) => MedicalAlert.fromJson(e as Map<String, dynamic>))
          .toList(),
      patient: Patient.fromJson(json['patient'] as Map<String, dynamic>),
      assignments: (json['assignments'] as List<dynamic>)
          .map((e) => Assignment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PatientRecordToJson(_PatientRecord instance) =>
    <String, dynamic>{
      'alerts': instance.alerts.map((e) => e.toJson()).toList(),
      'patient': instance.patient.toJson(),
      'assignments': instance.assignments.map((e) => e.toJson()).toList(),
    };

_MedicalAlert _$MedicalAlertFromJson(Map<String, dynamic> json) =>
    _MedicalAlert(
      itemId: (json['item_id'] as num).toInt(),
      question: json['question'] as String,
      details: json['details'] as String,
    );

Map<String, dynamic> _$MedicalAlertToJson(_MedicalAlert instance) =>
    <String, dynamic>{
      'item_id': instance.itemId,
      'question': instance.question,
      'details': instance.details,
    };

_Assignment _$AssignmentFromJson(Map<String, dynamic> json) => _Assignment(
  id: (json['id'] as num).toInt(),
  studentId: (json['student_id'] as num).toInt(),
  studentNameAr: json['student_name_ar'] as String,
  studentNameEn: json['student_name_en'] as String,
  purpose: $enumDecode(
    _$AssignmentPurposeEnumMap,
    json['purpose'],
    unknownValue: AssignmentPurpose.unknown,
  ),
  caseId: (json['case_id'] as num?)?.toInt(),
  startedAt: DateTime.parse(json['started_at'] as String),
);

Map<String, dynamic> _$AssignmentToJson(_Assignment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'student_id': instance.studentId,
      'student_name_ar': instance.studentNameAr,
      'student_name_en': instance.studentNameEn,
      'purpose': _$AssignmentPurposeEnumMap[instance.purpose]!,
      'case_id': instance.caseId,
      'started_at': instance.startedAt.toIso8601String(),
    };

const _$AssignmentPurposeEnumMap = {
  AssignmentPurpose.diagnosis: 'diagnosis',
  AssignmentPurpose.treatment: 'treatment',
  AssignmentPurpose.unknown: 'unknown',
};

_TransferRequest _$TransferRequestFromJson(Map<String, dynamic> json) =>
    _TransferRequest(
      toStudentId: (json['to_student_id'] as num).toInt(),
      reason: json['reason'] as String,
      fromStudentId: (json['from_student_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TransferRequestToJson(_TransferRequest instance) =>
    <String, dynamic>{
      'to_student_id': instance.toStudentId,
      'reason': instance.reason,
      'from_student_id': ?instance.fromStudentId,
    };

_Transfer _$TransferFromJson(Map<String, dynamic> json) => _Transfer(
  id: (json['id'] as num).toInt(),
  patientId: (json['patient_id'] as num).toInt(),
  fromStudentId: (json['from_student_id'] as num).toInt(),
  toStudentId: (json['to_student_id'] as num).toInt(),
  reason: json['reason'] as String,
  at: DateTime.parse(json['at'] as String),
  movedCaseIds: (json['moved_case_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$TransferToJson(_Transfer instance) => <String, dynamic>{
  'id': instance.id,
  'patient_id': instance.patientId,
  'from_student_id': instance.fromStudentId,
  'to_student_id': instance.toStudentId,
  'reason': instance.reason,
  'at': instance.at.toIso8601String(),
  'moved_case_ids': instance.movedCaseIds,
};

_QueueEntry _$QueueEntryFromJson(Map<String, dynamic> json) => _QueueEntry(
  id: (json['id'] as num).toInt(),
  patient: PatientSummary.fromJson(json['patient'] as Map<String, dynamic>),
  clinicId: (json['clinic_id'] as num).toInt(),
  status: $enumDecode(
    _$QueueEntryStatusEnumMap,
    json['status'],
    unknownValue: QueueEntryStatus.unknown,
  ),
  sentAt: DateTime.parse(json['sent_at'] as String),
  assignedStudentId: (json['assigned_student_id'] as num?)?.toInt(),
  assignedAt: json['assigned_at'] == null
      ? null
      : DateTime.parse(json['assigned_at'] as String),
);

Map<String, dynamic> _$QueueEntryToJson(_QueueEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patient': instance.patient.toJson(),
      'clinic_id': instance.clinicId,
      'status': _$QueueEntryStatusEnumMap[instance.status]!,
      'sent_at': instance.sentAt.toIso8601String(),
      'assigned_student_id': instance.assignedStudentId,
      'assigned_at': instance.assignedAt?.toIso8601String(),
    };

const _$QueueEntryStatusEnumMap = {
  QueueEntryStatus.waiting: 'waiting',
  QueueEntryStatus.assigned: 'assigned',
  QueueEntryStatus.done: 'done',
  QueueEntryStatus.cancelled: 'cancelled',
  QueueEntryStatus.unknown: 'unknown',
};

_CancelQueueEntryRequest _$CancelQueueEntryRequestFromJson(
  Map<String, dynamic> json,
) => _CancelQueueEntryRequest(reason: json['reason'] as String);

Map<String, dynamic> _$CancelQueueEntryRequestToJson(
  _CancelQueueEntryRequest instance,
) => <String, dynamic>{'reason': instance.reason};

_AssignRequest _$AssignRequestFromJson(Map<String, dynamic> json) =>
    _AssignRequest(studentId: (json['student_id'] as num).toInt());

Map<String, dynamic> _$AssignRequestToJson(_AssignRequest instance) =>
    <String, dynamic>{'student_id': instance.studentId};
