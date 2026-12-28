// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClinicWithChairs _$ClinicWithChairsFromJson(Map<String, dynamic> json) =>
    _ClinicWithChairs(
      id: (json['id'] as num).toInt(),
      number: json['number'] as String,
      name: json['name'] as String,
      type: $enumDecode(
        _$ClinicTypeEnumMap,
        json['type'],
        unknownValue: ClinicType.unknown,
      ),
      departmentId: (json['department_id'] as num?)?.toInt(),
      building: json['building'] as String,
      floor: json['floor'] as String,
      chairsInService: (json['chairs_in_service'] as num?)?.toInt(),
      chairsOutOfService: (json['chairs_out_of_service'] as num?)?.toInt(),
      chairs: (json['chairs'] as List<dynamic>?)
          ?.map((e) => Chair.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ClinicWithChairsToJson(_ClinicWithChairs instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'name': instance.name,
      'type': _$ClinicTypeEnumMap[instance.type]!,
      'department_id': instance.departmentId,
      'building': instance.building,
      'floor': instance.floor,
      'chairs_in_service': instance.chairsInService,
      'chairs_out_of_service': instance.chairsOutOfService,
      'chairs': instance.chairs?.map((e) => e.toJson()).toList(),
    };

const _$ClinicTypeEnumMap = {
  ClinicType.diagnosis: 'diagnosis',
  ClinicType.treatment: 'treatment',
  ClinicType.lab: 'lab',
  ClinicType.unknown: 'unknown',
};

_MyClinic _$MyClinicFromJson(Map<String, dynamic> json) => _MyClinic(
  id: (json['id'] as num).toInt(),
  number: json['number'] as String,
  name: json['name'] as String,
  type: $enumDecode(
    _$ClinicTypeEnumMap,
    json['type'],
    unknownValue: ClinicType.unknown,
  ),
);

Map<String, dynamic> _$MyClinicToJson(_MyClinic instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'name': instance.name,
  'type': _$ClinicTypeEnumMap[instance.type]!,
};

_Chair _$ChairFromJson(Map<String, dynamic> json) => _Chair(
  id: (json['id'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  status: $enumDecode(
    _$ChairStatusEnumMap,
    json['status'],
    unknownValue: ChairStatus.unknown,
  ),
);

Map<String, dynamic> _$ChairToJson(_Chair instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'status': _$ChairStatusEnumMap[instance.status]!,
};

const _$ChairStatusEnumMap = {
  ChairStatus.inService: 'in_service',
  ChairStatus.outOfService: 'out_of_service',
  ChairStatus.unknown: 'unknown',
};

_ChairStatusRequest _$ChairStatusRequestFromJson(Map<String, dynamic> json) =>
    _ChairStatusRequest(
      status: $enumDecode(
        _$ChairStatusEnumMap,
        json['status'],
        unknownValue: ChairStatus.unknown,
      ),
      reason: json['reason'] as String,
    );

Map<String, dynamic> _$ChairStatusRequestToJson(_ChairStatusRequest instance) =>
    <String, dynamic>{
      'status': _$ChairStatusEnumMap[instance.status]!,
      'reason': instance.reason,
    };

_ChairStatusResult _$ChairStatusResultFromJson(Map<String, dynamic> json) =>
    _ChairStatusResult(
      id: (json['id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      displayName: json['display_name'] as String,
      status: $enumDecode(
        _$ChairStatusEnumMap,
        json['status'],
        unknownValue: ChairStatus.unknown,
      ),
      statusReason: json['status_reason'] as String,
      statusSince: json['status_since'] == null
          ? null
          : DateTime.parse(json['status_since'] as String),
    );

Map<String, dynamic> _$ChairStatusResultToJson(_ChairStatusResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clinic_id': instance.clinicId,
      'number': instance.number,
      'display_name': instance.displayName,
      'status': _$ChairStatusEnumMap[instance.status]!,
      'status_reason': instance.statusReason,
      'status_since': instance.statusSince?.toIso8601String(),
    };
