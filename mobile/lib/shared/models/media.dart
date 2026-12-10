// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'media.freezed.dart';
part 'media.g.dart';

/// `Media`: POST /media/ (the upload itself is multipart, built by the repository).
@freezed
abstract class Media with _$Media {
  @apiJson
  const factory Media({
    required int id,
    @JsonKey(unknownEnumValue: MediaKind.unknown) required MediaKind kind,
    required int? patientId,
    required int uploadedById,
    required Owner? owner,
    required DateTime? takenAt,
    required bool hasThumbnail,
  }) = _Media;

  factory Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);
}

/// `MediaLinks`: GET /media/{id}/.
@freezed
abstract class MediaLinks with _$MediaLinks {
  @apiJson
  const factory MediaLinks({
    required int id,
    @JsonKey(unknownEnumValue: MediaKind.unknown) required MediaKind kind,
    required int? patientId,
    required int uploadedById,
    required Owner? owner,
    required DateTime? takenAt,
    required bool hasThumbnail,
    required String url,
    required String? thumbnailUrl,
    required DateTime expiresAt,
  }) = _MediaLinks;

  factory MediaLinks.fromJson(Map<String, dynamic> json) =>
      _$MediaLinksFromJson(json);
}

/// `Owner`.
@freezed
abstract class Owner with _$Owner {
  @apiJson
  const factory Owner({
    @JsonKey(unknownEnumValue: OwnerKind.unknown) required OwnerKind kind,
    required int objectId,
  }) = _Owner;

  factory Owner.fromJson(Map<String, dynamic> json) => _$OwnerFromJson(json);
}
