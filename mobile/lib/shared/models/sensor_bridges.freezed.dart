// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sensor_bridges.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SensorBridge {

 int get clinicId; String get clinicNumber; String get clinicNameAr; String get clinicNameEn; String get sensorNumber; String get pairingCode;
/// Create a copy of SensorBridge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorBridgeCopyWith<SensorBridge> get copyWith => _$SensorBridgeCopyWithImpl<SensorBridge>(this as SensorBridge, _$identity);

  /// Serializes this SensorBridge to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SensorBridge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorBridge&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.clinicNumber, _this.clinicNumber) || other.clinicNumber == _this.clinicNumber)&&(identical(other.clinicNameAr, _this.clinicNameAr) || other.clinicNameAr == _this.clinicNameAr)&&(identical(other.clinicNameEn, _this.clinicNameEn) || other.clinicNameEn == _this.clinicNameEn)&&(identical(other.sensorNumber, _this.sensorNumber) || other.sensorNumber == _this.sensorNumber)&&(identical(other.pairingCode, _this.pairingCode) || other.pairingCode == _this.pairingCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SensorBridge;
  return Object.hash(runtimeType,_this.clinicId,_this.clinicNumber,_this.clinicNameAr,_this.clinicNameEn,_this.sensorNumber,_this.pairingCode);
}

@override
String toString() {
  final _this = this as SensorBridge;
  return 'SensorBridge(clinicId: ${_this.clinicId}, clinicNumber: ${_this.clinicNumber}, clinicNameAr: ${_this.clinicNameAr}, clinicNameEn: ${_this.clinicNameEn}, sensorNumber: ${_this.sensorNumber}, pairingCode: ${_this.pairingCode})';
}


}

/// @nodoc
abstract mixin class $SensorBridgeCopyWith<$Res>  {
  factory $SensorBridgeCopyWith(SensorBridge value, $Res Function(SensorBridge) _then) = _$SensorBridgeCopyWithImpl;
@useResult
$Res call({
 int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn, String sensorNumber, String pairingCode
});




}
/// @nodoc
class _$SensorBridgeCopyWithImpl<$Res>
    implements $SensorBridgeCopyWith<$Res> {
  _$SensorBridgeCopyWithImpl(this._self, this._then);

  final SensorBridge _self;
  final $Res Function(SensorBridge) _then;

/// Create a copy of SensorBridge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? sensorNumber = null,Object? pairingCode = null,}) {
  return _then(SensorBridge(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,sensorNumber: null == sensorNumber ? _self.sensorNumber : sensorNumber // ignore: cast_nullable_to_non_nullable
as String,pairingCode: null == pairingCode ? _self.pairingCode : pairingCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorBridge].
extension SensorBridgePatterns on SensorBridge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorBridge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorBridge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorBridge value)  $default,){
final _that = this;
switch (_that) {
case _SensorBridge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorBridge value)?  $default,){
final _that = this;
switch (_that) {
case _SensorBridge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  String sensorNumber,  String pairingCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorBridge() when $default != null:
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.sensorNumber,_that.pairingCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  String sensorNumber,  String pairingCode)  $default,) {final _that = this;
switch (_that) {
case _SensorBridge():
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.sensorNumber,_that.pairingCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  String sensorNumber,  String pairingCode)?  $default,) {final _that = this;
switch (_that) {
case _SensorBridge() when $default != null:
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.sensorNumber,_that.pairingCode);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _SensorBridge implements SensorBridge {
  const _SensorBridge({required this.clinicId, required this.clinicNumber, required this.clinicNameAr, required this.clinicNameEn, required this.sensorNumber, required this.pairingCode});
  factory _SensorBridge.fromJson(Map<String, dynamic> json) => _$SensorBridgeFromJson(json);

@override final  int clinicId;
@override final  String clinicNumber;
@override final  String clinicNameAr;
@override final  String clinicNameEn;
@override final  String sensorNumber;
@override final  String pairingCode;

/// Create a copy of SensorBridge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorBridgeCopyWith<_SensorBridge> get copyWith => __$SensorBridgeCopyWithImpl<_SensorBridge>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorBridgeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorBridge&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.clinicNumber, clinicNumber) || other.clinicNumber == clinicNumber)&&(identical(other.clinicNameAr, clinicNameAr) || other.clinicNameAr == clinicNameAr)&&(identical(other.clinicNameEn, clinicNameEn) || other.clinicNameEn == clinicNameEn)&&(identical(other.sensorNumber, sensorNumber) || other.sensorNumber == sensorNumber)&&(identical(other.pairingCode, pairingCode) || other.pairingCode == pairingCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clinicId,clinicNumber,clinicNameAr,clinicNameEn,sensorNumber,pairingCode);
}

@override
String toString() {
    return 'SensorBridge(clinicId: $clinicId, clinicNumber: $clinicNumber, clinicNameAr: $clinicNameAr, clinicNameEn: $clinicNameEn, sensorNumber: $sensorNumber, pairingCode: $pairingCode)';
}


}

/// @nodoc
abstract mixin class _$SensorBridgeCopyWith<$Res> implements $SensorBridgeCopyWith<$Res> {
  factory _$SensorBridgeCopyWith(_SensorBridge value, $Res Function(_SensorBridge) _then) = __$SensorBridgeCopyWithImpl;
@override @useResult
$Res call({
 int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn, String sensorNumber, String pairingCode
});




}
/// @nodoc
class __$SensorBridgeCopyWithImpl<$Res>
    implements _$SensorBridgeCopyWith<$Res> {
  __$SensorBridgeCopyWithImpl(this._self, this._then);

  final _SensorBridge _self;
  final $Res Function(_SensorBridge) _then;

/// Create a copy of SensorBridge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? sensorNumber = null,Object? pairingCode = null,}) {
  return _then(_SensorBridge(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,sensorNumber: null == sensorNumber ? _self.sensorNumber : sensorNumber // ignore: cast_nullable_to_non_nullable
as String,pairingCode: null == pairingCode ? _self.pairingCode : pairingCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
