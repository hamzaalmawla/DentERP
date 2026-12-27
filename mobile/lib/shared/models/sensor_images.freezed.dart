// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sensor_images.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SensorImage {

 int get id; int get clinicId; String get label; DateTime get exportedAt; DateTime get receivedAt; String get url; String get thumbnailUrl; DateTime get expiresAt;
/// Create a copy of SensorImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorImageCopyWith<SensorImage> get copyWith => _$SensorImageCopyWithImpl<SensorImage>(this as SensorImage, _$identity);

  /// Serializes this SensorImage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SensorImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorImage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.exportedAt, _this.exportedAt) || other.exportedAt == _this.exportedAt)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SensorImage;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.label,_this.exportedAt,_this.receivedAt,_this.url,_this.thumbnailUrl,_this.expiresAt);
}

@override
String toString() {
  final _this = this as SensorImage;
  return 'SensorImage(id: ${_this.id}, clinicId: ${_this.clinicId}, label: ${_this.label}, exportedAt: ${_this.exportedAt}, receivedAt: ${_this.receivedAt}, url: ${_this.url}, thumbnailUrl: ${_this.thumbnailUrl}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $SensorImageCopyWith<$Res>  {
  factory $SensorImageCopyWith(SensorImage value, $Res Function(SensorImage) _then) = _$SensorImageCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId, String label, DateTime exportedAt, DateTime receivedAt, String url, String thumbnailUrl, DateTime expiresAt
});




}
/// @nodoc
class _$SensorImageCopyWithImpl<$Res>
    implements $SensorImageCopyWith<$Res> {
  _$SensorImageCopyWithImpl(this._self, this._then);

  final SensorImage _self;
  final $Res Function(SensorImage) _then;

/// Create a copy of SensorImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? label = null,Object? exportedAt = null,Object? receivedAt = null,Object? url = null,Object? thumbnailUrl = null,Object? expiresAt = null,}) {
  return _then(SensorImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: null == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorImage].
extension SensorImagePatterns on SensorImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorImage value)  $default,){
final _that = this;
switch (_that) {
case _SensorImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorImage value)?  $default,){
final _that = this;
switch (_that) {
case _SensorImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId,  String label,  DateTime exportedAt,  DateTime receivedAt,  String url,  String thumbnailUrl,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorImage() when $default != null:
return $default(_that.id,_that.clinicId,_that.label,_that.exportedAt,_that.receivedAt,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId,  String label,  DateTime exportedAt,  DateTime receivedAt,  String url,  String thumbnailUrl,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _SensorImage():
return $default(_that.id,_that.clinicId,_that.label,_that.exportedAt,_that.receivedAt,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId,  String label,  DateTime exportedAt,  DateTime receivedAt,  String url,  String thumbnailUrl,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _SensorImage() when $default != null:
return $default(_that.id,_that.clinicId,_that.label,_that.exportedAt,_that.receivedAt,_that.url,_that.thumbnailUrl,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _SensorImage implements SensorImage {
  const _SensorImage({required this.id, required this.clinicId, required this.label, required this.exportedAt, required this.receivedAt, required this.url, required this.thumbnailUrl, required this.expiresAt});
  factory _SensorImage.fromJson(Map<String, dynamic> json) => _$SensorImageFromJson(json);

@override final  int id;
@override final  int clinicId;
@override final  String label;
@override final  DateTime exportedAt;
@override final  DateTime receivedAt;
@override final  String url;
@override final  String thumbnailUrl;
@override final  DateTime expiresAt;

/// Create a copy of SensorImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorImageCopyWith<_SensorImage> get copyWith => __$SensorImageCopyWithImpl<_SensorImage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorImageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorImage&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.label, label) || other.label == label)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,label,exportedAt,receivedAt,url,thumbnailUrl,expiresAt);
}

@override
String toString() {
    return 'SensorImage(id: $id, clinicId: $clinicId, label: $label, exportedAt: $exportedAt, receivedAt: $receivedAt, url: $url, thumbnailUrl: $thumbnailUrl, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$SensorImageCopyWith<$Res> implements $SensorImageCopyWith<$Res> {
  factory _$SensorImageCopyWith(_SensorImage value, $Res Function(_SensorImage) _then) = __$SensorImageCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId, String label, DateTime exportedAt, DateTime receivedAt, String url, String thumbnailUrl, DateTime expiresAt
});




}
/// @nodoc
class __$SensorImageCopyWithImpl<$Res>
    implements _$SensorImageCopyWith<$Res> {
  __$SensorImageCopyWithImpl(this._self, this._then);

  final _SensorImage _self;
  final $Res Function(_SensorImage) _then;

/// Create a copy of SensorImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? label = null,Object? exportedAt = null,Object? receivedAt = null,Object? url = null,Object? thumbnailUrl = null,Object? expiresAt = null,}) {
  return _then(_SensorImage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: null == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TakeSensorImageRequest {

 int get patientId;
/// Create a copy of TakeSensorImageRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TakeSensorImageRequestCopyWith<TakeSensorImageRequest> get copyWith => _$TakeSensorImageRequestCopyWithImpl<TakeSensorImageRequest>(this as TakeSensorImageRequest, _$identity);

  /// Serializes this TakeSensorImageRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TakeSensorImageRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TakeSensorImageRequest&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TakeSensorImageRequest;
  return Object.hash(runtimeType,_this.patientId);
}

@override
String toString() {
  final _this = this as TakeSensorImageRequest;
  return 'TakeSensorImageRequest(patientId: ${_this.patientId})';
}


}

/// @nodoc
abstract mixin class $TakeSensorImageRequestCopyWith<$Res>  {
  factory $TakeSensorImageRequestCopyWith(TakeSensorImageRequest value, $Res Function(TakeSensorImageRequest) _then) = _$TakeSensorImageRequestCopyWithImpl;
@useResult
$Res call({
 int patientId
});




}
/// @nodoc
class _$TakeSensorImageRequestCopyWithImpl<$Res>
    implements $TakeSensorImageRequestCopyWith<$Res> {
  _$TakeSensorImageRequestCopyWithImpl(this._self, this._then);

  final TakeSensorImageRequest _self;
  final $Res Function(TakeSensorImageRequest) _then;

/// Create a copy of TakeSensorImageRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = null,}) {
  return _then(TakeSensorImageRequest(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TakeSensorImageRequest].
extension TakeSensorImageRequestPatterns on TakeSensorImageRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TakeSensorImageRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TakeSensorImageRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TakeSensorImageRequest value)  $default,){
final _that = this;
switch (_that) {
case _TakeSensorImageRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TakeSensorImageRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TakeSensorImageRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int patientId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TakeSensorImageRequest() when $default != null:
return $default(_that.patientId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int patientId)  $default,) {final _that = this;
switch (_that) {
case _TakeSensorImageRequest():
return $default(_that.patientId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int patientId)?  $default,) {final _that = this;
switch (_that) {
case _TakeSensorImageRequest() when $default != null:
return $default(_that.patientId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _TakeSensorImageRequest implements TakeSensorImageRequest {
  const _TakeSensorImageRequest({required this.patientId});
  factory _TakeSensorImageRequest.fromJson(Map<String, dynamic> json) => _$TakeSensorImageRequestFromJson(json);

@override final  int patientId;

/// Create a copy of TakeSensorImageRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TakeSensorImageRequestCopyWith<_TakeSensorImageRequest> get copyWith => __$TakeSensorImageRequestCopyWithImpl<_TakeSensorImageRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TakeSensorImageRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TakeSensorImageRequest&&(identical(other.patientId, patientId) || other.patientId == patientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientId);
}

@override
String toString() {
    return 'TakeSensorImageRequest(patientId: $patientId)';
}


}

/// @nodoc
abstract mixin class _$TakeSensorImageRequestCopyWith<$Res> implements $TakeSensorImageRequestCopyWith<$Res> {
  factory _$TakeSensorImageRequestCopyWith(_TakeSensorImageRequest value, $Res Function(_TakeSensorImageRequest) _then) = __$TakeSensorImageRequestCopyWithImpl;
@override @useResult
$Res call({
 int patientId
});




}
/// @nodoc
class __$TakeSensorImageRequestCopyWithImpl<$Res>
    implements _$TakeSensorImageRequestCopyWith<$Res> {
  __$TakeSensorImageRequestCopyWithImpl(this._self, this._then);

  final _TakeSensorImageRequest _self;
  final $Res Function(_TakeSensorImageRequest) _then;

/// Create a copy of TakeSensorImageRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = null,}) {
  return _then(_TakeSensorImageRequest(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
