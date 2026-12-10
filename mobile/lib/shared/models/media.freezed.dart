// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Media {

 int get id;@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind get kind; int? get patientId; int get uploadedById; Owner? get owner; DateTime? get takenAt; bool get hasThumbnail;
/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaCopyWith<Media> get copyWith => _$MediaCopyWithImpl<Media>(this as Media, _$identity);

  /// Serializes this Media to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Media;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Media&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.uploadedById, _this.uploadedById) || other.uploadedById == _this.uploadedById)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.takenAt, _this.takenAt) || other.takenAt == _this.takenAt)&&(identical(other.hasThumbnail, _this.hasThumbnail) || other.hasThumbnail == _this.hasThumbnail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Media;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.patientId,_this.uploadedById,_this.owner,_this.takenAt,_this.hasThumbnail);
}

@override
String toString() {
  final _this = this as Media;
  return 'Media(id: ${_this.id}, kind: ${_this.kind}, patientId: ${_this.patientId}, uploadedById: ${_this.uploadedById}, owner: ${_this.owner}, takenAt: ${_this.takenAt}, hasThumbnail: ${_this.hasThumbnail})';
}


}

/// @nodoc
abstract mixin class $MediaCopyWith<$Res>  {
  factory $MediaCopyWith(Media value, $Res Function(Media) _then) = _$MediaCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind kind, int? patientId, int uploadedById, Owner? owner, DateTime? takenAt, bool hasThumbnail
});


$OwnerCopyWith<$Res>? get owner;

}
/// @nodoc
class _$MediaCopyWithImpl<$Res>
    implements $MediaCopyWith<$Res> {
  _$MediaCopyWithImpl(this._self, this._then);

  final Media _self;
  final $Res Function(Media) _then;

/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? patientId = freezed,Object? uploadedById = null,Object? owner = freezed,Object? takenAt = freezed,Object? hasThumbnail = null,}) {
  return _then(Media(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MediaKind,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as Owner?,takenAt: freezed == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasThumbnail: null == hasThumbnail ? _self.hasThumbnail : hasThumbnail // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $OwnerCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}
}


/// Adds pattern-matching-related methods to [Media].
extension MediaPatterns on Media {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Media value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Media() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Media value)  $default,){
final _that = this;
switch (_that) {
case _Media():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Media value)?  $default,){
final _that = this;
switch (_that) {
case _Media() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Media() when $default != null:
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail)  $default,) {final _that = this;
switch (_that) {
case _Media():
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail)?  $default,) {final _that = this;
switch (_that) {
case _Media() when $default != null:
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Media implements Media {
  const _Media({required this.id, @JsonKey(unknownEnumValue: MediaKind.unknown) required this.kind, required this.patientId, required this.uploadedById, required this.owner, required this.takenAt, required this.hasThumbnail});
  factory _Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);

@override final  int id;
@override@JsonKey(unknownEnumValue: MediaKind.unknown) final  MediaKind kind;
@override final  int? patientId;
@override final  int uploadedById;
@override final  Owner? owner;
@override final  DateTime? takenAt;
@override final  bool hasThumbnail;

/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaCopyWith<_Media> get copyWith => __$MediaCopyWithImpl<_Media>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Media&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.uploadedById, uploadedById) || other.uploadedById == uploadedById)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.hasThumbnail, hasThumbnail) || other.hasThumbnail == hasThumbnail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,patientId,uploadedById,owner,takenAt,hasThumbnail);
}

@override
String toString() {
    return 'Media(id: $id, kind: $kind, patientId: $patientId, uploadedById: $uploadedById, owner: $owner, takenAt: $takenAt, hasThumbnail: $hasThumbnail)';
}


}

/// @nodoc
abstract mixin class _$MediaCopyWith<$Res> implements $MediaCopyWith<$Res> {
  factory _$MediaCopyWith(_Media value, $Res Function(_Media) _then) = __$MediaCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind kind, int? patientId, int uploadedById, Owner? owner, DateTime? takenAt, bool hasThumbnail
});


@override $OwnerCopyWith<$Res>? get owner;

}
/// @nodoc
class __$MediaCopyWithImpl<$Res>
    implements _$MediaCopyWith<$Res> {
  __$MediaCopyWithImpl(this._self, this._then);

  final _Media _self;
  final $Res Function(_Media) _then;

/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? patientId = freezed,Object? uploadedById = null,Object? owner = freezed,Object? takenAt = freezed,Object? hasThumbnail = null,}) {
  return _then(_Media(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MediaKind,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as Owner?,takenAt: freezed == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasThumbnail: null == hasThumbnail ? _self.hasThumbnail : hasThumbnail // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Media
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $OwnerCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}
}


/// @nodoc
mixin _$MediaLinks {

 int get id;@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind get kind; int? get patientId; int get uploadedById; Owner? get owner; DateTime? get takenAt; bool get hasThumbnail; String get url; String? get thumbnailUrl; DateTime get expiresAt;
/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaLinksCopyWith<MediaLinks> get copyWith => _$MediaLinksCopyWithImpl<MediaLinks>(this as MediaLinks, _$identity);

  /// Serializes this MediaLinks to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MediaLinks;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaLinks&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.uploadedById, _this.uploadedById) || other.uploadedById == _this.uploadedById)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.takenAt, _this.takenAt) || other.takenAt == _this.takenAt)&&(identical(other.hasThumbnail, _this.hasThumbnail) || other.hasThumbnail == _this.hasThumbnail)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MediaLinks;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.patientId,_this.uploadedById,_this.owner,_this.takenAt,_this.hasThumbnail,_this.url,_this.thumbnailUrl,_this.expiresAt);
}

@override
String toString() {
  final _this = this as MediaLinks;
  return 'MediaLinks(id: ${_this.id}, kind: ${_this.kind}, patientId: ${_this.patientId}, uploadedById: ${_this.uploadedById}, owner: ${_this.owner}, takenAt: ${_this.takenAt}, hasThumbnail: ${_this.hasThumbnail}, url: ${_this.url}, thumbnailUrl: ${_this.thumbnailUrl}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $MediaLinksCopyWith<$Res>  {
  factory $MediaLinksCopyWith(MediaLinks value, $Res Function(MediaLinks) _then) = _$MediaLinksCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind kind, int? patientId, int uploadedById, Owner? owner, DateTime? takenAt, bool hasThumbnail, String url, String? thumbnailUrl, DateTime expiresAt
});


$OwnerCopyWith<$Res>? get owner;

}
/// @nodoc
class _$MediaLinksCopyWithImpl<$Res>
    implements $MediaLinksCopyWith<$Res> {
  _$MediaLinksCopyWithImpl(this._self, this._then);

  final MediaLinks _self;
  final $Res Function(MediaLinks) _then;

/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? patientId = freezed,Object? uploadedById = null,Object? owner = freezed,Object? takenAt = freezed,Object? hasThumbnail = null,Object? url = null,Object? thumbnailUrl = freezed,Object? expiresAt = null,}) {
  return _then(MediaLinks(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MediaKind,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as Owner?,takenAt: freezed == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasThumbnail: null == hasThumbnail ? _self.hasThumbnail : hasThumbnail // ignore: cast_nullable_to_non_nullable
as bool,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $OwnerCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}
}


/// Adds pattern-matching-related methods to [MediaLinks].
extension MediaLinksPatterns on MediaLinks {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MediaLinks value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MediaLinks() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MediaLinks value)  $default,){
final _that = this;
switch (_that) {
case _MediaLinks():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MediaLinks value)?  $default,){
final _that = this;
switch (_that) {
case _MediaLinks() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail,  String url,  String? thumbnailUrl,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MediaLinks() when $default != null:
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail,  String url,  String? thumbnailUrl,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _MediaLinks():
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(unknownEnumValue: MediaKind.unknown)  MediaKind kind,  int? patientId,  int uploadedById,  Owner? owner,  DateTime? takenAt,  bool hasThumbnail,  String url,  String? thumbnailUrl,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _MediaLinks() when $default != null:
return $default(_that.id,_that.kind,_that.patientId,_that.uploadedById,_that.owner,_that.takenAt,_that.hasThumbnail,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _MediaLinks implements MediaLinks {
  const _MediaLinks({required this.id, @JsonKey(unknownEnumValue: MediaKind.unknown) required this.kind, required this.patientId, required this.uploadedById, required this.owner, required this.takenAt, required this.hasThumbnail, required this.url, required this.thumbnailUrl, required this.expiresAt});
  factory _MediaLinks.fromJson(Map<String, dynamic> json) => _$MediaLinksFromJson(json);

@override final  int id;
@override@JsonKey(unknownEnumValue: MediaKind.unknown) final  MediaKind kind;
@override final  int? patientId;
@override final  int uploadedById;
@override final  Owner? owner;
@override final  DateTime? takenAt;
@override final  bool hasThumbnail;
@override final  String url;
@override final  String? thumbnailUrl;
@override final  DateTime expiresAt;

/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MediaLinksCopyWith<_MediaLinks> get copyWith => __$MediaLinksCopyWithImpl<_MediaLinks>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaLinksToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MediaLinks&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.uploadedById, uploadedById) || other.uploadedById == uploadedById)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.hasThumbnail, hasThumbnail) || other.hasThumbnail == hasThumbnail)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,patientId,uploadedById,owner,takenAt,hasThumbnail,url,thumbnailUrl,expiresAt);
}

@override
String toString() {
    return 'MediaLinks(id: $id, kind: $kind, patientId: $patientId, uploadedById: $uploadedById, owner: $owner, takenAt: $takenAt, hasThumbnail: $hasThumbnail, url: $url, thumbnailUrl: $thumbnailUrl, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$MediaLinksCopyWith<$Res> implements $MediaLinksCopyWith<$Res> {
  factory _$MediaLinksCopyWith(_MediaLinks value, $Res Function(_MediaLinks) _then) = __$MediaLinksCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: MediaKind.unknown) MediaKind kind, int? patientId, int uploadedById, Owner? owner, DateTime? takenAt, bool hasThumbnail, String url, String? thumbnailUrl, DateTime expiresAt
});


@override $OwnerCopyWith<$Res>? get owner;

}
/// @nodoc
class __$MediaLinksCopyWithImpl<$Res>
    implements _$MediaLinksCopyWith<$Res> {
  __$MediaLinksCopyWithImpl(this._self, this._then);

  final _MediaLinks _self;
  final $Res Function(_MediaLinks) _then;

/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? patientId = freezed,Object? uploadedById = null,Object? owner = freezed,Object? takenAt = freezed,Object? hasThumbnail = null,Object? url = null,Object? thumbnailUrl = freezed,Object? expiresAt = null,}) {
  return _then(_MediaLinks(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MediaKind,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,uploadedById: null == uploadedById ? _self.uploadedById : uploadedById // ignore: cast_nullable_to_non_nullable
as int,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as Owner?,takenAt: freezed == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasThumbnail: null == hasThumbnail ? _self.hasThumbnail : hasThumbnail // ignore: cast_nullable_to_non_nullable
as bool,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of MediaLinks
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OwnerCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $OwnerCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}
}


/// @nodoc
mixin _$Owner {

@JsonKey(unknownEnumValue: OwnerKind.unknown) OwnerKind get kind; int get objectId;
/// Create a copy of Owner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnerCopyWith<Owner> get copyWith => _$OwnerCopyWithImpl<Owner>(this as Owner, _$identity);

  /// Serializes this Owner to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Owner;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Owner&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.objectId, _this.objectId) || other.objectId == _this.objectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Owner;
  return Object.hash(runtimeType,_this.kind,_this.objectId);
}

@override
String toString() {
  final _this = this as Owner;
  return 'Owner(kind: ${_this.kind}, objectId: ${_this.objectId})';
}


}

/// @nodoc
abstract mixin class $OwnerCopyWith<$Res>  {
  factory $OwnerCopyWith(Owner value, $Res Function(Owner) _then) = _$OwnerCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: OwnerKind.unknown) OwnerKind kind, int objectId
});




}
/// @nodoc
class _$OwnerCopyWithImpl<$Res>
    implements $OwnerCopyWith<$Res> {
  _$OwnerCopyWithImpl(this._self, this._then);

  final Owner _self;
  final $Res Function(Owner) _then;

/// Create a copy of Owner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? objectId = null,}) {
  return _then(Owner(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OwnerKind,objectId: null == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Owner].
extension OwnerPatterns on Owner {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Owner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Owner() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Owner value)  $default,){
final _that = this;
switch (_that) {
case _Owner():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Owner value)?  $default,){
final _that = this;
switch (_that) {
case _Owner() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OwnerKind.unknown)  OwnerKind kind,  int objectId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Owner() when $default != null:
return $default(_that.kind,_that.objectId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: OwnerKind.unknown)  OwnerKind kind,  int objectId)  $default,) {final _that = this;
switch (_that) {
case _Owner():
return $default(_that.kind,_that.objectId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: OwnerKind.unknown)  OwnerKind kind,  int objectId)?  $default,) {final _that = this;
switch (_that) {
case _Owner() when $default != null:
return $default(_that.kind,_that.objectId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Owner implements Owner {
  const _Owner({@JsonKey(unknownEnumValue: OwnerKind.unknown) required this.kind, required this.objectId});
  factory _Owner.fromJson(Map<String, dynamic> json) => _$OwnerFromJson(json);

@override@JsonKey(unknownEnumValue: OwnerKind.unknown) final  OwnerKind kind;
@override final  int objectId;

/// Create a copy of Owner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OwnerCopyWith<_Owner> get copyWith => __$OwnerCopyWithImpl<_Owner>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OwnerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Owner&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.objectId, objectId) || other.objectId == objectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,objectId);
}

@override
String toString() {
    return 'Owner(kind: $kind, objectId: $objectId)';
}


}

/// @nodoc
abstract mixin class _$OwnerCopyWith<$Res> implements $OwnerCopyWith<$Res> {
  factory _$OwnerCopyWith(_Owner value, $Res Function(_Owner) _then) = __$OwnerCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: OwnerKind.unknown) OwnerKind kind, int objectId
});




}
/// @nodoc
class __$OwnerCopyWithImpl<$Res>
    implements _$OwnerCopyWith<$Res> {
  __$OwnerCopyWithImpl(this._self, this._then);

  final _Owner _self;
  final $Res Function(_Owner) _then;

/// Create a copy of Owner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? objectId = null,}) {
  return _then(_Owner(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OwnerKind,objectId: null == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
