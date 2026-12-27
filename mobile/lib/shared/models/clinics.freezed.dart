// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clinics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClinicWithChairs {

 int get id; String get number; String get name;@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType get type; int? get departmentId; String get building; String get floor; int? get chairsInService; int? get chairsOutOfService; List<Chair>? get chairs;
/// Create a copy of ClinicWithChairs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClinicWithChairsCopyWith<ClinicWithChairs> get copyWith => _$ClinicWithChairsCopyWithImpl<ClinicWithChairs>(this as ClinicWithChairs, _$identity);

  /// Serializes this ClinicWithChairs to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClinicWithChairs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClinicWithChairs&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.departmentId, _this.departmentId) || other.departmentId == _this.departmentId)&&(identical(other.building, _this.building) || other.building == _this.building)&&(identical(other.floor, _this.floor) || other.floor == _this.floor)&&(identical(other.chairsInService, _this.chairsInService) || other.chairsInService == _this.chairsInService)&&(identical(other.chairsOutOfService, _this.chairsOutOfService) || other.chairsOutOfService == _this.chairsOutOfService)&&const DeepCollectionEquality().equals(other.chairs, _this.chairs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClinicWithChairs;
  return Object.hash(runtimeType,_this.id,_this.number,_this.name,_this.type,_this.departmentId,_this.building,_this.floor,_this.chairsInService,_this.chairsOutOfService,const DeepCollectionEquality().hash(_this.chairs));
}

@override
String toString() {
  final _this = this as ClinicWithChairs;
  return 'ClinicWithChairs(id: ${_this.id}, number: ${_this.number}, name: ${_this.name}, type: ${_this.type}, departmentId: ${_this.departmentId}, building: ${_this.building}, floor: ${_this.floor}, chairsInService: ${_this.chairsInService}, chairsOutOfService: ${_this.chairsOutOfService}, chairs: ${_this.chairs})';
}


}

/// @nodoc
abstract mixin class $ClinicWithChairsCopyWith<$Res>  {
  factory $ClinicWithChairsCopyWith(ClinicWithChairs value, $Res Function(ClinicWithChairs) _then) = _$ClinicWithChairsCopyWithImpl;
@useResult
$Res call({
 int id, String number, String name,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType type, int? departmentId, String building, String floor, int? chairsInService, int? chairsOutOfService, List<Chair>? chairs
});




}
/// @nodoc
class _$ClinicWithChairsCopyWithImpl<$Res>
    implements $ClinicWithChairsCopyWith<$Res> {
  _$ClinicWithChairsCopyWithImpl(this._self, this._then);

  final ClinicWithChairs _self;
  final $Res Function(ClinicWithChairs) _then;

/// Create a copy of ClinicWithChairs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? name = null,Object? type = null,Object? departmentId = freezed,Object? building = null,Object? floor = null,Object? chairsInService = freezed,Object? chairsOutOfService = freezed,Object? chairs = freezed,}) {
  return _then(ClinicWithChairs(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ClinicType,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,building: null == building ? _self.building : building // ignore: cast_nullable_to_non_nullable
as String,floor: null == floor ? _self.floor : floor // ignore: cast_nullable_to_non_nullable
as String,chairsInService: freezed == chairsInService ? _self.chairsInService : chairsInService // ignore: cast_nullable_to_non_nullable
as int?,chairsOutOfService: freezed == chairsOutOfService ? _self.chairsOutOfService : chairsOutOfService // ignore: cast_nullable_to_non_nullable
as int?,chairs: freezed == chairs ? _self.chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<Chair>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClinicWithChairs].
extension ClinicWithChairsPatterns on ClinicWithChairs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClinicWithChairs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClinicWithChairs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClinicWithChairs value)  $default,){
final _that = this;
switch (_that) {
case _ClinicWithChairs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClinicWithChairs value)?  $default,){
final _that = this;
switch (_that) {
case _ClinicWithChairs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type,  int? departmentId,  String building,  String floor,  int? chairsInService,  int? chairsOutOfService,  List<Chair>? chairs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClinicWithChairs() when $default != null:
return $default(_that.id,_that.number,_that.name,_that.type,_that.departmentId,_that.building,_that.floor,_that.chairsInService,_that.chairsOutOfService,_that.chairs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type,  int? departmentId,  String building,  String floor,  int? chairsInService,  int? chairsOutOfService,  List<Chair>? chairs)  $default,) {final _that = this;
switch (_that) {
case _ClinicWithChairs():
return $default(_that.id,_that.number,_that.name,_that.type,_that.departmentId,_that.building,_that.floor,_that.chairsInService,_that.chairsOutOfService,_that.chairs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type,  int? departmentId,  String building,  String floor,  int? chairsInService,  int? chairsOutOfService,  List<Chair>? chairs)?  $default,) {final _that = this;
switch (_that) {
case _ClinicWithChairs() when $default != null:
return $default(_that.id,_that.number,_that.name,_that.type,_that.departmentId,_that.building,_that.floor,_that.chairsInService,_that.chairsOutOfService,_that.chairs);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ClinicWithChairs implements ClinicWithChairs {
  const _ClinicWithChairs({required this.id, required this.number, required this.name, @JsonKey(unknownEnumValue: ClinicType.unknown) required this.type, required this.departmentId, required this.building, required this.floor, this.chairsInService, this.chairsOutOfService,  List<Chair>? chairs}): _chairs = chairs;
  factory _ClinicWithChairs.fromJson(Map<String, dynamic> json) => _$ClinicWithChairsFromJson(json);

@override final  int id;
@override final  String number;
@override final  String name;
@override@JsonKey(unknownEnumValue: ClinicType.unknown) final  ClinicType type;
@override final  int? departmentId;
@override final  String building;
@override final  String floor;
@override final  int? chairsInService;
@override final  int? chairsOutOfService;
 final  List<Chair>? _chairs;
@override List<Chair>? get chairs {
  final value = _chairs;
  if (value == null) return null;
  if (_chairs is EqualUnmodifiableListView) return _chairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ClinicWithChairs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClinicWithChairsCopyWith<_ClinicWithChairs> get copyWith => __$ClinicWithChairsCopyWithImpl<_ClinicWithChairs>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClinicWithChairsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClinicWithChairs&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.building, building) || other.building == building)&&(identical(other.floor, floor) || other.floor == floor)&&(identical(other.chairsInService, chairsInService) || other.chairsInService == chairsInService)&&(identical(other.chairsOutOfService, chairsOutOfService) || other.chairsOutOfService == chairsOutOfService)&&const DeepCollectionEquality().equals(other.chairs, _chairs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,name,type,departmentId,building,floor,chairsInService,chairsOutOfService,const DeepCollectionEquality().hash(_chairs));
}

@override
String toString() {
    return 'ClinicWithChairs(id: $id, number: $number, name: $name, type: $type, departmentId: $departmentId, building: $building, floor: $floor, chairsInService: $chairsInService, chairsOutOfService: $chairsOutOfService, chairs: $chairs)';
}


}

/// @nodoc
abstract mixin class _$ClinicWithChairsCopyWith<$Res> implements $ClinicWithChairsCopyWith<$Res> {
  factory _$ClinicWithChairsCopyWith(_ClinicWithChairs value, $Res Function(_ClinicWithChairs) _then) = __$ClinicWithChairsCopyWithImpl;
@override @useResult
$Res call({
 int id, String number, String name,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType type, int? departmentId, String building, String floor, int? chairsInService, int? chairsOutOfService, List<Chair>? chairs
});




}
/// @nodoc
class __$ClinicWithChairsCopyWithImpl<$Res>
    implements _$ClinicWithChairsCopyWith<$Res> {
  __$ClinicWithChairsCopyWithImpl(this._self, this._then);

  final _ClinicWithChairs _self;
  final $Res Function(_ClinicWithChairs) _then;

/// Create a copy of ClinicWithChairs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? name = null,Object? type = null,Object? departmentId = freezed,Object? building = null,Object? floor = null,Object? chairsInService = freezed,Object? chairsOutOfService = freezed,Object? chairs = freezed,}) {
  return _then(_ClinicWithChairs(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ClinicType,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,building: null == building ? _self.building : building // ignore: cast_nullable_to_non_nullable
as String,floor: null == floor ? _self.floor : floor // ignore: cast_nullable_to_non_nullable
as String,chairsInService: freezed == chairsInService ? _self.chairsInService : chairsInService // ignore: cast_nullable_to_non_nullable
as int?,chairsOutOfService: freezed == chairsOutOfService ? _self.chairsOutOfService : chairsOutOfService // ignore: cast_nullable_to_non_nullable
as int?,chairs: freezed == chairs ? _self._chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<Chair>?,
  ));
}


}


/// @nodoc
mixin _$MyClinic {

 int get id; String get number; String get name;@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType get type;
/// Create a copy of MyClinic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyClinicCopyWith<MyClinic> get copyWith => _$MyClinicCopyWithImpl<MyClinic>(this as MyClinic, _$identity);

  /// Serializes this MyClinic to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyClinic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyClinic&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyClinic;
  return Object.hash(runtimeType,_this.id,_this.number,_this.name,_this.type);
}

@override
String toString() {
  final _this = this as MyClinic;
  return 'MyClinic(id: ${_this.id}, number: ${_this.number}, name: ${_this.name}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $MyClinicCopyWith<$Res>  {
  factory $MyClinicCopyWith(MyClinic value, $Res Function(MyClinic) _then) = _$MyClinicCopyWithImpl;
@useResult
$Res call({
 int id, String number, String name,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType type
});




}
/// @nodoc
class _$MyClinicCopyWithImpl<$Res>
    implements $MyClinicCopyWith<$Res> {
  _$MyClinicCopyWithImpl(this._self, this._then);

  final MyClinic _self;
  final $Res Function(MyClinic) _then;

/// Create a copy of MyClinic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? name = null,Object? type = null,}) {
  return _then(MyClinic(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ClinicType,
  ));
}

}


/// Adds pattern-matching-related methods to [MyClinic].
extension MyClinicPatterns on MyClinic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyClinic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyClinic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyClinic value)  $default,){
final _that = this;
switch (_that) {
case _MyClinic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyClinic value)?  $default,){
final _that = this;
switch (_that) {
case _MyClinic() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyClinic() when $default != null:
return $default(_that.id,_that.number,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type)  $default,) {final _that = this;
switch (_that) {
case _MyClinic():
return $default(_that.id,_that.number,_that.name,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String number,  String name, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType type)?  $default,) {final _that = this;
switch (_that) {
case _MyClinic() when $default != null:
return $default(_that.id,_that.number,_that.name,_that.type);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _MyClinic implements MyClinic {
  const _MyClinic({required this.id, required this.number, required this.name, @JsonKey(unknownEnumValue: ClinicType.unknown) required this.type});
  factory _MyClinic.fromJson(Map<String, dynamic> json) => _$MyClinicFromJson(json);

@override final  int id;
@override final  String number;
@override final  String name;
@override@JsonKey(unknownEnumValue: ClinicType.unknown) final  ClinicType type;

/// Create a copy of MyClinic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyClinicCopyWith<_MyClinic> get copyWith => __$MyClinicCopyWithImpl<_MyClinic>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyClinicToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyClinic&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,name,type);
}

@override
String toString() {
    return 'MyClinic(id: $id, number: $number, name: $name, type: $type)';
}


}

/// @nodoc
abstract mixin class _$MyClinicCopyWith<$Res> implements $MyClinicCopyWith<$Res> {
  factory _$MyClinicCopyWith(_MyClinic value, $Res Function(_MyClinic) _then) = __$MyClinicCopyWithImpl;
@override @useResult
$Res call({
 int id, String number, String name,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType type
});




}
/// @nodoc
class __$MyClinicCopyWithImpl<$Res>
    implements _$MyClinicCopyWith<$Res> {
  __$MyClinicCopyWithImpl(this._self, this._then);

  final _MyClinic _self;
  final $Res Function(_MyClinic) _then;

/// Create a copy of MyClinic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? name = null,Object? type = null,}) {
  return _then(_MyClinic(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ClinicType,
  ));
}


}


/// @nodoc
mixin _$Chair {

 int get id; int get number;@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus get status;
/// Create a copy of Chair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairCopyWith<Chair> get copyWith => _$ChairCopyWithImpl<Chair>(this as Chair, _$identity);

  /// Serializes this Chair to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Chair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Chair&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Chair;
  return Object.hash(runtimeType,_this.id,_this.number,_this.status);
}

@override
String toString() {
  final _this = this as Chair;
  return 'Chair(id: ${_this.id}, number: ${_this.number}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $ChairCopyWith<$Res>  {
  factory $ChairCopyWith(Chair value, $Res Function(Chair) _then) = _$ChairCopyWithImpl;
@useResult
$Res call({
 int id, int number,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status
});




}
/// @nodoc
class _$ChairCopyWithImpl<$Res>
    implements $ChairCopyWith<$Res> {
  _$ChairCopyWithImpl(this._self, this._then);

  final Chair _self;
  final $Res Function(Chair) _then;

/// Create a copy of Chair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,}) {
  return _then(Chair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [Chair].
extension ChairPatterns on Chair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Chair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Chair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Chair value)  $default,){
final _that = this;
switch (_that) {
case _Chair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Chair value)?  $default,){
final _that = this;
switch (_that) {
case _Chair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Chair() when $default != null:
return $default(_that.id,_that.number,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status)  $default,) {final _that = this;
switch (_that) {
case _Chair():
return $default(_that.id,_that.number,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status)?  $default,) {final _that = this;
switch (_that) {
case _Chair() when $default != null:
return $default(_that.id,_that.number,_that.status);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Chair implements Chair {
  const _Chair({required this.id, required this.number, @JsonKey(unknownEnumValue: ChairStatus.unknown) required this.status});
  factory _Chair.fromJson(Map<String, dynamic> json) => _$ChairFromJson(json);

@override final  int id;
@override final  int number;
@override@JsonKey(unknownEnumValue: ChairStatus.unknown) final  ChairStatus status;

/// Create a copy of Chair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairCopyWith<_Chair> get copyWith => __$ChairCopyWithImpl<_Chair>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Chair&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,status);
}

@override
String toString() {
    return 'Chair(id: $id, number: $number, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ChairCopyWith<$Res> implements $ChairCopyWith<$Res> {
  factory _$ChairCopyWith(_Chair value, $Res Function(_Chair) _then) = __$ChairCopyWithImpl;
@override @useResult
$Res call({
 int id, int number,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status
});




}
/// @nodoc
class __$ChairCopyWithImpl<$Res>
    implements _$ChairCopyWith<$Res> {
  __$ChairCopyWithImpl(this._self, this._then);

  final _Chair _self;
  final $Res Function(_Chair) _then;

/// Create a copy of Chair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,}) {
  return _then(_Chair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,
  ));
}


}


/// @nodoc
mixin _$ChairStatusRequest {

@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus get status; String get reason;
/// Create a copy of ChairStatusRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairStatusRequestCopyWith<ChairStatusRequest> get copyWith => _$ChairStatusRequestCopyWithImpl<ChairStatusRequest>(this as ChairStatusRequest, _$identity);

  /// Serializes this ChairStatusRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairStatusRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairStatusRequest&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairStatusRequest;
  return Object.hash(runtimeType,_this.status,_this.reason);
}

@override
String toString() {
  final _this = this as ChairStatusRequest;
  return 'ChairStatusRequest(status: ${_this.status}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ChairStatusRequestCopyWith<$Res>  {
  factory $ChairStatusRequestCopyWith(ChairStatusRequest value, $Res Function(ChairStatusRequest) _then) = _$ChairStatusRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, String reason
});




}
/// @nodoc
class _$ChairStatusRequestCopyWithImpl<$Res>
    implements $ChairStatusRequestCopyWith<$Res> {
  _$ChairStatusRequestCopyWithImpl(this._self, this._then);

  final ChairStatusRequest _self;
  final $Res Function(ChairStatusRequest) _then;

/// Create a copy of ChairStatusRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? reason = null,}) {
  return _then(ChairStatusRequest(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairStatusRequest].
extension ChairStatusRequestPatterns on ChairStatusRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairStatusRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairStatusRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairStatusRequest value)  $default,){
final _that = this;
switch (_that) {
case _ChairStatusRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairStatusRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ChairStatusRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairStatusRequest() when $default != null:
return $default(_that.status,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String reason)  $default,) {final _that = this;
switch (_that) {
case _ChairStatusRequest():
return $default(_that.status,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _ChairStatusRequest() when $default != null:
return $default(_that.status,_that.reason);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _ChairStatusRequest implements ChairStatusRequest {
  const _ChairStatusRequest({@JsonKey(unknownEnumValue: ChairStatus.unknown) required this.status, required this.reason});
  factory _ChairStatusRequest.fromJson(Map<String, dynamic> json) => _$ChairStatusRequestFromJson(json);

@override@JsonKey(unknownEnumValue: ChairStatus.unknown) final  ChairStatus status;
@override final  String reason;

/// Create a copy of ChairStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairStatusRequestCopyWith<_ChairStatusRequest> get copyWith => __$ChairStatusRequestCopyWithImpl<_ChairStatusRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairStatusRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairStatusRequest&&(identical(other.status, status) || other.status == status)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,reason);
}

@override
String toString() {
    return 'ChairStatusRequest(status: $status, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ChairStatusRequestCopyWith<$Res> implements $ChairStatusRequestCopyWith<$Res> {
  factory _$ChairStatusRequestCopyWith(_ChairStatusRequest value, $Res Function(_ChairStatusRequest) _then) = __$ChairStatusRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, String reason
});




}
/// @nodoc
class __$ChairStatusRequestCopyWithImpl<$Res>
    implements _$ChairStatusRequestCopyWith<$Res> {
  __$ChairStatusRequestCopyWithImpl(this._self, this._then);

  final _ChairStatusRequest _self;
  final $Res Function(_ChairStatusRequest) _then;

/// Create a copy of ChairStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? reason = null,}) {
  return _then(_ChairStatusRequest(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ChairStatusResult {

 int get id; int get clinicId; int get number; String get displayName;@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus get status; String get statusReason; DateTime? get statusSince;
/// Create a copy of ChairStatusResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairStatusResultCopyWith<ChairStatusResult> get copyWith => _$ChairStatusResultCopyWithImpl<ChairStatusResult>(this as ChairStatusResult, _$identity);

  /// Serializes this ChairStatusResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairStatusResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairStatusResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusReason, _this.statusReason) || other.statusReason == _this.statusReason)&&(identical(other.statusSince, _this.statusSince) || other.statusSince == _this.statusSince));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairStatusResult;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.number,_this.displayName,_this.status,_this.statusReason,_this.statusSince);
}

@override
String toString() {
  final _this = this as ChairStatusResult;
  return 'ChairStatusResult(id: ${_this.id}, clinicId: ${_this.clinicId}, number: ${_this.number}, displayName: ${_this.displayName}, status: ${_this.status}, statusReason: ${_this.statusReason}, statusSince: ${_this.statusSince})';
}


}

/// @nodoc
abstract mixin class $ChairStatusResultCopyWith<$Res>  {
  factory $ChairStatusResultCopyWith(ChairStatusResult value, $Res Function(ChairStatusResult) _then) = _$ChairStatusResultCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId, int number, String displayName,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, String statusReason, DateTime? statusSince
});




}
/// @nodoc
class _$ChairStatusResultCopyWithImpl<$Res>
    implements $ChairStatusResultCopyWith<$Res> {
  _$ChairStatusResultCopyWithImpl(this._self, this._then);

  final ChairStatusResult _self;
  final $Res Function(ChairStatusResult) _then;

/// Create a copy of ChairStatusResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? number = null,Object? displayName = null,Object? status = null,Object? statusReason = null,Object? statusSince = freezed,}) {
  return _then(ChairStatusResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,statusReason: null == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String,statusSince: freezed == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairStatusResult].
extension ChairStatusResultPatterns on ChairStatusResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairStatusResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairStatusResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairStatusResult value)  $default,){
final _that = this;
switch (_that) {
case _ChairStatusResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairStatusResult value)?  $default,){
final _that = this;
switch (_that) {
case _ChairStatusResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId,  int number,  String displayName, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String statusReason,  DateTime? statusSince)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairStatusResult() when $default != null:
return $default(_that.id,_that.clinicId,_that.number,_that.displayName,_that.status,_that.statusReason,_that.statusSince);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId,  int number,  String displayName, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String statusReason,  DateTime? statusSince)  $default,) {final _that = this;
switch (_that) {
case _ChairStatusResult():
return $default(_that.id,_that.clinicId,_that.number,_that.displayName,_that.status,_that.statusReason,_that.statusSince);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId,  int number,  String displayName, @JsonKey(unknownEnumValue: ChairStatus.unknown)  ChairStatus status,  String statusReason,  DateTime? statusSince)?  $default,) {final _that = this;
switch (_that) {
case _ChairStatusResult() when $default != null:
return $default(_that.id,_that.clinicId,_that.number,_that.displayName,_that.status,_that.statusReason,_that.statusSince);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ChairStatusResult implements ChairStatusResult {
  const _ChairStatusResult({required this.id, required this.clinicId, required this.number, required this.displayName, @JsonKey(unknownEnumValue: ChairStatus.unknown) required this.status, required this.statusReason, required this.statusSince});
  factory _ChairStatusResult.fromJson(Map<String, dynamic> json) => _$ChairStatusResultFromJson(json);

@override final  int id;
@override final  int clinicId;
@override final  int number;
@override final  String displayName;
@override@JsonKey(unknownEnumValue: ChairStatus.unknown) final  ChairStatus status;
@override final  String statusReason;
@override final  DateTime? statusSince;

/// Create a copy of ChairStatusResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairStatusResultCopyWith<_ChairStatusResult> get copyWith => __$ChairStatusResultCopyWithImpl<_ChairStatusResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairStatusResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairStatusResult&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.number, number) || other.number == number)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.statusSince, statusSince) || other.statusSince == statusSince));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,number,displayName,status,statusReason,statusSince);
}

@override
String toString() {
    return 'ChairStatusResult(id: $id, clinicId: $clinicId, number: $number, displayName: $displayName, status: $status, statusReason: $statusReason, statusSince: $statusSince)';
}


}

/// @nodoc
abstract mixin class _$ChairStatusResultCopyWith<$Res> implements $ChairStatusResultCopyWith<$Res> {
  factory _$ChairStatusResultCopyWith(_ChairStatusResult value, $Res Function(_ChairStatusResult) _then) = __$ChairStatusResultCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId, int number, String displayName,@JsonKey(unknownEnumValue: ChairStatus.unknown) ChairStatus status, String statusReason, DateTime? statusSince
});




}
/// @nodoc
class __$ChairStatusResultCopyWithImpl<$Res>
    implements _$ChairStatusResultCopyWith<$Res> {
  __$ChairStatusResultCopyWithImpl(this._self, this._then);

  final _ChairStatusResult _self;
  final $Res Function(_ChairStatusResult) _then;

/// Create a copy of ChairStatusResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? number = null,Object? displayName = null,Object? status = null,Object? statusReason = null,Object? statusSince = freezed,}) {
  return _then(_ChairStatusResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChairStatus,statusReason: null == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String,statusSince: freezed == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
