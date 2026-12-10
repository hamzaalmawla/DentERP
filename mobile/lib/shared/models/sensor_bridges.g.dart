// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_bridges.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SensorBridge _$SensorBridgeFromJson(Map<String, dynamic> json) =>
    _SensorBridge(
      clinicId: (json['clinic_id'] as num).toInt(),
      clinicNumber: json['clinic_number'] as String,
      clinicNameAr: json['clinic_name_ar'] as String,
      clinicNameEn: json['clinic_name_en'] as String,
      sensorNumber: json['sensor_number'] as String,
      pairingCode: json['pairing_code'] as String,
    );

Map<String, dynamic> _$SensorBridgeToJson(_SensorBridge instance) =>
    <String, dynamic>{
      'clinic_id': instance.clinicId,
      'clinic_number': instance.clinicNumber,
      'clinic_name_ar': instance.clinicNameAr,
      'clinic_name_en': instance.clinicNameEn,
      'sensor_number': instance.sensorNumber,
      'pairing_code': instance.pairingCode,
    };
