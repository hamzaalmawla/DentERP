// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'maintenance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RoundCreateRequest {

 int get clinicId;@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind get kind; List<FailedCheckRequest>? get failed;
/// Create a copy of RoundCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoundCreateRequestCopyWith<RoundCreateRequest> get copyWith => _$RoundCreateRequestCopyWithImpl<RoundCreateRequest>(this as RoundCreateRequest, _$identity);

  /// Serializes this RoundCreateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RoundCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoundCreateRequest&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.failed, _this.failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RoundCreateRequest;
  return Object.hash(runtimeType,_this.clinicId,_this.kind,const DeepCollectionEquality().hash(_this.failed));
}

@override
String toString() {
  final _this = this as RoundCreateRequest;
  return 'RoundCreateRequest(clinicId: ${_this.clinicId}, kind: ${_this.kind}, failed: ${_this.failed})';
}


}

/// @nodoc
abstract mixin class $RoundCreateRequestCopyWith<$Res>  {
  factory $RoundCreateRequestCopyWith(RoundCreateRequest value, $Res Function(RoundCreateRequest) _then) = _$RoundCreateRequestCopyWithImpl;
@useResult
$Res call({
 int clinicId,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, List<FailedCheckRequest>? failed
});




}
/// @nodoc
class _$RoundCreateRequestCopyWithImpl<$Res>
    implements $RoundCreateRequestCopyWith<$Res> {
  _$RoundCreateRequestCopyWithImpl(this._self, this._then);

  final RoundCreateRequest _self;
  final $Res Function(RoundCreateRequest) _then;

/// Create a copy of RoundCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clinicId = null,Object? kind = null,Object? failed = freezed,}) {
  return _then(RoundCreateRequest(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,failed: freezed == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as List<FailedCheckRequest>?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoundCreateRequest].
extension RoundCreateRequestPatterns on RoundCreateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoundCreateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoundCreateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoundCreateRequest value)  $default,){
final _that = this;
switch (_that) {
case _RoundCreateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoundCreateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RoundCreateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int clinicId, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  List<FailedCheckRequest>? failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoundCreateRequest() when $default != null:
return $default(_that.clinicId,_that.kind,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int clinicId, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  List<FailedCheckRequest>? failed)  $default,) {final _that = this;
switch (_that) {
case _RoundCreateRequest():
return $default(_that.clinicId,_that.kind,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int clinicId, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  List<FailedCheckRequest>? failed)?  $default,) {final _that = this;
switch (_that) {
case _RoundCreateRequest() when $default != null:
return $default(_that.clinicId,_that.kind,_that.failed);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _RoundCreateRequest implements RoundCreateRequest {
  const _RoundCreateRequest({required this.clinicId, @JsonKey(unknownEnumValue: RoundKind.unknown) required this.kind,  List<FailedCheckRequest>? failed}): _failed = failed;
  factory _RoundCreateRequest.fromJson(Map<String, dynamic> json) => _$RoundCreateRequestFromJson(json);

@override final  int clinicId;
@override@JsonKey(unknownEnumValue: RoundKind.unknown) final  RoundKind kind;
 final  List<FailedCheckRequest>? _failed;
@override List<FailedCheckRequest>? get failed {
  final value = _failed;
  if (value == null) return null;
  if (_failed is EqualUnmodifiableListView) return _failed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of RoundCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoundCreateRequestCopyWith<_RoundCreateRequest> get copyWith => __$RoundCreateRequestCopyWithImpl<_RoundCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoundCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoundCreateRequest&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.failed, _failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clinicId,kind,const DeepCollectionEquality().hash(_failed));
}

@override
String toString() {
    return 'RoundCreateRequest(clinicId: $clinicId, kind: $kind, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$RoundCreateRequestCopyWith<$Res> implements $RoundCreateRequestCopyWith<$Res> {
  factory _$RoundCreateRequestCopyWith(_RoundCreateRequest value, $Res Function(_RoundCreateRequest) _then) = __$RoundCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 int clinicId,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, List<FailedCheckRequest>? failed
});




}
/// @nodoc
class __$RoundCreateRequestCopyWithImpl<$Res>
    implements _$RoundCreateRequestCopyWith<$Res> {
  __$RoundCreateRequestCopyWithImpl(this._self, this._then);

  final _RoundCreateRequest _self;
  final $Res Function(_RoundCreateRequest) _then;

/// Create a copy of RoundCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clinicId = null,Object? kind = null,Object? failed = freezed,}) {
  return _then(_RoundCreateRequest(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,failed: freezed == failed ? _self._failed : failed // ignore: cast_nullable_to_non_nullable
as List<FailedCheckRequest>?,
  ));
}


}


/// @nodoc
mixin _$FailedCheckRequest {

 int get chairId; int? get itemId; String get note; int? get categoryId; List<int>? get mediaIds;
/// Create a copy of FailedCheckRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailedCheckRequestCopyWith<FailedCheckRequest> get copyWith => _$FailedCheckRequestCopyWithImpl<FailedCheckRequest>(this as FailedCheckRequest, _$identity);

  /// Serializes this FailedCheckRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FailedCheckRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailedCheckRequest&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FailedCheckRequest;
  return Object.hash(runtimeType,_this.chairId,_this.itemId,_this.note,_this.categoryId,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as FailedCheckRequest;
  return 'FailedCheckRequest(chairId: ${_this.chairId}, itemId: ${_this.itemId}, note: ${_this.note}, categoryId: ${_this.categoryId}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $FailedCheckRequestCopyWith<$Res>  {
  factory $FailedCheckRequestCopyWith(FailedCheckRequest value, $Res Function(FailedCheckRequest) _then) = _$FailedCheckRequestCopyWithImpl;
@useResult
$Res call({
 int chairId, int? itemId, String note, int? categoryId, List<int>? mediaIds
});




}
/// @nodoc
class _$FailedCheckRequestCopyWithImpl<$Res>
    implements $FailedCheckRequestCopyWith<$Res> {
  _$FailedCheckRequestCopyWithImpl(this._self, this._then);

  final FailedCheckRequest _self;
  final $Res Function(FailedCheckRequest) _then;

/// Create a copy of FailedCheckRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chairId = null,Object? itemId = freezed,Object? note = null,Object? categoryId = freezed,Object? mediaIds = freezed,}) {
  return _then(FailedCheckRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,mediaIds: freezed == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [FailedCheckRequest].
extension FailedCheckRequestPatterns on FailedCheckRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FailedCheckRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FailedCheckRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FailedCheckRequest value)  $default,){
final _that = this;
switch (_that) {
case _FailedCheckRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FailedCheckRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FailedCheckRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int chairId,  int? itemId,  String note,  int? categoryId,  List<int>? mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FailedCheckRequest() when $default != null:
return $default(_that.chairId,_that.itemId,_that.note,_that.categoryId,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int chairId,  int? itemId,  String note,  int? categoryId,  List<int>? mediaIds)  $default,) {final _that = this;
switch (_that) {
case _FailedCheckRequest():
return $default(_that.chairId,_that.itemId,_that.note,_that.categoryId,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int chairId,  int? itemId,  String note,  int? categoryId,  List<int>? mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _FailedCheckRequest() when $default != null:
return $default(_that.chairId,_that.itemId,_that.note,_that.categoryId,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _FailedCheckRequest implements FailedCheckRequest {
  const _FailedCheckRequest({required this.chairId, this.itemId, required this.note, this.categoryId,  List<int>? mediaIds}): _mediaIds = mediaIds;
  factory _FailedCheckRequest.fromJson(Map<String, dynamic> json) => _$FailedCheckRequestFromJson(json);

@override final  int chairId;
@override final  int? itemId;
@override final  String note;
@override final  int? categoryId;
 final  List<int>? _mediaIds;
@override List<int>? get mediaIds {
  final value = _mediaIds;
  if (value == null) return null;
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of FailedCheckRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FailedCheckRequestCopyWith<_FailedCheckRequest> get copyWith => __$FailedCheckRequestCopyWithImpl<_FailedCheckRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FailedCheckRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FailedCheckRequest&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.note, note) || other.note == note)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chairId,itemId,note,categoryId,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'FailedCheckRequest(chairId: $chairId, itemId: $itemId, note: $note, categoryId: $categoryId, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$FailedCheckRequestCopyWith<$Res> implements $FailedCheckRequestCopyWith<$Res> {
  factory _$FailedCheckRequestCopyWith(_FailedCheckRequest value, $Res Function(_FailedCheckRequest) _then) = __$FailedCheckRequestCopyWithImpl;
@override @useResult
$Res call({
 int chairId, int? itemId, String note, int? categoryId, List<int>? mediaIds
});




}
/// @nodoc
class __$FailedCheckRequestCopyWithImpl<$Res>
    implements _$FailedCheckRequestCopyWith<$Res> {
  __$FailedCheckRequestCopyWithImpl(this._self, this._then);

  final _FailedCheckRequest _self;
  final $Res Function(_FailedCheckRequest) _then;

/// Create a copy of FailedCheckRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chairId = null,Object? itemId = freezed,Object? note = null,Object? categoryId = freezed,Object? mediaIds = freezed,}) {
  return _then(_FailedCheckRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,mediaIds: freezed == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}


}


/// @nodoc
mixin _$Round {

 int get id; int get clinicId;@DateOnlyConverter() DateTime get day;@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind get kind; int get byId; DateTime get submittedAt;/// Sent after the hours of this round.
 bool get late; int get failedChecks; List<ChairCheck> get checks; List<int> get ticketIds;
/// Create a copy of Round
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoundCopyWith<Round> get copyWith => _$RoundCopyWithImpl<Round>(this as Round, _$identity);

  /// Serializes this Round to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Round;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Round&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.byId, _this.byId) || other.byId == _this.byId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.late, _this.late) || other.late == _this.late)&&(identical(other.failedChecks, _this.failedChecks) || other.failedChecks == _this.failedChecks)&&const DeepCollectionEquality().equals(other.checks, _this.checks)&&const DeepCollectionEquality().equals(other.ticketIds, _this.ticketIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Round;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.day,_this.kind,_this.byId,_this.submittedAt,_this.late,_this.failedChecks,const DeepCollectionEquality().hash(_this.checks),const DeepCollectionEquality().hash(_this.ticketIds));
}

@override
String toString() {
  final _this = this as Round;
  return 'Round(id: ${_this.id}, clinicId: ${_this.clinicId}, day: ${_this.day}, kind: ${_this.kind}, byId: ${_this.byId}, submittedAt: ${_this.submittedAt}, late: ${_this.late}, failedChecks: ${_this.failedChecks}, checks: ${_this.checks}, ticketIds: ${_this.ticketIds})';
}


}

/// @nodoc
abstract mixin class $RoundCopyWith<$Res>  {
  factory $RoundCopyWith(Round value, $Res Function(Round) _then) = _$RoundCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId,@DateOnlyConverter() DateTime day,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, int byId, DateTime submittedAt, bool late, int failedChecks, List<ChairCheck> checks, List<int> ticketIds
});




}
/// @nodoc
class _$RoundCopyWithImpl<$Res>
    implements $RoundCopyWith<$Res> {
  _$RoundCopyWithImpl(this._self, this._then);

  final Round _self;
  final $Res Function(Round) _then;

/// Create a copy of Round
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? day = null,Object? kind = null,Object? byId = null,Object? submittedAt = null,Object? late = null,Object? failedChecks = null,Object? checks = null,Object? ticketIds = null,}) {
  return _then(Round(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,byId: null == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,failedChecks: null == failedChecks ? _self.failedChecks : failedChecks // ignore: cast_nullable_to_non_nullable
as int,checks: null == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<ChairCheck>,ticketIds: null == ticketIds ? _self.ticketIds : ticketIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [Round].
extension RoundPatterns on Round {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Round value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Round() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Round value)  $default,){
final _that = this;
switch (_that) {
case _Round():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Round value)?  $default,){
final _that = this;
switch (_that) {
case _Round() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  int failedChecks,  List<ChairCheck> checks,  List<int> ticketIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Round() when $default != null:
return $default(_that.id,_that.clinicId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.failedChecks,_that.checks,_that.ticketIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  int failedChecks,  List<ChairCheck> checks,  List<int> ticketIds)  $default,) {final _that = this;
switch (_that) {
case _Round():
return $default(_that.id,_that.clinicId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.failedChecks,_that.checks,_that.ticketIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  int failedChecks,  List<ChairCheck> checks,  List<int> ticketIds)?  $default,) {final _that = this;
switch (_that) {
case _Round() when $default != null:
return $default(_that.id,_that.clinicId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.failedChecks,_that.checks,_that.ticketIds);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Round implements Round {
  const _Round({required this.id, required this.clinicId, @DateOnlyConverter() required this.day, @JsonKey(unknownEnumValue: RoundKind.unknown) required this.kind, required this.byId, required this.submittedAt, required this.late, required this.failedChecks, required  List<ChairCheck> checks, required  List<int> ticketIds}): _checks = checks,_ticketIds = ticketIds;
  factory _Round.fromJson(Map<String, dynamic> json) => _$RoundFromJson(json);

@override final  int id;
@override final  int clinicId;
@override@DateOnlyConverter() final  DateTime day;
@override@JsonKey(unknownEnumValue: RoundKind.unknown) final  RoundKind kind;
@override final  int byId;
@override final  DateTime submittedAt;
/// Sent after the hours of this round.
@override final  bool late;
@override final  int failedChecks;
 final  List<ChairCheck> _checks;
@override List<ChairCheck> get checks {
  if (_checks is EqualUnmodifiableListView) return _checks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checks);
}

 final  List<int> _ticketIds;
@override List<int> get ticketIds {
  if (_ticketIds is EqualUnmodifiableListView) return _ticketIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ticketIds);
}


/// Create a copy of Round
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoundCopyWith<_Round> get copyWith => __$RoundCopyWithImpl<_Round>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Round&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.day, day) || other.day == day)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.byId, byId) || other.byId == byId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.late, late) || other.late == late)&&(identical(other.failedChecks, failedChecks) || other.failedChecks == failedChecks)&&const DeepCollectionEquality().equals(other.checks, _checks)&&const DeepCollectionEquality().equals(other.ticketIds, _ticketIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,day,kind,byId,submittedAt,late,failedChecks,const DeepCollectionEquality().hash(_checks),const DeepCollectionEquality().hash(_ticketIds));
}

@override
String toString() {
    return 'Round(id: $id, clinicId: $clinicId, day: $day, kind: $kind, byId: $byId, submittedAt: $submittedAt, late: $late, failedChecks: $failedChecks, checks: $checks, ticketIds: $ticketIds)';
}


}

/// @nodoc
abstract mixin class _$RoundCopyWith<$Res> implements $RoundCopyWith<$Res> {
  factory _$RoundCopyWith(_Round value, $Res Function(_Round) _then) = __$RoundCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId,@DateOnlyConverter() DateTime day,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, int byId, DateTime submittedAt, bool late, int failedChecks, List<ChairCheck> checks, List<int> ticketIds
});




}
/// @nodoc
class __$RoundCopyWithImpl<$Res>
    implements _$RoundCopyWith<$Res> {
  __$RoundCopyWithImpl(this._self, this._then);

  final _Round _self;
  final $Res Function(_Round) _then;

/// Create a copy of Round
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? day = null,Object? kind = null,Object? byId = null,Object? submittedAt = null,Object? late = null,Object? failedChecks = null,Object? checks = null,Object? ticketIds = null,}) {
  return _then(_Round(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,byId: null == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,failedChecks: null == failedChecks ? _self.failedChecks : failedChecks // ignore: cast_nullable_to_non_nullable
as int,checks: null == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<ChairCheck>,ticketIds: null == ticketIds ? _self._ticketIds : ticketIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$ChairCheck {

 int get id; int get chairId; int? get itemId; bool get ok; String get note; int? get ticketId;
/// Create a copy of ChairCheck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairCheckCopyWith<ChairCheck> get copyWith => _$ChairCheckCopyWithImpl<ChairCheck>(this as ChairCheck, _$identity);

  /// Serializes this ChairCheck to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairCheck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairCheck&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.ok, _this.ok) || other.ok == _this.ok)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.ticketId, _this.ticketId) || other.ticketId == _this.ticketId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairCheck;
  return Object.hash(runtimeType,_this.id,_this.chairId,_this.itemId,_this.ok,_this.note,_this.ticketId);
}

@override
String toString() {
  final _this = this as ChairCheck;
  return 'ChairCheck(id: ${_this.id}, chairId: ${_this.chairId}, itemId: ${_this.itemId}, ok: ${_this.ok}, note: ${_this.note}, ticketId: ${_this.ticketId})';
}


}

/// @nodoc
abstract mixin class $ChairCheckCopyWith<$Res>  {
  factory $ChairCheckCopyWith(ChairCheck value, $Res Function(ChairCheck) _then) = _$ChairCheckCopyWithImpl;
@useResult
$Res call({
 int id, int chairId, int? itemId, bool ok, String note, int? ticketId
});




}
/// @nodoc
class _$ChairCheckCopyWithImpl<$Res>
    implements $ChairCheckCopyWith<$Res> {
  _$ChairCheckCopyWithImpl(this._self, this._then);

  final ChairCheck _self;
  final $Res Function(ChairCheck) _then;

/// Create a copy of ChairCheck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? chairId = null,Object? itemId = freezed,Object? ok = null,Object? note = null,Object? ticketId = freezed,}) {
  return _then(ChairCheck(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int?,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairCheck].
extension ChairCheckPatterns on ChairCheck {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairCheck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairCheck() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairCheck value)  $default,){
final _that = this;
switch (_that) {
case _ChairCheck():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairCheck value)?  $default,){
final _that = this;
switch (_that) {
case _ChairCheck() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int chairId,  int? itemId,  bool ok,  String note,  int? ticketId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairCheck() when $default != null:
return $default(_that.id,_that.chairId,_that.itemId,_that.ok,_that.note,_that.ticketId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int chairId,  int? itemId,  bool ok,  String note,  int? ticketId)  $default,) {final _that = this;
switch (_that) {
case _ChairCheck():
return $default(_that.id,_that.chairId,_that.itemId,_that.ok,_that.note,_that.ticketId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int chairId,  int? itemId,  bool ok,  String note,  int? ticketId)?  $default,) {final _that = this;
switch (_that) {
case _ChairCheck() when $default != null:
return $default(_that.id,_that.chairId,_that.itemId,_that.ok,_that.note,_that.ticketId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ChairCheck implements ChairCheck {
  const _ChairCheck({required this.id, required this.chairId, required this.itemId, required this.ok, required this.note, required this.ticketId});
  factory _ChairCheck.fromJson(Map<String, dynamic> json) => _$ChairCheckFromJson(json);

@override final  int id;
@override final  int chairId;
@override final  int? itemId;
@override final  bool ok;
@override final  String note;
@override final  int? ticketId;

/// Create a copy of ChairCheck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairCheckCopyWith<_ChairCheck> get copyWith => __$ChairCheckCopyWithImpl<_ChairCheck>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairCheckToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairCheck&&(identical(other.id, id) || other.id == id)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.note, note) || other.note == note)&&(identical(other.ticketId, ticketId) || other.ticketId == ticketId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,chairId,itemId,ok,note,ticketId);
}

@override
String toString() {
    return 'ChairCheck(id: $id, chairId: $chairId, itemId: $itemId, ok: $ok, note: $note, ticketId: $ticketId)';
}


}

/// @nodoc
abstract mixin class _$ChairCheckCopyWith<$Res> implements $ChairCheckCopyWith<$Res> {
  factory _$ChairCheckCopyWith(_ChairCheck value, $Res Function(_ChairCheck) _then) = __$ChairCheckCopyWithImpl;
@override @useResult
$Res call({
 int id, int chairId, int? itemId, bool ok, String note, int? ticketId
});




}
/// @nodoc
class __$ChairCheckCopyWithImpl<$Res>
    implements _$ChairCheckCopyWith<$Res> {
  __$ChairCheckCopyWithImpl(this._self, this._then);

  final _ChairCheck _self;
  final $Res Function(_ChairCheck) _then;

/// Create a copy of ChairCheck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? chairId = null,Object? itemId = freezed,Object? ok = null,Object? note = null,Object? ticketId = freezed,}) {
  return _then(_ChairCheck(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int?,ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Ticket {

 int get id; int get clinicId; int get chairId; int get categoryId; bool get blocksChair;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get status; bool get isExternal; String get description; int? get openedById; DateTime get openedAt; int? get roundId; int? get chairCheckId; int? get resolvedById; String get resolution; DateTime? get resolvedAt; int get ageDays;
/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketCopyWith<Ticket> get copyWith => _$TicketCopyWithImpl<Ticket>(this as Ticket, _$identity);

  /// Serializes this Ticket to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Ticket;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ticket&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.blocksChair, _this.blocksChair) || other.blocksChair == _this.blocksChair)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isExternal, _this.isExternal) || other.isExternal == _this.isExternal)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.openedById, _this.openedById) || other.openedById == _this.openedById)&&(identical(other.openedAt, _this.openedAt) || other.openedAt == _this.openedAt)&&(identical(other.roundId, _this.roundId) || other.roundId == _this.roundId)&&(identical(other.chairCheckId, _this.chairCheckId) || other.chairCheckId == _this.chairCheckId)&&(identical(other.resolvedById, _this.resolvedById) || other.resolvedById == _this.resolvedById)&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.ageDays, _this.ageDays) || other.ageDays == _this.ageDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Ticket;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.chairId,_this.categoryId,_this.blocksChair,_this.status,_this.isExternal,_this.description,_this.openedById,_this.openedAt,_this.roundId,_this.chairCheckId,_this.resolvedById,_this.resolution,_this.resolvedAt,_this.ageDays);
}

@override
String toString() {
  final _this = this as Ticket;
  return 'Ticket(id: ${_this.id}, clinicId: ${_this.clinicId}, chairId: ${_this.chairId}, categoryId: ${_this.categoryId}, blocksChair: ${_this.blocksChair}, status: ${_this.status}, isExternal: ${_this.isExternal}, description: ${_this.description}, openedById: ${_this.openedById}, openedAt: ${_this.openedAt}, roundId: ${_this.roundId}, chairCheckId: ${_this.chairCheckId}, resolvedById: ${_this.resolvedById}, resolution: ${_this.resolution}, resolvedAt: ${_this.resolvedAt}, ageDays: ${_this.ageDays})';
}


}

/// @nodoc
abstract mixin class $TicketCopyWith<$Res>  {
  factory $TicketCopyWith(Ticket value, $Res Function(Ticket) _then) = _$TicketCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId, int chairId, int categoryId, bool blocksChair,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, bool isExternal, String description, int? openedById, DateTime openedAt, int? roundId, int? chairCheckId, int? resolvedById, String resolution, DateTime? resolvedAt, int ageDays
});




}
/// @nodoc
class _$TicketCopyWithImpl<$Res>
    implements $TicketCopyWith<$Res> {
  _$TicketCopyWithImpl(this._self, this._then);

  final Ticket _self;
  final $Res Function(Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? chairId = null,Object? categoryId = null,Object? blocksChair = null,Object? status = null,Object? isExternal = null,Object? description = null,Object? openedById = freezed,Object? openedAt = null,Object? roundId = freezed,Object? chairCheckId = freezed,Object? resolvedById = freezed,Object? resolution = null,Object? resolvedAt = freezed,Object? ageDays = null,}) {
  return _then(Ticket(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,isExternal: null == isExternal ? _self.isExternal : isExternal // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,openedById: freezed == openedById ? _self.openedById : openedById // ignore: cast_nullable_to_non_nullable
as int?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime,roundId: freezed == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int?,chairCheckId: freezed == chairCheckId ? _self.chairCheckId : chairCheckId // ignore: cast_nullable_to_non_nullable
as int?,resolvedById: freezed == resolvedById ? _self.resolvedById : resolvedById // ignore: cast_nullable_to_non_nullable
as int?,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Ticket].
extension TicketPatterns on Ticket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ticket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ticket value)  $default,){
final _that = this;
switch (_that) {
case _Ticket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ticket value)?  $default,){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays)  $default,) {final _that = this;
switch (_that) {
case _Ticket():
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays)?  $default,) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Ticket implements Ticket {
  const _Ticket({required this.id, required this.clinicId, required this.chairId, required this.categoryId, required this.blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.status, required this.isExternal, required this.description, required this.openedById, required this.openedAt, required this.roundId, required this.chairCheckId, required this.resolvedById, required this.resolution, required this.resolvedAt, required this.ageDays});
  factory _Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);

@override final  int id;
@override final  int clinicId;
@override final  int chairId;
@override final  int categoryId;
@override final  bool blocksChair;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus status;
@override final  bool isExternal;
@override final  String description;
@override final  int? openedById;
@override final  DateTime openedAt;
@override final  int? roundId;
@override final  int? chairCheckId;
@override final  int? resolvedById;
@override final  String resolution;
@override final  DateTime? resolvedAt;
@override final  int ageDays;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketCopyWith<_Ticket> get copyWith => __$TicketCopyWithImpl<_Ticket>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ticket&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.blocksChair, blocksChair) || other.blocksChair == blocksChair)&&(identical(other.status, status) || other.status == status)&&(identical(other.isExternal, isExternal) || other.isExternal == isExternal)&&(identical(other.description, description) || other.description == description)&&(identical(other.openedById, openedById) || other.openedById == openedById)&&(identical(other.openedAt, openedAt) || other.openedAt == openedAt)&&(identical(other.roundId, roundId) || other.roundId == roundId)&&(identical(other.chairCheckId, chairCheckId) || other.chairCheckId == chairCheckId)&&(identical(other.resolvedById, resolvedById) || other.resolvedById == resolvedById)&&(identical(other.resolution, resolution) || other.resolution == resolution)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.ageDays, ageDays) || other.ageDays == ageDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,chairId,categoryId,blocksChair,status,isExternal,description,openedById,openedAt,roundId,chairCheckId,resolvedById,resolution,resolvedAt,ageDays);
}

@override
String toString() {
    return 'Ticket(id: $id, clinicId: $clinicId, chairId: $chairId, categoryId: $categoryId, blocksChair: $blocksChair, status: $status, isExternal: $isExternal, description: $description, openedById: $openedById, openedAt: $openedAt, roundId: $roundId, chairCheckId: $chairCheckId, resolvedById: $resolvedById, resolution: $resolution, resolvedAt: $resolvedAt, ageDays: $ageDays)';
}


}

/// @nodoc
abstract mixin class _$TicketCopyWith<$Res> implements $TicketCopyWith<$Res> {
  factory _$TicketCopyWith(_Ticket value, $Res Function(_Ticket) _then) = __$TicketCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId, int chairId, int categoryId, bool blocksChair,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, bool isExternal, String description, int? openedById, DateTime openedAt, int? roundId, int? chairCheckId, int? resolvedById, String resolution, DateTime? resolvedAt, int ageDays
});




}
/// @nodoc
class __$TicketCopyWithImpl<$Res>
    implements _$TicketCopyWith<$Res> {
  __$TicketCopyWithImpl(this._self, this._then);

  final _Ticket _self;
  final $Res Function(_Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? chairId = null,Object? categoryId = null,Object? blocksChair = null,Object? status = null,Object? isExternal = null,Object? description = null,Object? openedById = freezed,Object? openedAt = null,Object? roundId = freezed,Object? chairCheckId = freezed,Object? resolvedById = freezed,Object? resolution = null,Object? resolvedAt = freezed,Object? ageDays = null,}) {
  return _then(_Ticket(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,isExternal: null == isExternal ? _self.isExternal : isExternal // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,openedById: freezed == openedById ? _self.openedById : openedById // ignore: cast_nullable_to_non_nullable
as int?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime,roundId: freezed == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int?,chairCheckId: freezed == chairCheckId ? _self.chairCheckId : chairCheckId // ignore: cast_nullable_to_non_nullable
as int?,resolvedById: freezed == resolvedById ? _self.resolvedById : resolvedById // ignore: cast_nullable_to_non_nullable
as int?,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TicketCreateRequest {

 int get chairId; int? get categoryId; String get description; List<int>? get mediaIds;
/// Create a copy of TicketCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketCreateRequestCopyWith<TicketCreateRequest> get copyWith => _$TicketCreateRequestCopyWithImpl<TicketCreateRequest>(this as TicketCreateRequest, _$identity);

  /// Serializes this TicketCreateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketCreateRequest&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketCreateRequest;
  return Object.hash(runtimeType,_this.chairId,_this.categoryId,_this.description,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as TicketCreateRequest;
  return 'TicketCreateRequest(chairId: ${_this.chairId}, categoryId: ${_this.categoryId}, description: ${_this.description}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $TicketCreateRequestCopyWith<$Res>  {
  factory $TicketCreateRequestCopyWith(TicketCreateRequest value, $Res Function(TicketCreateRequest) _then) = _$TicketCreateRequestCopyWithImpl;
@useResult
$Res call({
 int chairId, int? categoryId, String description, List<int>? mediaIds
});




}
/// @nodoc
class _$TicketCreateRequestCopyWithImpl<$Res>
    implements $TicketCreateRequestCopyWith<$Res> {
  _$TicketCreateRequestCopyWithImpl(this._self, this._then);

  final TicketCreateRequest _self;
  final $Res Function(TicketCreateRequest) _then;

/// Create a copy of TicketCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chairId = null,Object? categoryId = freezed,Object? description = null,Object? mediaIds = freezed,}) {
  return _then(TicketCreateRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketCreateRequest].
extension TicketCreateRequestPatterns on TicketCreateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketCreateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketCreateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketCreateRequest value)  $default,){
final _that = this;
switch (_that) {
case _TicketCreateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketCreateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TicketCreateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int chairId,  int? categoryId,  String description,  List<int>? mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketCreateRequest() when $default != null:
return $default(_that.chairId,_that.categoryId,_that.description,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int chairId,  int? categoryId,  String description,  List<int>? mediaIds)  $default,) {final _that = this;
switch (_that) {
case _TicketCreateRequest():
return $default(_that.chairId,_that.categoryId,_that.description,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int chairId,  int? categoryId,  String description,  List<int>? mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _TicketCreateRequest() when $default != null:
return $default(_that.chairId,_that.categoryId,_that.description,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _TicketCreateRequest implements TicketCreateRequest {
  const _TicketCreateRequest({required this.chairId, this.categoryId, required this.description,  List<int>? mediaIds}): _mediaIds = mediaIds;
  factory _TicketCreateRequest.fromJson(Map<String, dynamic> json) => _$TicketCreateRequestFromJson(json);

@override final  int chairId;
@override final  int? categoryId;
@override final  String description;
 final  List<int>? _mediaIds;
@override List<int>? get mediaIds {
  final value = _mediaIds;
  if (value == null) return null;
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of TicketCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketCreateRequestCopyWith<_TicketCreateRequest> get copyWith => __$TicketCreateRequestCopyWithImpl<_TicketCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketCreateRequest&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chairId,categoryId,description,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'TicketCreateRequest(chairId: $chairId, categoryId: $categoryId, description: $description, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$TicketCreateRequestCopyWith<$Res> implements $TicketCreateRequestCopyWith<$Res> {
  factory _$TicketCreateRequestCopyWith(_TicketCreateRequest value, $Res Function(_TicketCreateRequest) _then) = __$TicketCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 int chairId, int? categoryId, String description, List<int>? mediaIds
});




}
/// @nodoc
class __$TicketCreateRequestCopyWithImpl<$Res>
    implements _$TicketCreateRequestCopyWith<$Res> {
  __$TicketCreateRequestCopyWithImpl(this._self, this._then);

  final _TicketCreateRequest _self;
  final $Res Function(_TicketCreateRequest) _then;

/// Create a copy of TicketCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chairId = null,Object? categoryId = freezed,Object? description = null,Object? mediaIds = freezed,}) {
  return _then(_TicketCreateRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}


}


/// @nodoc
mixin _$TicketExternalRequest {

 String get note;
/// Create a copy of TicketExternalRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketExternalRequestCopyWith<TicketExternalRequest> get copyWith => _$TicketExternalRequestCopyWithImpl<TicketExternalRequest>(this as TicketExternalRequest, _$identity);

  /// Serializes this TicketExternalRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketExternalRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketExternalRequest&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketExternalRequest;
  return Object.hash(runtimeType,_this.note);
}

@override
String toString() {
  final _this = this as TicketExternalRequest;
  return 'TicketExternalRequest(note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $TicketExternalRequestCopyWith<$Res>  {
  factory $TicketExternalRequestCopyWith(TicketExternalRequest value, $Res Function(TicketExternalRequest) _then) = _$TicketExternalRequestCopyWithImpl;
@useResult
$Res call({
 String note
});




}
/// @nodoc
class _$TicketExternalRequestCopyWithImpl<$Res>
    implements $TicketExternalRequestCopyWith<$Res> {
  _$TicketExternalRequestCopyWithImpl(this._self, this._then);

  final TicketExternalRequest _self;
  final $Res Function(TicketExternalRequest) _then;

/// Create a copy of TicketExternalRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? note = null,}) {
  return _then(TicketExternalRequest(
note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketExternalRequest].
extension TicketExternalRequestPatterns on TicketExternalRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketExternalRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketExternalRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketExternalRequest value)  $default,){
final _that = this;
switch (_that) {
case _TicketExternalRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketExternalRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TicketExternalRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketExternalRequest() when $default != null:
return $default(_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String note)  $default,) {final _that = this;
switch (_that) {
case _TicketExternalRequest():
return $default(_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String note)?  $default,) {final _that = this;
switch (_that) {
case _TicketExternalRequest() when $default != null:
return $default(_that.note);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _TicketExternalRequest implements TicketExternalRequest {
  const _TicketExternalRequest({required this.note});
  factory _TicketExternalRequest.fromJson(Map<String, dynamic> json) => _$TicketExternalRequestFromJson(json);

@override final  String note;

/// Create a copy of TicketExternalRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketExternalRequestCopyWith<_TicketExternalRequest> get copyWith => __$TicketExternalRequestCopyWithImpl<_TicketExternalRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketExternalRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketExternalRequest&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,note);
}

@override
String toString() {
    return 'TicketExternalRequest(note: $note)';
}


}

/// @nodoc
abstract mixin class _$TicketExternalRequestCopyWith<$Res> implements $TicketExternalRequestCopyWith<$Res> {
  factory _$TicketExternalRequestCopyWith(_TicketExternalRequest value, $Res Function(_TicketExternalRequest) _then) = __$TicketExternalRequestCopyWithImpl;
@override @useResult
$Res call({
 String note
});




}
/// @nodoc
class __$TicketExternalRequestCopyWithImpl<$Res>
    implements _$TicketExternalRequestCopyWith<$Res> {
  __$TicketExternalRequestCopyWithImpl(this._self, this._then);

  final _TicketExternalRequest _self;
  final $Res Function(_TicketExternalRequest) _then;

/// Create a copy of TicketExternalRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(_TicketExternalRequest(
note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TicketResolveRequest {

 String get resolution; List<int>? get mediaIds;
/// Create a copy of TicketResolveRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketResolveRequestCopyWith<TicketResolveRequest> get copyWith => _$TicketResolveRequestCopyWithImpl<TicketResolveRequest>(this as TicketResolveRequest, _$identity);

  /// Serializes this TicketResolveRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketResolveRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketResolveRequest&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketResolveRequest;
  return Object.hash(runtimeType,_this.resolution,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as TicketResolveRequest;
  return 'TicketResolveRequest(resolution: ${_this.resolution}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $TicketResolveRequestCopyWith<$Res>  {
  factory $TicketResolveRequestCopyWith(TicketResolveRequest value, $Res Function(TicketResolveRequest) _then) = _$TicketResolveRequestCopyWithImpl;
@useResult
$Res call({
 String resolution, List<int>? mediaIds
});




}
/// @nodoc
class _$TicketResolveRequestCopyWithImpl<$Res>
    implements $TicketResolveRequestCopyWith<$Res> {
  _$TicketResolveRequestCopyWithImpl(this._self, this._then);

  final TicketResolveRequest _self;
  final $Res Function(TicketResolveRequest) _then;

/// Create a copy of TicketResolveRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? resolution = null,Object? mediaIds = freezed,}) {
  return _then(TicketResolveRequest(
resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketResolveRequest].
extension TicketResolveRequestPatterns on TicketResolveRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketResolveRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketResolveRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketResolveRequest value)  $default,){
final _that = this;
switch (_that) {
case _TicketResolveRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketResolveRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TicketResolveRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String resolution,  List<int>? mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketResolveRequest() when $default != null:
return $default(_that.resolution,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String resolution,  List<int>? mediaIds)  $default,) {final _that = this;
switch (_that) {
case _TicketResolveRequest():
return $default(_that.resolution,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String resolution,  List<int>? mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _TicketResolveRequest() when $default != null:
return $default(_that.resolution,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _TicketResolveRequest implements TicketResolveRequest {
  const _TicketResolveRequest({required this.resolution,  List<int>? mediaIds}): _mediaIds = mediaIds;
  factory _TicketResolveRequest.fromJson(Map<String, dynamic> json) => _$TicketResolveRequestFromJson(json);

@override final  String resolution;
 final  List<int>? _mediaIds;
@override List<int>? get mediaIds {
  final value = _mediaIds;
  if (value == null) return null;
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of TicketResolveRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketResolveRequestCopyWith<_TicketResolveRequest> get copyWith => __$TicketResolveRequestCopyWithImpl<_TicketResolveRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketResolveRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketResolveRequest&&(identical(other.resolution, resolution) || other.resolution == resolution)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,resolution,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'TicketResolveRequest(resolution: $resolution, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$TicketResolveRequestCopyWith<$Res> implements $TicketResolveRequestCopyWith<$Res> {
  factory _$TicketResolveRequestCopyWith(_TicketResolveRequest value, $Res Function(_TicketResolveRequest) _then) = __$TicketResolveRequestCopyWithImpl;
@override @useResult
$Res call({
 String resolution, List<int>? mediaIds
});




}
/// @nodoc
class __$TicketResolveRequestCopyWithImpl<$Res>
    implements _$TicketResolveRequestCopyWith<$Res> {
  __$TicketResolveRequestCopyWithImpl(this._self, this._then);

  final _TicketResolveRequest _self;
  final $Res Function(_TicketResolveRequest) _then;

/// Create a copy of TicketResolveRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? resolution = null,Object? mediaIds = freezed,}) {
  return _then(_TicketResolveRequest(
resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}


}


/// @nodoc
mixin _$TicketEvent {

@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus? get fromStatus;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get toStatus; int? get byId; String get note; DateTime get at;
/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketEventCopyWith<TicketEvent> get copyWith => _$TicketEventCopyWithImpl<TicketEvent>(this as TicketEvent, _$identity);

  /// Serializes this TicketEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketEvent&&(identical(other.fromStatus, _this.fromStatus) || other.fromStatus == _this.fromStatus)&&(identical(other.toStatus, _this.toStatus) || other.toStatus == _this.toStatus)&&(identical(other.byId, _this.byId) || other.byId == _this.byId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.at, _this.at) || other.at == _this.at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketEvent;
  return Object.hash(runtimeType,_this.fromStatus,_this.toStatus,_this.byId,_this.note,_this.at);
}

@override
String toString() {
  final _this = this as TicketEvent;
  return 'TicketEvent(fromStatus: ${_this.fromStatus}, toStatus: ${_this.toStatus}, byId: ${_this.byId}, note: ${_this.note}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $TicketEventCopyWith<$Res>  {
  factory $TicketEventCopyWith(TicketEvent value, $Res Function(TicketEvent) _then) = _$TicketEventCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus? fromStatus,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus toStatus, int? byId, String note, DateTime at
});




}
/// @nodoc
class _$TicketEventCopyWithImpl<$Res>
    implements $TicketEventCopyWith<$Res> {
  _$TicketEventCopyWithImpl(this._self, this._then);

  final TicketEvent _self;
  final $Res Function(TicketEvent) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromStatus = freezed,Object? toStatus = null,Object? byId = freezed,Object? note = null,Object? at = null,}) {
  return _then(TicketEvent(
fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as TicketStatus?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as TicketStatus,byId: freezed == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketEvent].
extension TicketEventPatterns on TicketEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketEvent value)  $default,){
final _that = this;
switch (_that) {
case _TicketEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus? fromStatus, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus toStatus,  int? byId,  String note,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
return $default(_that.fromStatus,_that.toStatus,_that.byId,_that.note,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus? fromStatus, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus toStatus,  int? byId,  String note,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _TicketEvent():
return $default(_that.fromStatus,_that.toStatus,_that.byId,_that.note,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus? fromStatus, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus toStatus,  int? byId,  String note,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _TicketEvent() when $default != null:
return $default(_that.fromStatus,_that.toStatus,_that.byId,_that.note,_that.at);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _TicketEvent implements TicketEvent {
  const _TicketEvent({@JsonKey(unknownEnumValue: TicketStatus.unknown) required this.fromStatus, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.toStatus, required this.byId, required this.note, required this.at});
  factory _TicketEvent.fromJson(Map<String, dynamic> json) => _$TicketEventFromJson(json);

@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus? fromStatus;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus toStatus;
@override final  int? byId;
@override final  String note;
@override final  DateTime at;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketEventCopyWith<_TicketEvent> get copyWith => __$TicketEventCopyWithImpl<_TicketEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketEvent&&(identical(other.fromStatus, fromStatus) || other.fromStatus == fromStatus)&&(identical(other.toStatus, toStatus) || other.toStatus == toStatus)&&(identical(other.byId, byId) || other.byId == byId)&&(identical(other.note, note) || other.note == note)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fromStatus,toStatus,byId,note,at);
}

@override
String toString() {
    return 'TicketEvent(fromStatus: $fromStatus, toStatus: $toStatus, byId: $byId, note: $note, at: $at)';
}


}

/// @nodoc
abstract mixin class _$TicketEventCopyWith<$Res> implements $TicketEventCopyWith<$Res> {
  factory _$TicketEventCopyWith(_TicketEvent value, $Res Function(_TicketEvent) _then) = __$TicketEventCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus? fromStatus,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus toStatus, int? byId, String note, DateTime at
});




}
/// @nodoc
class __$TicketEventCopyWithImpl<$Res>
    implements _$TicketEventCopyWith<$Res> {
  __$TicketEventCopyWithImpl(this._self, this._then);

  final _TicketEvent _self;
  final $Res Function(_TicketEvent) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromStatus = freezed,Object? toStatus = null,Object? byId = freezed,Object? note = null,Object? at = null,}) {
  return _then(_TicketEvent(
fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as TicketStatus?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as TicketStatus,byId: freezed == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TicketWithEvents {

 int get id; int get clinicId; int get chairId; int get categoryId; bool get blocksChair;@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus get status; bool get isExternal; String get description; int? get openedById; DateTime get openedAt; int? get roundId; int? get chairCheckId; int? get resolvedById; String get resolution; DateTime? get resolvedAt; int get ageDays; List<TicketEvent> get events;
/// Create a copy of TicketWithEvents
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketWithEventsCopyWith<TicketWithEvents> get copyWith => _$TicketWithEventsCopyWithImpl<TicketWithEvents>(this as TicketWithEvents, _$identity);

  /// Serializes this TicketWithEvents to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TicketWithEvents;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketWithEvents&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.blocksChair, _this.blocksChair) || other.blocksChair == _this.blocksChair)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isExternal, _this.isExternal) || other.isExternal == _this.isExternal)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.openedById, _this.openedById) || other.openedById == _this.openedById)&&(identical(other.openedAt, _this.openedAt) || other.openedAt == _this.openedAt)&&(identical(other.roundId, _this.roundId) || other.roundId == _this.roundId)&&(identical(other.chairCheckId, _this.chairCheckId) || other.chairCheckId == _this.chairCheckId)&&(identical(other.resolvedById, _this.resolvedById) || other.resolvedById == _this.resolvedById)&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.ageDays, _this.ageDays) || other.ageDays == _this.ageDays)&&const DeepCollectionEquality().equals(other.events, _this.events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TicketWithEvents;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.chairId,_this.categoryId,_this.blocksChair,_this.status,_this.isExternal,_this.description,_this.openedById,_this.openedAt,_this.roundId,_this.chairCheckId,_this.resolvedById,_this.resolution,_this.resolvedAt,_this.ageDays,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as TicketWithEvents;
  return 'TicketWithEvents(id: ${_this.id}, clinicId: ${_this.clinicId}, chairId: ${_this.chairId}, categoryId: ${_this.categoryId}, blocksChair: ${_this.blocksChair}, status: ${_this.status}, isExternal: ${_this.isExternal}, description: ${_this.description}, openedById: ${_this.openedById}, openedAt: ${_this.openedAt}, roundId: ${_this.roundId}, chairCheckId: ${_this.chairCheckId}, resolvedById: ${_this.resolvedById}, resolution: ${_this.resolution}, resolvedAt: ${_this.resolvedAt}, ageDays: ${_this.ageDays}, events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $TicketWithEventsCopyWith<$Res>  {
  factory $TicketWithEventsCopyWith(TicketWithEvents value, $Res Function(TicketWithEvents) _then) = _$TicketWithEventsCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId, int chairId, int categoryId, bool blocksChair,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, bool isExternal, String description, int? openedById, DateTime openedAt, int? roundId, int? chairCheckId, int? resolvedById, String resolution, DateTime? resolvedAt, int ageDays, List<TicketEvent> events
});




}
/// @nodoc
class _$TicketWithEventsCopyWithImpl<$Res>
    implements $TicketWithEventsCopyWith<$Res> {
  _$TicketWithEventsCopyWithImpl(this._self, this._then);

  final TicketWithEvents _self;
  final $Res Function(TicketWithEvents) _then;

/// Create a copy of TicketWithEvents
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? chairId = null,Object? categoryId = null,Object? blocksChair = null,Object? status = null,Object? isExternal = null,Object? description = null,Object? openedById = freezed,Object? openedAt = null,Object? roundId = freezed,Object? chairCheckId = freezed,Object? resolvedById = freezed,Object? resolution = null,Object? resolvedAt = freezed,Object? ageDays = null,Object? events = null,}) {
  return _then(TicketWithEvents(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,isExternal: null == isExternal ? _self.isExternal : isExternal // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,openedById: freezed == openedById ? _self.openedById : openedById // ignore: cast_nullable_to_non_nullable
as int?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime,roundId: freezed == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int?,chairCheckId: freezed == chairCheckId ? _self.chairCheckId : chairCheckId // ignore: cast_nullable_to_non_nullable
as int?,resolvedById: freezed == resolvedById ? _self.resolvedById : resolvedById // ignore: cast_nullable_to_non_nullable
as int?,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TicketEvent>,
  ));
}

}


/// Adds pattern-matching-related methods to [TicketWithEvents].
extension TicketWithEventsPatterns on TicketWithEvents {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketWithEvents value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketWithEvents() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketWithEvents value)  $default,){
final _that = this;
switch (_that) {
case _TicketWithEvents():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketWithEvents value)?  $default,){
final _that = this;
switch (_that) {
case _TicketWithEvents() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays,  List<TicketEvent> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketWithEvents() when $default != null:
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays,  List<TicketEvent> events)  $default,) {final _that = this;
switch (_that) {
case _TicketWithEvents():
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId,  int chairId,  int categoryId,  bool blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown)  TicketStatus status,  bool isExternal,  String description,  int? openedById,  DateTime openedAt,  int? roundId,  int? chairCheckId,  int? resolvedById,  String resolution,  DateTime? resolvedAt,  int ageDays,  List<TicketEvent> events)?  $default,) {final _that = this;
switch (_that) {
case _TicketWithEvents() when $default != null:
return $default(_that.id,_that.clinicId,_that.chairId,_that.categoryId,_that.blocksChair,_that.status,_that.isExternal,_that.description,_that.openedById,_that.openedAt,_that.roundId,_that.chairCheckId,_that.resolvedById,_that.resolution,_that.resolvedAt,_that.ageDays,_that.events);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _TicketWithEvents implements TicketWithEvents {
  const _TicketWithEvents({required this.id, required this.clinicId, required this.chairId, required this.categoryId, required this.blocksChair, @JsonKey(unknownEnumValue: TicketStatus.unknown) required this.status, required this.isExternal, required this.description, required this.openedById, required this.openedAt, required this.roundId, required this.chairCheckId, required this.resolvedById, required this.resolution, required this.resolvedAt, required this.ageDays, required  List<TicketEvent> events}): _events = events;
  factory _TicketWithEvents.fromJson(Map<String, dynamic> json) => _$TicketWithEventsFromJson(json);

@override final  int id;
@override final  int clinicId;
@override final  int chairId;
@override final  int categoryId;
@override final  bool blocksChair;
@override@JsonKey(unknownEnumValue: TicketStatus.unknown) final  TicketStatus status;
@override final  bool isExternal;
@override final  String description;
@override final  int? openedById;
@override final  DateTime openedAt;
@override final  int? roundId;
@override final  int? chairCheckId;
@override final  int? resolvedById;
@override final  String resolution;
@override final  DateTime? resolvedAt;
@override final  int ageDays;
 final  List<TicketEvent> _events;
@override List<TicketEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of TicketWithEvents
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketWithEventsCopyWith<_TicketWithEvents> get copyWith => __$TicketWithEventsCopyWithImpl<_TicketWithEvents>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TicketWithEventsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketWithEvents&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.blocksChair, blocksChair) || other.blocksChair == blocksChair)&&(identical(other.status, status) || other.status == status)&&(identical(other.isExternal, isExternal) || other.isExternal == isExternal)&&(identical(other.description, description) || other.description == description)&&(identical(other.openedById, openedById) || other.openedById == openedById)&&(identical(other.openedAt, openedAt) || other.openedAt == openedAt)&&(identical(other.roundId, roundId) || other.roundId == roundId)&&(identical(other.chairCheckId, chairCheckId) || other.chairCheckId == chairCheckId)&&(identical(other.resolvedById, resolvedById) || other.resolvedById == resolvedById)&&(identical(other.resolution, resolution) || other.resolution == resolution)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.ageDays, ageDays) || other.ageDays == ageDays)&&const DeepCollectionEquality().equals(other.events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,chairId,categoryId,blocksChair,status,isExternal,description,openedById,openedAt,roundId,chairCheckId,resolvedById,resolution,resolvedAt,ageDays,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'TicketWithEvents(id: $id, clinicId: $clinicId, chairId: $chairId, categoryId: $categoryId, blocksChair: $blocksChair, status: $status, isExternal: $isExternal, description: $description, openedById: $openedById, openedAt: $openedAt, roundId: $roundId, chairCheckId: $chairCheckId, resolvedById: $resolvedById, resolution: $resolution, resolvedAt: $resolvedAt, ageDays: $ageDays, events: $events)';
}


}

/// @nodoc
abstract mixin class _$TicketWithEventsCopyWith<$Res> implements $TicketWithEventsCopyWith<$Res> {
  factory _$TicketWithEventsCopyWith(_TicketWithEvents value, $Res Function(_TicketWithEvents) _then) = __$TicketWithEventsCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId, int chairId, int categoryId, bool blocksChair,@JsonKey(unknownEnumValue: TicketStatus.unknown) TicketStatus status, bool isExternal, String description, int? openedById, DateTime openedAt, int? roundId, int? chairCheckId, int? resolvedById, String resolution, DateTime? resolvedAt, int ageDays, List<TicketEvent> events
});




}
/// @nodoc
class __$TicketWithEventsCopyWithImpl<$Res>
    implements _$TicketWithEventsCopyWith<$Res> {
  __$TicketWithEventsCopyWithImpl(this._self, this._then);

  final _TicketWithEvents _self;
  final $Res Function(_TicketWithEvents) _then;

/// Create a copy of TicketWithEvents
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? chairId = null,Object? categoryId = null,Object? blocksChair = null,Object? status = null,Object? isExternal = null,Object? description = null,Object? openedById = freezed,Object? openedAt = null,Object? roundId = freezed,Object? chairCheckId = freezed,Object? resolvedById = freezed,Object? resolution = null,Object? resolvedAt = freezed,Object? ageDays = null,Object? events = null,}) {
  return _then(_TicketWithEvents(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,isExternal: null == isExternal ? _self.isExternal : isExternal // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,openedById: freezed == openedById ? _self.openedById : openedById // ignore: cast_nullable_to_non_nullable
as int?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as DateTime,roundId: freezed == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int?,chairCheckId: freezed == chairCheckId ? _self.chairCheckId : chairCheckId // ignore: cast_nullable_to_non_nullable
as int?,resolvedById: freezed == resolvedById ? _self.resolvedById : resolvedById // ignore: cast_nullable_to_non_nullable
as int?,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TicketEvent>,
  ));
}


}


/// @nodoc
mixin _$ChairHistory {

 int get chairId; int get clinicId;@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus get status; List<HistoryRound> get rounds; List<TicketWithEvents> get tickets;
/// Create a copy of ChairHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairHistoryCopyWith<ChairHistory> get copyWith => _$ChairHistoryCopyWithImpl<ChairHistory>(this as ChairHistory, _$identity);

  /// Serializes this ChairHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairHistory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairHistory&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.rounds, _this.rounds)&&const DeepCollectionEquality().equals(other.tickets, _this.tickets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairHistory;
  return Object.hash(runtimeType,_this.chairId,_this.clinicId,_this.status,const DeepCollectionEquality().hash(_this.rounds),const DeepCollectionEquality().hash(_this.tickets));
}

@override
String toString() {
  final _this = this as ChairHistory;
  return 'ChairHistory(chairId: ${_this.chairId}, clinicId: ${_this.clinicId}, status: ${_this.status}, rounds: ${_this.rounds}, tickets: ${_this.tickets})';
}


}

/// @nodoc
abstract mixin class $ChairHistoryCopyWith<$Res>  {
  factory $ChairHistoryCopyWith(ChairHistory value, $Res Function(ChairHistory) _then) = _$ChairHistoryCopyWithImpl;
@useResult
$Res call({
 int chairId, int clinicId,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, List<HistoryRound> rounds, List<TicketWithEvents> tickets
});




}
/// @nodoc
class _$ChairHistoryCopyWithImpl<$Res>
    implements $ChairHistoryCopyWith<$Res> {
  _$ChairHistoryCopyWithImpl(this._self, this._then);

  final ChairHistory _self;
  final $Res Function(ChairHistory) _then;

/// Create a copy of ChairHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chairId = null,Object? clinicId = null,Object? status = null,Object? rounds = null,Object? tickets = null,}) {
  return _then(ChairHistory(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as List<HistoryRound>,tickets: null == tickets ? _self.tickets : tickets // ignore: cast_nullable_to_non_nullable
as List<TicketWithEvents>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairHistory].
extension ChairHistoryPatterns on ChairHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairHistory value)  $default,){
final _that = this;
switch (_that) {
case _ChairHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairHistory value)?  $default,){
final _that = this;
switch (_that) {
case _ChairHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int chairId,  int clinicId, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  List<HistoryRound> rounds,  List<TicketWithEvents> tickets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairHistory() when $default != null:
return $default(_that.chairId,_that.clinicId,_that.status,_that.rounds,_that.tickets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int chairId,  int clinicId, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  List<HistoryRound> rounds,  List<TicketWithEvents> tickets)  $default,) {final _that = this;
switch (_that) {
case _ChairHistory():
return $default(_that.chairId,_that.clinicId,_that.status,_that.rounds,_that.tickets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int chairId,  int clinicId, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  List<HistoryRound> rounds,  List<TicketWithEvents> tickets)?  $default,) {final _that = this;
switch (_that) {
case _ChairHistory() when $default != null:
return $default(_that.chairId,_that.clinicId,_that.status,_that.rounds,_that.tickets);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ChairHistory implements ChairHistory {
  const _ChairHistory({required this.chairId, required this.clinicId, @JsonKey(unknownEnumValue: ChairStatus.unknown) required this.status, required  List<HistoryRound> rounds, required  List<TicketWithEvents> tickets}): _rounds = rounds,_tickets = tickets;
  factory _ChairHistory.fromJson(Map<String, dynamic> json) => _$ChairHistoryFromJson(json);

@override final  int chairId;
@override final  int clinicId;
@override@JsonKey(unknownEnumValue: ChairStatus.unknown) final  ChairStatus status;
 final  List<HistoryRound> _rounds;
@override List<HistoryRound> get rounds {
  if (_rounds is EqualUnmodifiableListView) return _rounds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rounds);
}

 final  List<TicketWithEvents> _tickets;
@override List<TicketWithEvents> get tickets {
  if (_tickets is EqualUnmodifiableListView) return _tickets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tickets);
}


/// Create a copy of ChairHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairHistoryCopyWith<_ChairHistory> get copyWith => __$ChairHistoryCopyWithImpl<_ChairHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairHistory&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.rounds, _rounds)&&const DeepCollectionEquality().equals(other.tickets, _tickets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chairId,clinicId,status,const DeepCollectionEquality().hash(_rounds),const DeepCollectionEquality().hash(_tickets));
}

@override
String toString() {
    return 'ChairHistory(chairId: $chairId, clinicId: $clinicId, status: $status, rounds: $rounds, tickets: $tickets)';
}


}

/// @nodoc
abstract mixin class _$ChairHistoryCopyWith<$Res> implements $ChairHistoryCopyWith<$Res> {
  factory _$ChairHistoryCopyWith(_ChairHistory value, $Res Function(_ChairHistory) _then) = __$ChairHistoryCopyWithImpl;
@override @useResult
$Res call({
 int chairId, int clinicId,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, List<HistoryRound> rounds, List<TicketWithEvents> tickets
});




}
/// @nodoc
class __$ChairHistoryCopyWithImpl<$Res>
    implements _$ChairHistoryCopyWith<$Res> {
  __$ChairHistoryCopyWithImpl(this._self, this._then);

  final _ChairHistory _self;
  final $Res Function(_ChairHistory) _then;

/// Create a copy of ChairHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chairId = null,Object? clinicId = null,Object? status = null,Object? rounds = null,Object? tickets = null,}) {
  return _then(_ChairHistory(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,rounds: null == rounds ? _self._rounds : rounds // ignore: cast_nullable_to_non_nullable
as List<HistoryRound>,tickets: null == tickets ? _self._tickets : tickets // ignore: cast_nullable_to_non_nullable
as List<TicketWithEvents>,
  ));
}


}


/// @nodoc
mixin _$HistoryRound {

 int get roundId;@DateOnlyConverter() DateTime get day;@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind get kind; int get byId; DateTime get submittedAt;/// Sent after the hours of this round.
 bool get late; List<ChairCheck> get checks;
/// Create a copy of HistoryRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryRoundCopyWith<HistoryRound> get copyWith => _$HistoryRoundCopyWithImpl<HistoryRound>(this as HistoryRound, _$identity);

  /// Serializes this HistoryRound to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryRound;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryRound&&(identical(other.roundId, _this.roundId) || other.roundId == _this.roundId)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.byId, _this.byId) || other.byId == _this.byId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.late, _this.late) || other.late == _this.late)&&const DeepCollectionEquality().equals(other.checks, _this.checks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryRound;
  return Object.hash(runtimeType,_this.roundId,_this.day,_this.kind,_this.byId,_this.submittedAt,_this.late,const DeepCollectionEquality().hash(_this.checks));
}

@override
String toString() {
  final _this = this as HistoryRound;
  return 'HistoryRound(roundId: ${_this.roundId}, day: ${_this.day}, kind: ${_this.kind}, byId: ${_this.byId}, submittedAt: ${_this.submittedAt}, late: ${_this.late}, checks: ${_this.checks})';
}


}

/// @nodoc
abstract mixin class $HistoryRoundCopyWith<$Res>  {
  factory $HistoryRoundCopyWith(HistoryRound value, $Res Function(HistoryRound) _then) = _$HistoryRoundCopyWithImpl;
@useResult
$Res call({
 int roundId,@DateOnlyConverter() DateTime day,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, int byId, DateTime submittedAt, bool late, List<ChairCheck> checks
});




}
/// @nodoc
class _$HistoryRoundCopyWithImpl<$Res>
    implements $HistoryRoundCopyWith<$Res> {
  _$HistoryRoundCopyWithImpl(this._self, this._then);

  final HistoryRound _self;
  final $Res Function(HistoryRound) _then;

/// Create a copy of HistoryRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundId = null,Object? day = null,Object? kind = null,Object? byId = null,Object? submittedAt = null,Object? late = null,Object? checks = null,}) {
  return _then(HistoryRound(
roundId: null == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,byId: null == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,checks: null == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<ChairCheck>,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryRound].
extension HistoryRoundPatterns on HistoryRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryRound value)  $default,){
final _that = this;
switch (_that) {
case _HistoryRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryRound value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  List<ChairCheck> checks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryRound() when $default != null:
return $default(_that.roundId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.checks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  List<ChairCheck> checks)  $default,) {final _that = this;
switch (_that) {
case _HistoryRound():
return $default(_that.roundId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.checks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundId, @DateOnlyConverter()  DateTime day, @JsonKey(unknownEnumValue: RoundKind.unknown)  RoundKind kind,  int byId,  DateTime submittedAt,  bool late,  List<ChairCheck> checks)?  $default,) {final _that = this;
switch (_that) {
case _HistoryRound() when $default != null:
return $default(_that.roundId,_that.day,_that.kind,_that.byId,_that.submittedAt,_that.late,_that.checks);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _HistoryRound implements HistoryRound {
  const _HistoryRound({required this.roundId, @DateOnlyConverter() required this.day, @JsonKey(unknownEnumValue: RoundKind.unknown) required this.kind, required this.byId, required this.submittedAt, required this.late, required  List<ChairCheck> checks}): _checks = checks;
  factory _HistoryRound.fromJson(Map<String, dynamic> json) => _$HistoryRoundFromJson(json);

@override final  int roundId;
@override@DateOnlyConverter() final  DateTime day;
@override@JsonKey(unknownEnumValue: RoundKind.unknown) final  RoundKind kind;
@override final  int byId;
@override final  DateTime submittedAt;
/// Sent after the hours of this round.
@override final  bool late;
 final  List<ChairCheck> _checks;
@override List<ChairCheck> get checks {
  if (_checks is EqualUnmodifiableListView) return _checks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checks);
}


/// Create a copy of HistoryRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryRoundCopyWith<_HistoryRound> get copyWith => __$HistoryRoundCopyWithImpl<_HistoryRound>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryRoundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryRound&&(identical(other.roundId, roundId) || other.roundId == roundId)&&(identical(other.day, day) || other.day == day)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.byId, byId) || other.byId == byId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.late, late) || other.late == late)&&const DeepCollectionEquality().equals(other.checks, _checks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,roundId,day,kind,byId,submittedAt,late,const DeepCollectionEquality().hash(_checks));
}

@override
String toString() {
    return 'HistoryRound(roundId: $roundId, day: $day, kind: $kind, byId: $byId, submittedAt: $submittedAt, late: $late, checks: $checks)';
}


}

/// @nodoc
abstract mixin class _$HistoryRoundCopyWith<$Res> implements $HistoryRoundCopyWith<$Res> {
  factory _$HistoryRoundCopyWith(_HistoryRound value, $Res Function(_HistoryRound) _then) = __$HistoryRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundId,@DateOnlyConverter() DateTime day,@JsonKey(unknownEnumValue: RoundKind.unknown) RoundKind kind, int byId, DateTime submittedAt, bool late, List<ChairCheck> checks
});




}
/// @nodoc
class __$HistoryRoundCopyWithImpl<$Res>
    implements _$HistoryRoundCopyWith<$Res> {
  __$HistoryRoundCopyWithImpl(this._self, this._then);

  final _HistoryRound _self;
  final $Res Function(_HistoryRound) _then;

/// Create a copy of HistoryRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundId = null,Object? day = null,Object? kind = null,Object? byId = null,Object? submittedAt = null,Object? late = null,Object? checks = null,}) {
  return _then(_HistoryRound(
roundId: null == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RoundKind,byId: null == byId ? _self.byId : byId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,late: null == late ? _self.late : late // ignore: cast_nullable_to_non_nullable
as bool,checks: null == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<ChairCheck>,
  ));
}


}

// dart format on
