// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_images.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SensorImage _$SensorImageFromJson(Map<String, dynamic> json) => _SensorImage(
  id: (json['id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  label: json['label'] as String,
  exportedAt: DateTime.parse(json['exported_at'] as String),
  receivedAt: DateTime.parse(json['received_at'] as String),
  url: json['url'] as String,
  thumbnailUrl: json['thumbnail_url'] as String,
  expiresAt: DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$SensorImageToJson(_SensorImage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clinic_id': instance.clinicId,
      'label': instance.label,
      'exported_at': instance.exportedAt.toIso8601String(),
      'received_at': instance.receivedAt.toIso8601String(),
      'url': instance.url,
      'thumbnail_url': instance.thumbnailUrl,
      'expires_at': instance.expiresAt.toIso8601String(),
    };

_TakeSensorImageRequest _$TakeSensorImageRequestFromJson(
  Map<String, dynamic> json,
) => _TakeSensorImageRequest(patientId: (json['patient_id'] as num).toInt());

Map<String, dynamic> _$TakeSensorImageRequestToJson(
  _TakeSensorImageRequest instance,
) => <String, dynamic>{'patient_id': instance.patientId};
