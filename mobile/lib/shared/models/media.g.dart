// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Media _$MediaFromJson(Map<String, dynamic> json) => _Media(
  id: (json['id'] as num).toInt(),
  kind: $enumDecode(
    _$MediaKindEnumMap,
    json['kind'],
    unknownValue: MediaKind.unknown,
  ),
  patientId: (json['patient_id'] as num?)?.toInt(),
  uploadedById: (json['uploaded_by_id'] as num).toInt(),
  owner: json['owner'] == null
      ? null
      : Owner.fromJson(json['owner'] as Map<String, dynamic>),
  takenAt: json['taken_at'] == null
      ? null
      : DateTime.parse(json['taken_at'] as String),
  hasThumbnail: json['has_thumbnail'] as bool,
);

Map<String, dynamic> _$MediaToJson(_Media instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$MediaKindEnumMap[instance.kind]!,
  'patient_id': instance.patientId,
  'uploaded_by_id': instance.uploadedById,
  'owner': instance.owner?.toJson(),
  'taken_at': instance.takenAt?.toIso8601String(),
  'has_thumbnail': instance.hasThumbnail,
};

const _$MediaKindEnumMap = {
  MediaKind.photo: 'photo',
  MediaKind.xray: 'xray',
  MediaKind.unknown: 'unknown',
};

_MediaLinks _$MediaLinksFromJson(Map<String, dynamic> json) => _MediaLinks(
  id: (json['id'] as num).toInt(),
  kind: $enumDecode(
    _$MediaKindEnumMap,
    json['kind'],
    unknownValue: MediaKind.unknown,
  ),
  patientId: (json['patient_id'] as num?)?.toInt(),
  uploadedById: (json['uploaded_by_id'] as num).toInt(),
  owner: json['owner'] == null
      ? null
      : Owner.fromJson(json['owner'] as Map<String, dynamic>),
  takenAt: json['taken_at'] == null
      ? null
      : DateTime.parse(json['taken_at'] as String),
  hasThumbnail: json['has_thumbnail'] as bool,
  url: json['url'] as String,
  thumbnailUrl: json['thumbnail_url'] as String?,
  expiresAt: DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$MediaLinksToJson(_MediaLinks instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$MediaKindEnumMap[instance.kind]!,
      'patient_id': instance.patientId,
      'uploaded_by_id': instance.uploadedById,
      'owner': instance.owner?.toJson(),
      'taken_at': instance.takenAt?.toIso8601String(),
      'has_thumbnail': instance.hasThumbnail,
      'url': instance.url,
      'thumbnail_url': instance.thumbnailUrl,
      'expires_at': instance.expiresAt.toIso8601String(),
    };

_Owner _$OwnerFromJson(Map<String, dynamic> json) => _Owner(
  kind: $enumDecode(
    _$OwnerKindEnumMap,
    json['kind'],
    unknownValue: OwnerKind.unknown,
  ),
  objectId: (json['object_id'] as num).toInt(),
);

Map<String, dynamic> _$OwnerToJson(_Owner instance) => <String, dynamic>{
  'kind': _$OwnerKindEnumMap[instance.kind]!,
  'object_id': instance.objectId,
};

const _$OwnerKindEnumMap = {
  OwnerKind.diagnosis: 'diagnosis',
  OwnerKind.caseRecord: 'case',
  OwnerKind.step: 'step',
  OwnerKind.ticket: 'ticket',
  OwnerKind.unknown: 'unknown',
};
