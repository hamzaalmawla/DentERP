// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patients.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PatientRow {

 int get id; String get fileNo; String get fullName;@JsonKey(unknownEnumValue: Sex.unknown) Sex get sex;@DateOnlyConverter() DateTime? get dateOfBirth; String? get nationalId; String get phone; String get job; String get address; DateTime get registeredAt; List<MedicalAlert> get alerts;
/// Create a copy of PatientRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientRowCopyWith<PatientRow> get copyWith => _$PatientRowCopyWithImpl<PatientRow>(this as PatientRow, _$identity);

  /// Serializes this PatientRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fileNo, _this.fileNo) || other.fileNo == _this.fileNo)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.nationalId, _this.nationalId) || other.nationalId == _this.nationalId)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.registeredAt, _this.registeredAt) || other.registeredAt == _this.registeredAt)&&const DeepCollectionEquality().equals(other.alerts, _this.alerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientRow;
  return Object.hash(runtimeType,_this.id,_this.fileNo,_this.fullName,_this.sex,_this.dateOfBirth,_this.nationalId,_this.phone,_this.job,_this.address,_this.registeredAt,const DeepCollectionEquality().hash(_this.alerts));
}

@override
String toString() {
  final _this = this as PatientRow;
  return 'PatientRow(id: ${_this.id}, fileNo: ${_this.fileNo}, fullName: ${_this.fullName}, sex: ${_this.sex}, dateOfBirth: ${_this.dateOfBirth}, nationalId: ${_this.nationalId}, phone: ${_this.phone}, job: ${_this.job}, address: ${_this.address}, registeredAt: ${_this.registeredAt}, alerts: ${_this.alerts})';
}


}

/// @nodoc
abstract mixin class $PatientRowCopyWith<$Res>  {
  factory $PatientRowCopyWith(PatientRow value, $Res Function(PatientRow) _then) = _$PatientRowCopyWithImpl;
@useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth, String? nationalId, String phone, String job, String address, DateTime registeredAt, List<MedicalAlert> alerts
});




}
/// @nodoc
class _$PatientRowCopyWithImpl<$Res>
    implements $PatientRowCopyWith<$Res> {
  _$PatientRowCopyWithImpl(this._self, this._then);

  final PatientRow _self;
  final $Res Function(PatientRow) _then;

/// Create a copy of PatientRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,Object? nationalId = freezed,Object? phone = null,Object? job = null,Object? address = null,Object? registeredAt = null,Object? alerts = null,}) {
  return _then(PatientRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,nationalId: freezed == nationalId ? _self.nationalId : nationalId // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,alerts: null == alerts ? _self.alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<MedicalAlert>,
  ));
}

}


/// Adds pattern-matching-related methods to [PatientRow].
extension PatientRowPatterns on PatientRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientRow value)  $default,){
final _that = this;
switch (_that) {
case _PatientRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientRow value)?  $default,){
final _that = this;
switch (_that) {
case _PatientRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt,  List<MedicalAlert> alerts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientRow() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt,_that.alerts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt,  List<MedicalAlert> alerts)  $default,) {final _that = this;
switch (_that) {
case _PatientRow():
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt,_that.alerts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt,  List<MedicalAlert> alerts)?  $default,) {final _that = this;
switch (_that) {
case _PatientRow() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt,_that.alerts);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PatientRow implements PatientRow {
  const _PatientRow({required this.id, required this.fileNo, required this.fullName, @JsonKey(unknownEnumValue: Sex.unknown) required this.sex, @DateOnlyConverter() required this.dateOfBirth, required this.nationalId, required this.phone, required this.job, required this.address, required this.registeredAt, required  List<MedicalAlert> alerts}): _alerts = alerts;
  factory _PatientRow.fromJson(Map<String, dynamic> json) => _$PatientRowFromJson(json);

@override final  int id;
@override final  String fileNo;
@override final  String fullName;
@override@JsonKey(unknownEnumValue: Sex.unknown) final  Sex sex;
@override@DateOnlyConverter() final  DateTime? dateOfBirth;
@override final  String? nationalId;
@override final  String phone;
@override final  String job;
@override final  String address;
@override final  DateTime registeredAt;
 final  List<MedicalAlert> _alerts;
@override List<MedicalAlert> get alerts {
  if (_alerts is EqualUnmodifiableListView) return _alerts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alerts);
}


/// Create a copy of PatientRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientRowCopyWith<_PatientRow> get copyWith => __$PatientRowCopyWithImpl<_PatientRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientRow&&(identical(other.id, id) || other.id == id)&&(identical(other.fileNo, fileNo) || other.fileNo == fileNo)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.nationalId, nationalId) || other.nationalId == nationalId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.job, job) || other.job == job)&&(identical(other.address, address) || other.address == address)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt)&&const DeepCollectionEquality().equals(other.alerts, _alerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fileNo,fullName,sex,dateOfBirth,nationalId,phone,job,address,registeredAt,const DeepCollectionEquality().hash(_alerts));
}

@override
String toString() {
    return 'PatientRow(id: $id, fileNo: $fileNo, fullName: $fullName, sex: $sex, dateOfBirth: $dateOfBirth, nationalId: $nationalId, phone: $phone, job: $job, address: $address, registeredAt: $registeredAt, alerts: $alerts)';
}


}

/// @nodoc
abstract mixin class _$PatientRowCopyWith<$Res> implements $PatientRowCopyWith<$Res> {
  factory _$PatientRowCopyWith(_PatientRow value, $Res Function(_PatientRow) _then) = __$PatientRowCopyWithImpl;
@override @useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth, String? nationalId, String phone, String job, String address, DateTime registeredAt, List<MedicalAlert> alerts
});




}
/// @nodoc
class __$PatientRowCopyWithImpl<$Res>
    implements _$PatientRowCopyWith<$Res> {
  __$PatientRowCopyWithImpl(this._self, this._then);

  final _PatientRow _self;
  final $Res Function(_PatientRow) _then;

/// Create a copy of PatientRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,Object? nationalId = freezed,Object? phone = null,Object? job = null,Object? address = null,Object? registeredAt = null,Object? alerts = null,}) {
  return _then(_PatientRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,nationalId: freezed == nationalId ? _self.nationalId : nationalId // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,alerts: null == alerts ? _self._alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<MedicalAlert>,
  ));
}


}


/// @nodoc
mixin _$Patient {

 int get id; String get fileNo; String get fullName;@JsonKey(unknownEnumValue: Sex.unknown) Sex get sex;@DateOnlyConverter() DateTime? get dateOfBirth; String? get nationalId; String get phone; String get job; String get address; DateTime get registeredAt;
/// Create a copy of Patient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientCopyWith<Patient> get copyWith => _$PatientCopyWithImpl<Patient>(this as Patient, _$identity);

  /// Serializes this Patient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Patient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Patient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fileNo, _this.fileNo) || other.fileNo == _this.fileNo)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.nationalId, _this.nationalId) || other.nationalId == _this.nationalId)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.registeredAt, _this.registeredAt) || other.registeredAt == _this.registeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Patient;
  return Object.hash(runtimeType,_this.id,_this.fileNo,_this.fullName,_this.sex,_this.dateOfBirth,_this.nationalId,_this.phone,_this.job,_this.address,_this.registeredAt);
}

@override
String toString() {
  final _this = this as Patient;
  return 'Patient(id: ${_this.id}, fileNo: ${_this.fileNo}, fullName: ${_this.fullName}, sex: ${_this.sex}, dateOfBirth: ${_this.dateOfBirth}, nationalId: ${_this.nationalId}, phone: ${_this.phone}, job: ${_this.job}, address: ${_this.address}, registeredAt: ${_this.registeredAt})';
}


}

/// @nodoc
abstract mixin class $PatientCopyWith<$Res>  {
  factory $PatientCopyWith(Patient value, $Res Function(Patient) _then) = _$PatientCopyWithImpl;
@useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth, String? nationalId, String phone, String job, String address, DateTime registeredAt
});




}
/// @nodoc
class _$PatientCopyWithImpl<$Res>
    implements $PatientCopyWith<$Res> {
  _$PatientCopyWithImpl(this._self, this._then);

  final Patient _self;
  final $Res Function(Patient) _then;

/// Create a copy of Patient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,Object? nationalId = freezed,Object? phone = null,Object? job = null,Object? address = null,Object? registeredAt = null,}) {
  return _then(Patient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,nationalId: freezed == nationalId ? _self.nationalId : nationalId // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Patient].
extension PatientPatterns on Patient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Patient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Patient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Patient value)  $default,){
final _that = this;
switch (_that) {
case _Patient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Patient value)?  $default,){
final _that = this;
switch (_that) {
case _Patient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Patient() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt)  $default,) {final _that = this;
switch (_that) {
case _Patient():
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth,  String? nationalId,  String phone,  String job,  String address,  DateTime registeredAt)?  $default,) {final _that = this;
switch (_that) {
case _Patient() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth,_that.nationalId,_that.phone,_that.job,_that.address,_that.registeredAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Patient implements Patient {
  const _Patient({required this.id, required this.fileNo, required this.fullName, @JsonKey(unknownEnumValue: Sex.unknown) required this.sex, @DateOnlyConverter() required this.dateOfBirth, required this.nationalId, required this.phone, required this.job, required this.address, required this.registeredAt});
  factory _Patient.fromJson(Map<String, dynamic> json) => _$PatientFromJson(json);

@override final  int id;
@override final  String fileNo;
@override final  String fullName;
@override@JsonKey(unknownEnumValue: Sex.unknown) final  Sex sex;
@override@DateOnlyConverter() final  DateTime? dateOfBirth;
@override final  String? nationalId;
@override final  String phone;
@override final  String job;
@override final  String address;
@override final  DateTime registeredAt;

/// Create a copy of Patient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientCopyWith<_Patient> get copyWith => __$PatientCopyWithImpl<_Patient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Patient&&(identical(other.id, id) || other.id == id)&&(identical(other.fileNo, fileNo) || other.fileNo == fileNo)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.nationalId, nationalId) || other.nationalId == nationalId)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.job, job) || other.job == job)&&(identical(other.address, address) || other.address == address)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fileNo,fullName,sex,dateOfBirth,nationalId,phone,job,address,registeredAt);
}

@override
String toString() {
    return 'Patient(id: $id, fileNo: $fileNo, fullName: $fullName, sex: $sex, dateOfBirth: $dateOfBirth, nationalId: $nationalId, phone: $phone, job: $job, address: $address, registeredAt: $registeredAt)';
}


}

/// @nodoc
abstract mixin class _$PatientCopyWith<$Res> implements $PatientCopyWith<$Res> {
  factory _$PatientCopyWith(_Patient value, $Res Function(_Patient) _then) = __$PatientCopyWithImpl;
@override @useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth, String? nationalId, String phone, String job, String address, DateTime registeredAt
});




}
/// @nodoc
class __$PatientCopyWithImpl<$Res>
    implements _$PatientCopyWith<$Res> {
  __$PatientCopyWithImpl(this._self, this._then);

  final _Patient _self;
  final $Res Function(_Patient) _then;

/// Create a copy of Patient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,Object? nationalId = freezed,Object? phone = null,Object? job = null,Object? address = null,Object? registeredAt = null,}) {
  return _then(_Patient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,nationalId: freezed == nationalId ? _self.nationalId : nationalId // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PatientSummary {

 int get id; String get fileNo; String get fullName;@JsonKey(unknownEnumValue: Sex.unknown) Sex get sex;@DateOnlyConverter() DateTime? get dateOfBirth;
/// Create a copy of PatientSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientSummaryCopyWith<PatientSummary> get copyWith => _$PatientSummaryCopyWithImpl<PatientSummary>(this as PatientSummary, _$identity);

  /// Serializes this PatientSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fileNo, _this.fileNo) || other.fileNo == _this.fileNo)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientSummary;
  return Object.hash(runtimeType,_this.id,_this.fileNo,_this.fullName,_this.sex,_this.dateOfBirth);
}

@override
String toString() {
  final _this = this as PatientSummary;
  return 'PatientSummary(id: ${_this.id}, fileNo: ${_this.fileNo}, fullName: ${_this.fullName}, sex: ${_this.sex}, dateOfBirth: ${_this.dateOfBirth})';
}


}

/// @nodoc
abstract mixin class $PatientSummaryCopyWith<$Res>  {
  factory $PatientSummaryCopyWith(PatientSummary value, $Res Function(PatientSummary) _then) = _$PatientSummaryCopyWithImpl;
@useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth
});




}
/// @nodoc
class _$PatientSummaryCopyWithImpl<$Res>
    implements $PatientSummaryCopyWith<$Res> {
  _$PatientSummaryCopyWithImpl(this._self, this._then);

  final PatientSummary _self;
  final $Res Function(PatientSummary) _then;

/// Create a copy of PatientSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,}) {
  return _then(PatientSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PatientSummary].
extension PatientSummaryPatterns on PatientSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientSummary value)  $default,){
final _that = this;
switch (_that) {
case _PatientSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PatientSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientSummary() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth)  $default,) {final _that = this;
switch (_that) {
case _PatientSummary():
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String fileNo,  String fullName, @JsonKey(unknownEnumValue: Sex.unknown)  Sex sex, @DateOnlyConverter()  DateTime? dateOfBirth)?  $default,) {final _that = this;
switch (_that) {
case _PatientSummary() when $default != null:
return $default(_that.id,_that.fileNo,_that.fullName,_that.sex,_that.dateOfBirth);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PatientSummary implements PatientSummary {
  const _PatientSummary({required this.id, required this.fileNo, required this.fullName, @JsonKey(unknownEnumValue: Sex.unknown) required this.sex, @DateOnlyConverter() required this.dateOfBirth});
  factory _PatientSummary.fromJson(Map<String, dynamic> json) => _$PatientSummaryFromJson(json);

@override final  int id;
@override final  String fileNo;
@override final  String fullName;
@override@JsonKey(unknownEnumValue: Sex.unknown) final  Sex sex;
@override@DateOnlyConverter() final  DateTime? dateOfBirth;

/// Create a copy of PatientSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientSummaryCopyWith<_PatientSummary> get copyWith => __$PatientSummaryCopyWithImpl<_PatientSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.fileNo, fileNo) || other.fileNo == fileNo)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fileNo,fullName,sex,dateOfBirth);
}

@override
String toString() {
    return 'PatientSummary(id: $id, fileNo: $fileNo, fullName: $fullName, sex: $sex, dateOfBirth: $dateOfBirth)';
}


}

/// @nodoc
abstract mixin class _$PatientSummaryCopyWith<$Res> implements $PatientSummaryCopyWith<$Res> {
  factory _$PatientSummaryCopyWith(_PatientSummary value, $Res Function(_PatientSummary) _then) = __$PatientSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, String fileNo, String fullName,@JsonKey(unknownEnumValue: Sex.unknown) Sex sex,@DateOnlyConverter() DateTime? dateOfBirth
});




}
/// @nodoc
class __$PatientSummaryCopyWithImpl<$Res>
    implements _$PatientSummaryCopyWith<$Res> {
  __$PatientSummaryCopyWithImpl(this._self, this._then);

  final _PatientSummary _self;
  final $Res Function(_PatientSummary) _then;

/// Create a copy of PatientSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fileNo = null,Object? fullName = null,Object? sex = null,Object? dateOfBirth = freezed,}) {
  return _then(_PatientSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fileNo: null == fileNo ? _self.fileNo : fileNo // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PatientRecord {

 List<MedicalAlert> get alerts; Patient get patient; List<Assignment> get assignments;
/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientRecordCopyWith<PatientRecord> get copyWith => _$PatientRecordCopyWithImpl<PatientRecord>(this as PatientRecord, _$identity);

  /// Serializes this PatientRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientRecord&&const DeepCollectionEquality().equals(other.alerts, _this.alerts)&&(identical(other.patient, _this.patient) || other.patient == _this.patient)&&const DeepCollectionEquality().equals(other.assignments, _this.assignments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientRecord;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.alerts),_this.patient,const DeepCollectionEquality().hash(_this.assignments));
}

@override
String toString() {
  final _this = this as PatientRecord;
  return 'PatientRecord(alerts: ${_this.alerts}, patient: ${_this.patient}, assignments: ${_this.assignments})';
}


}

/// @nodoc
abstract mixin class $PatientRecordCopyWith<$Res>  {
  factory $PatientRecordCopyWith(PatientRecord value, $Res Function(PatientRecord) _then) = _$PatientRecordCopyWithImpl;
@useResult
$Res call({
 List<MedicalAlert> alerts, Patient patient, List<Assignment> assignments
});


$PatientCopyWith<$Res> get patient;

}
/// @nodoc
class _$PatientRecordCopyWithImpl<$Res>
    implements $PatientRecordCopyWith<$Res> {
  _$PatientRecordCopyWithImpl(this._self, this._then);

  final PatientRecord _self;
  final $Res Function(PatientRecord) _then;

/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alerts = null,Object? patient = null,Object? assignments = null,}) {
  return _then(PatientRecord(
alerts: null == alerts ? _self.alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<MedicalAlert>,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as Patient,assignments: null == assignments ? _self.assignments : assignments // ignore: cast_nullable_to_non_nullable
as List<Assignment>,
  ));
}
/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientCopyWith<$Res> get patient {
  
  return $PatientCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}
}


/// Adds pattern-matching-related methods to [PatientRecord].
extension PatientRecordPatterns on PatientRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientRecord value)  $default,){
final _that = this;
switch (_that) {
case _PatientRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientRecord value)?  $default,){
final _that = this;
switch (_that) {
case _PatientRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MedicalAlert> alerts,  Patient patient,  List<Assignment> assignments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientRecord() when $default != null:
return $default(_that.alerts,_that.patient,_that.assignments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MedicalAlert> alerts,  Patient patient,  List<Assignment> assignments)  $default,) {final _that = this;
switch (_that) {
case _PatientRecord():
return $default(_that.alerts,_that.patient,_that.assignments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MedicalAlert> alerts,  Patient patient,  List<Assignment> assignments)?  $default,) {final _that = this;
switch (_that) {
case _PatientRecord() when $default != null:
return $default(_that.alerts,_that.patient,_that.assignments);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PatientRecord implements PatientRecord {
  const _PatientRecord({required  List<MedicalAlert> alerts, required this.patient, required  List<Assignment> assignments}): _alerts = alerts,_assignments = assignments;
  factory _PatientRecord.fromJson(Map<String, dynamic> json) => _$PatientRecordFromJson(json);

 final  List<MedicalAlert> _alerts;
@override List<MedicalAlert> get alerts {
  if (_alerts is EqualUnmodifiableListView) return _alerts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alerts);
}

@override final  Patient patient;
 final  List<Assignment> _assignments;
@override List<Assignment> get assignments {
  if (_assignments is EqualUnmodifiableListView) return _assignments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assignments);
}


/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientRecordCopyWith<_PatientRecord> get copyWith => __$PatientRecordCopyWithImpl<_PatientRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientRecord&&const DeepCollectionEquality().equals(other.alerts, _alerts)&&(identical(other.patient, patient) || other.patient == patient)&&const DeepCollectionEquality().equals(other.assignments, _assignments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_alerts),patient,const DeepCollectionEquality().hash(_assignments));
}

@override
String toString() {
    return 'PatientRecord(alerts: $alerts, patient: $patient, assignments: $assignments)';
}


}

/// @nodoc
abstract mixin class _$PatientRecordCopyWith<$Res> implements $PatientRecordCopyWith<$Res> {
  factory _$PatientRecordCopyWith(_PatientRecord value, $Res Function(_PatientRecord) _then) = __$PatientRecordCopyWithImpl;
@override @useResult
$Res call({
 List<MedicalAlert> alerts, Patient patient, List<Assignment> assignments
});


@override $PatientCopyWith<$Res> get patient;

}
/// @nodoc
class __$PatientRecordCopyWithImpl<$Res>
    implements _$PatientRecordCopyWith<$Res> {
  __$PatientRecordCopyWithImpl(this._self, this._then);

  final _PatientRecord _self;
  final $Res Function(_PatientRecord) _then;

/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alerts = null,Object? patient = null,Object? assignments = null,}) {
  return _then(_PatientRecord(
alerts: null == alerts ? _self._alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<MedicalAlert>,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as Patient,assignments: null == assignments ? _self._assignments : assignments // ignore: cast_nullable_to_non_nullable
as List<Assignment>,
  ));
}

/// Create a copy of PatientRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientCopyWith<$Res> get patient {
  
  return $PatientCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}
}


/// @nodoc
mixin _$MedicalAlert {

 int get itemId; String get question; String get details;
/// Create a copy of MedicalAlert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicalAlertCopyWith<MedicalAlert> get copyWith => _$MedicalAlertCopyWithImpl<MedicalAlert>(this as MedicalAlert, _$identity);

  /// Serializes this MedicalAlert to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MedicalAlert;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicalAlert&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.details, _this.details) || other.details == _this.details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MedicalAlert;
  return Object.hash(runtimeType,_this.itemId,_this.question,_this.details);
}

@override
String toString() {
  final _this = this as MedicalAlert;
  return 'MedicalAlert(itemId: ${_this.itemId}, question: ${_this.question}, details: ${_this.details})';
}


}

/// @nodoc
abstract mixin class $MedicalAlertCopyWith<$Res>  {
  factory $MedicalAlertCopyWith(MedicalAlert value, $Res Function(MedicalAlert) _then) = _$MedicalAlertCopyWithImpl;
@useResult
$Res call({
 int itemId, String question, String details
});




}
/// @nodoc
class _$MedicalAlertCopyWithImpl<$Res>
    implements $MedicalAlertCopyWith<$Res> {
  _$MedicalAlertCopyWithImpl(this._self, this._then);

  final MedicalAlert _self;
  final $Res Function(MedicalAlert) _then;

/// Create a copy of MedicalAlert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? question = null,Object? details = null,}) {
  return _then(MedicalAlert(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicalAlert].
extension MedicalAlertPatterns on MedicalAlert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicalAlert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicalAlert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicalAlert value)  $default,){
final _that = this;
switch (_that) {
case _MedicalAlert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicalAlert value)?  $default,){
final _that = this;
switch (_that) {
case _MedicalAlert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itemId,  String question,  String details)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicalAlert() when $default != null:
return $default(_that.itemId,_that.question,_that.details);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itemId,  String question,  String details)  $default,) {final _that = this;
switch (_that) {
case _MedicalAlert():
return $default(_that.itemId,_that.question,_that.details);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itemId,  String question,  String details)?  $default,) {final _that = this;
switch (_that) {
case _MedicalAlert() when $default != null:
return $default(_that.itemId,_that.question,_that.details);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _MedicalAlert implements MedicalAlert {
  const _MedicalAlert({required this.itemId, required this.question, required this.details});
  factory _MedicalAlert.fromJson(Map<String, dynamic> json) => _$MedicalAlertFromJson(json);

@override final  int itemId;
@override final  String question;
@override final  String details;

/// Create a copy of MedicalAlert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicalAlertCopyWith<_MedicalAlert> get copyWith => __$MedicalAlertCopyWithImpl<_MedicalAlert>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicalAlertToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicalAlert&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.question, question) || other.question == question)&&(identical(other.details, details) || other.details == details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itemId,question,details);
}

@override
String toString() {
    return 'MedicalAlert(itemId: $itemId, question: $question, details: $details)';
}


}

/// @nodoc
abstract mixin class _$MedicalAlertCopyWith<$Res> implements $MedicalAlertCopyWith<$Res> {
  factory _$MedicalAlertCopyWith(_MedicalAlert value, $Res Function(_MedicalAlert) _then) = __$MedicalAlertCopyWithImpl;
@override @useResult
$Res call({
 int itemId, String question, String details
});




}
/// @nodoc
class __$MedicalAlertCopyWithImpl<$Res>
    implements _$MedicalAlertCopyWith<$Res> {
  __$MedicalAlertCopyWithImpl(this._self, this._then);

  final _MedicalAlert _self;
  final $Res Function(_MedicalAlert) _then;

/// Create a copy of MedicalAlert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? question = null,Object? details = null,}) {
  return _then(_MedicalAlert(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Assignment {

 int get id; int get studentId; String get studentNameAr; String get studentNameEn;@JsonKey(unknownEnumValue: AssignmentPurpose.unknown) AssignmentPurpose get purpose; int? get caseId; DateTime get startedAt;
/// Create a copy of Assignment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignmentCopyWith<Assignment> get copyWith => _$AssignmentCopyWithImpl<Assignment>(this as Assignment, _$identity);

  /// Serializes this Assignment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Assignment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Assignment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentNameAr, _this.studentNameAr) || other.studentNameAr == _this.studentNameAr)&&(identical(other.studentNameEn, _this.studentNameEn) || other.studentNameEn == _this.studentNameEn)&&(identical(other.purpose, _this.purpose) || other.purpose == _this.purpose)&&(identical(other.caseId, _this.caseId) || other.caseId == _this.caseId)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Assignment;
  return Object.hash(runtimeType,_this.id,_this.studentId,_this.studentNameAr,_this.studentNameEn,_this.purpose,_this.caseId,_this.startedAt);
}

@override
String toString() {
  final _this = this as Assignment;
  return 'Assignment(id: ${_this.id}, studentId: ${_this.studentId}, studentNameAr: ${_this.studentNameAr}, studentNameEn: ${_this.studentNameEn}, purpose: ${_this.purpose}, caseId: ${_this.caseId}, startedAt: ${_this.startedAt})';
}


}

/// @nodoc
abstract mixin class $AssignmentCopyWith<$Res>  {
  factory $AssignmentCopyWith(Assignment value, $Res Function(Assignment) _then) = _$AssignmentCopyWithImpl;
@useResult
$Res call({
 int id, int studentId, String studentNameAr, String studentNameEn,@JsonKey(unknownEnumValue: AssignmentPurpose.unknown) AssignmentPurpose purpose, int? caseId, DateTime startedAt
});




}
/// @nodoc
class _$AssignmentCopyWithImpl<$Res>
    implements $AssignmentCopyWith<$Res> {
  _$AssignmentCopyWithImpl(this._self, this._then);

  final Assignment _self;
  final $Res Function(Assignment) _then;

/// Create a copy of Assignment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = null,Object? studentNameAr = null,Object? studentNameEn = null,Object? purpose = null,Object? caseId = freezed,Object? startedAt = null,}) {
  return _then(Assignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as AssignmentPurpose,caseId: freezed == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int?,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Assignment].
extension AssignmentPatterns on Assignment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Assignment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Assignment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Assignment value)  $default,){
final _that = this;
switch (_that) {
case _Assignment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Assignment value)?  $default,){
final _that = this;
switch (_that) {
case _Assignment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int studentId,  String studentNameAr,  String studentNameEn, @JsonKey(unknownEnumValue: AssignmentPurpose.unknown)  AssignmentPurpose purpose,  int? caseId,  DateTime startedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Assignment() when $default != null:
return $default(_that.id,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.purpose,_that.caseId,_that.startedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int studentId,  String studentNameAr,  String studentNameEn, @JsonKey(unknownEnumValue: AssignmentPurpose.unknown)  AssignmentPurpose purpose,  int? caseId,  DateTime startedAt)  $default,) {final _that = this;
switch (_that) {
case _Assignment():
return $default(_that.id,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.purpose,_that.caseId,_that.startedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int studentId,  String studentNameAr,  String studentNameEn, @JsonKey(unknownEnumValue: AssignmentPurpose.unknown)  AssignmentPurpose purpose,  int? caseId,  DateTime startedAt)?  $default,) {final _that = this;
switch (_that) {
case _Assignment() when $default != null:
return $default(_that.id,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.purpose,_that.caseId,_that.startedAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Assignment implements Assignment {
  const _Assignment({required this.id, required this.studentId, required this.studentNameAr, required this.studentNameEn, @JsonKey(unknownEnumValue: AssignmentPurpose.unknown) required this.purpose, required this.caseId, required this.startedAt});
  factory _Assignment.fromJson(Map<String, dynamic> json) => _$AssignmentFromJson(json);

@override final  int id;
@override final  int studentId;
@override final  String studentNameAr;
@override final  String studentNameEn;
@override@JsonKey(unknownEnumValue: AssignmentPurpose.unknown) final  AssignmentPurpose purpose;
@override final  int? caseId;
@override final  DateTime startedAt;

/// Create a copy of Assignment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignmentCopyWith<_Assignment> get copyWith => __$AssignmentCopyWithImpl<_Assignment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Assignment&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentNameAr, studentNameAr) || other.studentNameAr == studentNameAr)&&(identical(other.studentNameEn, studentNameEn) || other.studentNameEn == studentNameEn)&&(identical(other.purpose, purpose) || other.purpose == purpose)&&(identical(other.caseId, caseId) || other.caseId == caseId)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,studentId,studentNameAr,studentNameEn,purpose,caseId,startedAt);
}

@override
String toString() {
    return 'Assignment(id: $id, studentId: $studentId, studentNameAr: $studentNameAr, studentNameEn: $studentNameEn, purpose: $purpose, caseId: $caseId, startedAt: $startedAt)';
}


}

/// @nodoc
abstract mixin class _$AssignmentCopyWith<$Res> implements $AssignmentCopyWith<$Res> {
  factory _$AssignmentCopyWith(_Assignment value, $Res Function(_Assignment) _then) = __$AssignmentCopyWithImpl;
@override @useResult
$Res call({
 int id, int studentId, String studentNameAr, String studentNameEn,@JsonKey(unknownEnumValue: AssignmentPurpose.unknown) AssignmentPurpose purpose, int? caseId, DateTime startedAt
});




}
/// @nodoc
class __$AssignmentCopyWithImpl<$Res>
    implements _$AssignmentCopyWith<$Res> {
  __$AssignmentCopyWithImpl(this._self, this._then);

  final _Assignment _self;
  final $Res Function(_Assignment) _then;

/// Create a copy of Assignment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = null,Object? studentNameAr = null,Object? studentNameEn = null,Object? purpose = null,Object? caseId = freezed,Object? startedAt = null,}) {
  return _then(_Assignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as AssignmentPurpose,caseId: freezed == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int?,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$TransferRequest {

 int get toStudentId; String get reason; int? get fromStudentId;
/// Create a copy of TransferRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferRequestCopyWith<TransferRequest> get copyWith => _$TransferRequestCopyWithImpl<TransferRequest>(this as TransferRequest, _$identity);

  /// Serializes this TransferRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransferRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferRequest&&(identical(other.toStudentId, _this.toStudentId) || other.toStudentId == _this.toStudentId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.fromStudentId, _this.fromStudentId) || other.fromStudentId == _this.fromStudentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferRequest;
  return Object.hash(runtimeType,_this.toStudentId,_this.reason,_this.fromStudentId);
}

@override
String toString() {
  final _this = this as TransferRequest;
  return 'TransferRequest(toStudentId: ${_this.toStudentId}, reason: ${_this.reason}, fromStudentId: ${_this.fromStudentId})';
}


}

/// @nodoc
abstract mixin class $TransferRequestCopyWith<$Res>  {
  factory $TransferRequestCopyWith(TransferRequest value, $Res Function(TransferRequest) _then) = _$TransferRequestCopyWithImpl;
@useResult
$Res call({
 int toStudentId, String reason, int? fromStudentId
});




}
/// @nodoc
class _$TransferRequestCopyWithImpl<$Res>
    implements $TransferRequestCopyWith<$Res> {
  _$TransferRequestCopyWithImpl(this._self, this._then);

  final TransferRequest _self;
  final $Res Function(TransferRequest) _then;

/// Create a copy of TransferRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toStudentId = null,Object? reason = null,Object? fromStudentId = freezed,}) {
  return _then(TransferRequest(
toStudentId: null == toStudentId ? _self.toStudentId : toStudentId // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,fromStudentId: freezed == fromStudentId ? _self.fromStudentId : fromStudentId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferRequest].
extension TransferRequestPatterns on TransferRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferRequest value)  $default,){
final _that = this;
switch (_that) {
case _TransferRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TransferRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int toStudentId,  String reason,  int? fromStudentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferRequest() when $default != null:
return $default(_that.toStudentId,_that.reason,_that.fromStudentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int toStudentId,  String reason,  int? fromStudentId)  $default,) {final _that = this;
switch (_that) {
case _TransferRequest():
return $default(_that.toStudentId,_that.reason,_that.fromStudentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int toStudentId,  String reason,  int? fromStudentId)?  $default,) {final _that = this;
switch (_that) {
case _TransferRequest() when $default != null:
return $default(_that.toStudentId,_that.reason,_that.fromStudentId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _TransferRequest implements TransferRequest {
  const _TransferRequest({required this.toStudentId, required this.reason, this.fromStudentId});
  factory _TransferRequest.fromJson(Map<String, dynamic> json) => _$TransferRequestFromJson(json);

@override final  int toStudentId;
@override final  String reason;
@override final  int? fromStudentId;

/// Create a copy of TransferRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferRequestCopyWith<_TransferRequest> get copyWith => __$TransferRequestCopyWithImpl<_TransferRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransferRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferRequest&&(identical(other.toStudentId, toStudentId) || other.toStudentId == toStudentId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.fromStudentId, fromStudentId) || other.fromStudentId == fromStudentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,toStudentId,reason,fromStudentId);
}

@override
String toString() {
    return 'TransferRequest(toStudentId: $toStudentId, reason: $reason, fromStudentId: $fromStudentId)';
}


}

/// @nodoc
abstract mixin class _$TransferRequestCopyWith<$Res> implements $TransferRequestCopyWith<$Res> {
  factory _$TransferRequestCopyWith(_TransferRequest value, $Res Function(_TransferRequest) _then) = __$TransferRequestCopyWithImpl;
@override @useResult
$Res call({
 int toStudentId, String reason, int? fromStudentId
});




}
/// @nodoc
class __$TransferRequestCopyWithImpl<$Res>
    implements _$TransferRequestCopyWith<$Res> {
  __$TransferRequestCopyWithImpl(this._self, this._then);

  final _TransferRequest _self;
  final $Res Function(_TransferRequest) _then;

/// Create a copy of TransferRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? toStudentId = null,Object? reason = null,Object? fromStudentId = freezed,}) {
  return _then(_TransferRequest(
toStudentId: null == toStudentId ? _self.toStudentId : toStudentId // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,fromStudentId: freezed == fromStudentId ? _self.fromStudentId : fromStudentId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Transfer {

 int get id; int get patientId; int get fromStudentId; int get toStudentId; String get reason; DateTime get at; List<int> get movedCaseIds;
/// Create a copy of Transfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferCopyWith<Transfer> get copyWith => _$TransferCopyWithImpl<Transfer>(this as Transfer, _$identity);

  /// Serializes this Transfer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Transfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transfer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.fromStudentId, _this.fromStudentId) || other.fromStudentId == _this.fromStudentId)&&(identical(other.toStudentId, _this.toStudentId) || other.toStudentId == _this.toStudentId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.at, _this.at) || other.at == _this.at)&&const DeepCollectionEquality().equals(other.movedCaseIds, _this.movedCaseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Transfer;
  return Object.hash(runtimeType,_this.id,_this.patientId,_this.fromStudentId,_this.toStudentId,_this.reason,_this.at,const DeepCollectionEquality().hash(_this.movedCaseIds));
}

@override
String toString() {
  final _this = this as Transfer;
  return 'Transfer(id: ${_this.id}, patientId: ${_this.patientId}, fromStudentId: ${_this.fromStudentId}, toStudentId: ${_this.toStudentId}, reason: ${_this.reason}, at: ${_this.at}, movedCaseIds: ${_this.movedCaseIds})';
}


}

/// @nodoc
abstract mixin class $TransferCopyWith<$Res>  {
  factory $TransferCopyWith(Transfer value, $Res Function(Transfer) _then) = _$TransferCopyWithImpl;
@useResult
$Res call({
 int id, int patientId, int fromStudentId, int toStudentId, String reason, DateTime at, List<int> movedCaseIds
});




}
/// @nodoc
class _$TransferCopyWithImpl<$Res>
    implements $TransferCopyWith<$Res> {
  _$TransferCopyWithImpl(this._self, this._then);

  final Transfer _self;
  final $Res Function(Transfer) _then;

/// Create a copy of Transfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? fromStudentId = null,Object? toStudentId = null,Object? reason = null,Object? at = null,Object? movedCaseIds = null,}) {
  return _then(Transfer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,fromStudentId: null == fromStudentId ? _self.fromStudentId : fromStudentId // ignore: cast_nullable_to_non_nullable
as int,toStudentId: null == toStudentId ? _self.toStudentId : toStudentId // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,movedCaseIds: null == movedCaseIds ? _self.movedCaseIds : movedCaseIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [Transfer].
extension TransferPatterns on Transfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transfer value)  $default,){
final _that = this;
switch (_that) {
case _Transfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transfer value)?  $default,){
final _that = this;
switch (_that) {
case _Transfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int patientId,  int fromStudentId,  int toStudentId,  String reason,  DateTime at,  List<int> movedCaseIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transfer() when $default != null:
return $default(_that.id,_that.patientId,_that.fromStudentId,_that.toStudentId,_that.reason,_that.at,_that.movedCaseIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int patientId,  int fromStudentId,  int toStudentId,  String reason,  DateTime at,  List<int> movedCaseIds)  $default,) {final _that = this;
switch (_that) {
case _Transfer():
return $default(_that.id,_that.patientId,_that.fromStudentId,_that.toStudentId,_that.reason,_that.at,_that.movedCaseIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int patientId,  int fromStudentId,  int toStudentId,  String reason,  DateTime at,  List<int> movedCaseIds)?  $default,) {final _that = this;
switch (_that) {
case _Transfer() when $default != null:
return $default(_that.id,_that.patientId,_that.fromStudentId,_that.toStudentId,_that.reason,_that.at,_that.movedCaseIds);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Transfer implements Transfer {
  const _Transfer({required this.id, required this.patientId, required this.fromStudentId, required this.toStudentId, required this.reason, required this.at, required  List<int> movedCaseIds}): _movedCaseIds = movedCaseIds;
  factory _Transfer.fromJson(Map<String, dynamic> json) => _$TransferFromJson(json);

@override final  int id;
@override final  int patientId;
@override final  int fromStudentId;
@override final  int toStudentId;
@override final  String reason;
@override final  DateTime at;
 final  List<int> _movedCaseIds;
@override List<int> get movedCaseIds {
  if (_movedCaseIds is EqualUnmodifiableListView) return _movedCaseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_movedCaseIds);
}


/// Create a copy of Transfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferCopyWith<_Transfer> get copyWith => __$TransferCopyWithImpl<_Transfer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransferToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transfer&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.fromStudentId, fromStudentId) || other.fromStudentId == fromStudentId)&&(identical(other.toStudentId, toStudentId) || other.toStudentId == toStudentId)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.at, at) || other.at == at)&&const DeepCollectionEquality().equals(other.movedCaseIds, _movedCaseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,patientId,fromStudentId,toStudentId,reason,at,const DeepCollectionEquality().hash(_movedCaseIds));
}

@override
String toString() {
    return 'Transfer(id: $id, patientId: $patientId, fromStudentId: $fromStudentId, toStudentId: $toStudentId, reason: $reason, at: $at, movedCaseIds: $movedCaseIds)';
}


}

/// @nodoc
abstract mixin class _$TransferCopyWith<$Res> implements $TransferCopyWith<$Res> {
  factory _$TransferCopyWith(_Transfer value, $Res Function(_Transfer) _then) = __$TransferCopyWithImpl;
@override @useResult
$Res call({
 int id, int patientId, int fromStudentId, int toStudentId, String reason, DateTime at, List<int> movedCaseIds
});




}
/// @nodoc
class __$TransferCopyWithImpl<$Res>
    implements _$TransferCopyWith<$Res> {
  __$TransferCopyWithImpl(this._self, this._then);

  final _Transfer _self;
  final $Res Function(_Transfer) _then;

/// Create a copy of Transfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? fromStudentId = null,Object? toStudentId = null,Object? reason = null,Object? at = null,Object? movedCaseIds = null,}) {
  return _then(_Transfer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,fromStudentId: null == fromStudentId ? _self.fromStudentId : fromStudentId // ignore: cast_nullable_to_non_nullable
as int,toStudentId: null == toStudentId ? _self.toStudentId : toStudentId // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,movedCaseIds: null == movedCaseIds ? _self._movedCaseIds : movedCaseIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$QueueEntry {

 int get id; PatientSummary get patient; int get clinicId;@JsonKey(unknownEnumValue: QueueEntryStatus.unknown) QueueEntryStatus get status; DateTime get sentAt; int? get assignedStudentId; DateTime? get assignedAt;
/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QueueEntryCopyWith<QueueEntry> get copyWith => _$QueueEntryCopyWithImpl<QueueEntry>(this as QueueEntry, _$identity);

  /// Serializes this QueueEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QueueEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QueueEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patient, _this.patient) || other.patient == _this.patient)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.assignedStudentId, _this.assignedStudentId) || other.assignedStudentId == _this.assignedStudentId)&&(identical(other.assignedAt, _this.assignedAt) || other.assignedAt == _this.assignedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QueueEntry;
  return Object.hash(runtimeType,_this.id,_this.patient,_this.clinicId,_this.status,_this.sentAt,_this.assignedStudentId,_this.assignedAt);
}

@override
String toString() {
  final _this = this as QueueEntry;
  return 'QueueEntry(id: ${_this.id}, patient: ${_this.patient}, clinicId: ${_this.clinicId}, status: ${_this.status}, sentAt: ${_this.sentAt}, assignedStudentId: ${_this.assignedStudentId}, assignedAt: ${_this.assignedAt})';
}


}

/// @nodoc
abstract mixin class $QueueEntryCopyWith<$Res>  {
  factory $QueueEntryCopyWith(QueueEntry value, $Res Function(QueueEntry) _then) = _$QueueEntryCopyWithImpl;
@useResult
$Res call({
 int id, PatientSummary patient, int clinicId,@JsonKey(unknownEnumValue: QueueEntryStatus.unknown) QueueEntryStatus status, DateTime sentAt, int? assignedStudentId, DateTime? assignedAt
});


$PatientSummaryCopyWith<$Res> get patient;

}
/// @nodoc
class _$QueueEntryCopyWithImpl<$Res>
    implements $QueueEntryCopyWith<$Res> {
  _$QueueEntryCopyWithImpl(this._self, this._then);

  final QueueEntry _self;
  final $Res Function(QueueEntry) _then;

/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patient = null,Object? clinicId = null,Object? status = null,Object? sentAt = null,Object? assignedStudentId = freezed,Object? assignedAt = freezed,}) {
  return _then(QueueEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as PatientSummary,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as QueueEntryStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientSummaryCopyWith<$Res> get patient {
  
  return $PatientSummaryCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}
}


/// Adds pattern-matching-related methods to [QueueEntry].
extension QueueEntryPatterns on QueueEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QueueEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QueueEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QueueEntry value)  $default,){
final _that = this;
switch (_that) {
case _QueueEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QueueEntry value)?  $default,){
final _that = this;
switch (_that) {
case _QueueEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  PatientSummary patient,  int clinicId, @JsonKey(unknownEnumValue: QueueEntryStatus.unknown)  QueueEntryStatus status,  DateTime sentAt,  int? assignedStudentId,  DateTime? assignedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QueueEntry() when $default != null:
return $default(_that.id,_that.patient,_that.clinicId,_that.status,_that.sentAt,_that.assignedStudentId,_that.assignedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  PatientSummary patient,  int clinicId, @JsonKey(unknownEnumValue: QueueEntryStatus.unknown)  QueueEntryStatus status,  DateTime sentAt,  int? assignedStudentId,  DateTime? assignedAt)  $default,) {final _that = this;
switch (_that) {
case _QueueEntry():
return $default(_that.id,_that.patient,_that.clinicId,_that.status,_that.sentAt,_that.assignedStudentId,_that.assignedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  PatientSummary patient,  int clinicId, @JsonKey(unknownEnumValue: QueueEntryStatus.unknown)  QueueEntryStatus status,  DateTime sentAt,  int? assignedStudentId,  DateTime? assignedAt)?  $default,) {final _that = this;
switch (_that) {
case _QueueEntry() when $default != null:
return $default(_that.id,_that.patient,_that.clinicId,_that.status,_that.sentAt,_that.assignedStudentId,_that.assignedAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _QueueEntry implements QueueEntry {
  const _QueueEntry({required this.id, required this.patient, required this.clinicId, @JsonKey(unknownEnumValue: QueueEntryStatus.unknown) required this.status, required this.sentAt, required this.assignedStudentId, required this.assignedAt});
  factory _QueueEntry.fromJson(Map<String, dynamic> json) => _$QueueEntryFromJson(json);

@override final  int id;
@override final  PatientSummary patient;
@override final  int clinicId;
@override@JsonKey(unknownEnumValue: QueueEntryStatus.unknown) final  QueueEntryStatus status;
@override final  DateTime sentAt;
@override final  int? assignedStudentId;
@override final  DateTime? assignedAt;

/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueueEntryCopyWith<_QueueEntry> get copyWith => __$QueueEntryCopyWithImpl<_QueueEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QueueEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueueEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.patient, patient) || other.patient == patient)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.status, status) || other.status == status)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.assignedStudentId, assignedStudentId) || other.assignedStudentId == assignedStudentId)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,patient,clinicId,status,sentAt,assignedStudentId,assignedAt);
}

@override
String toString() {
    return 'QueueEntry(id: $id, patient: $patient, clinicId: $clinicId, status: $status, sentAt: $sentAt, assignedStudentId: $assignedStudentId, assignedAt: $assignedAt)';
}


}

/// @nodoc
abstract mixin class _$QueueEntryCopyWith<$Res> implements $QueueEntryCopyWith<$Res> {
  factory _$QueueEntryCopyWith(_QueueEntry value, $Res Function(_QueueEntry) _then) = __$QueueEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, PatientSummary patient, int clinicId,@JsonKey(unknownEnumValue: QueueEntryStatus.unknown) QueueEntryStatus status, DateTime sentAt, int? assignedStudentId, DateTime? assignedAt
});


@override $PatientSummaryCopyWith<$Res> get patient;

}
/// @nodoc
class __$QueueEntryCopyWithImpl<$Res>
    implements _$QueueEntryCopyWith<$Res> {
  __$QueueEntryCopyWithImpl(this._self, this._then);

  final _QueueEntry _self;
  final $Res Function(_QueueEntry) _then;

/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patient = null,Object? clinicId = null,Object? status = null,Object? sentAt = null,Object? assignedStudentId = freezed,Object? assignedAt = freezed,}) {
  return _then(_QueueEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as PatientSummary,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as QueueEntryStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of QueueEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientSummaryCopyWith<$Res> get patient {
  
  return $PatientSummaryCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}
}


/// @nodoc
mixin _$CancelQueueEntryRequest {

 String get reason;
/// Create a copy of CancelQueueEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelQueueEntryRequestCopyWith<CancelQueueEntryRequest> get copyWith => _$CancelQueueEntryRequestCopyWithImpl<CancelQueueEntryRequest>(this as CancelQueueEntryRequest, _$identity);

  /// Serializes this CancelQueueEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CancelQueueEntryRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelQueueEntryRequest&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CancelQueueEntryRequest;
  return Object.hash(runtimeType,_this.reason);
}

@override
String toString() {
  final _this = this as CancelQueueEntryRequest;
  return 'CancelQueueEntryRequest(reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $CancelQueueEntryRequestCopyWith<$Res>  {
  factory $CancelQueueEntryRequestCopyWith(CancelQueueEntryRequest value, $Res Function(CancelQueueEntryRequest) _then) = _$CancelQueueEntryRequestCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$CancelQueueEntryRequestCopyWithImpl<$Res>
    implements $CancelQueueEntryRequestCopyWith<$Res> {
  _$CancelQueueEntryRequestCopyWithImpl(this._self, this._then);

  final CancelQueueEntryRequest _self;
  final $Res Function(CancelQueueEntryRequest) _then;

/// Create a copy of CancelQueueEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,}) {
  return _then(CancelQueueEntryRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CancelQueueEntryRequest].
extension CancelQueueEntryRequestPatterns on CancelQueueEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CancelQueueEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CancelQueueEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CancelQueueEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _CancelQueueEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CancelQueueEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CancelQueueEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CancelQueueEntryRequest() when $default != null:
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reason)  $default,) {final _that = this;
switch (_that) {
case _CancelQueueEntryRequest():
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reason)?  $default,) {final _that = this;
switch (_that) {
case _CancelQueueEntryRequest() when $default != null:
return $default(_that.reason);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _CancelQueueEntryRequest implements CancelQueueEntryRequest {
  const _CancelQueueEntryRequest({required this.reason});
  factory _CancelQueueEntryRequest.fromJson(Map<String, dynamic> json) => _$CancelQueueEntryRequestFromJson(json);

@override final  String reason;

/// Create a copy of CancelQueueEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelQueueEntryRequestCopyWith<_CancelQueueEntryRequest> get copyWith => __$CancelQueueEntryRequestCopyWithImpl<_CancelQueueEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CancelQueueEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelQueueEntryRequest&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'CancelQueueEntryRequest(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$CancelQueueEntryRequestCopyWith<$Res> implements $CancelQueueEntryRequestCopyWith<$Res> {
  factory _$CancelQueueEntryRequestCopyWith(_CancelQueueEntryRequest value, $Res Function(_CancelQueueEntryRequest) _then) = __$CancelQueueEntryRequestCopyWithImpl;
@override @useResult
$Res call({
 String reason
});




}
/// @nodoc
class __$CancelQueueEntryRequestCopyWithImpl<$Res>
    implements _$CancelQueueEntryRequestCopyWith<$Res> {
  __$CancelQueueEntryRequestCopyWithImpl(this._self, this._then);

  final _CancelQueueEntryRequest _self;
  final $Res Function(_CancelQueueEntryRequest) _then;

/// Create a copy of CancelQueueEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(_CancelQueueEntryRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AssignRequest {

 int get studentId;
/// Create a copy of AssignRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignRequestCopyWith<AssignRequest> get copyWith => _$AssignRequestCopyWithImpl<AssignRequest>(this as AssignRequest, _$identity);

  /// Serializes this AssignRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssignRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssignRequest&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssignRequest;
  return Object.hash(runtimeType,_this.studentId);
}

@override
String toString() {
  final _this = this as AssignRequest;
  return 'AssignRequest(studentId: ${_this.studentId})';
}


}

/// @nodoc
abstract mixin class $AssignRequestCopyWith<$Res>  {
  factory $AssignRequestCopyWith(AssignRequest value, $Res Function(AssignRequest) _then) = _$AssignRequestCopyWithImpl;
@useResult
$Res call({
 int studentId
});




}
/// @nodoc
class _$AssignRequestCopyWithImpl<$Res>
    implements $AssignRequestCopyWith<$Res> {
  _$AssignRequestCopyWithImpl(this._self, this._then);

  final AssignRequest _self;
  final $Res Function(AssignRequest) _then;

/// Create a copy of AssignRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,}) {
  return _then(AssignRequest(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AssignRequest].
extension AssignRequestPatterns on AssignRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssignRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssignRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssignRequest value)  $default,){
final _that = this;
switch (_that) {
case _AssignRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssignRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AssignRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int studentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssignRequest() when $default != null:
return $default(_that.studentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int studentId)  $default,) {final _that = this;
switch (_that) {
case _AssignRequest():
return $default(_that.studentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int studentId)?  $default,) {final _that = this;
switch (_that) {
case _AssignRequest() when $default != null:
return $default(_that.studentId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _AssignRequest implements AssignRequest {
  const _AssignRequest({required this.studentId});
  factory _AssignRequest.fromJson(Map<String, dynamic> json) => _$AssignRequestFromJson(json);

@override final  int studentId;

/// Create a copy of AssignRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignRequestCopyWith<_AssignRequest> get copyWith => __$AssignRequestCopyWithImpl<_AssignRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssignRequest&&(identical(other.studentId, studentId) || other.studentId == studentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId);
}

@override
String toString() {
    return 'AssignRequest(studentId: $studentId)';
}


}

/// @nodoc
abstract mixin class _$AssignRequestCopyWith<$Res> implements $AssignRequestCopyWith<$Res> {
  factory _$AssignRequestCopyWith(_AssignRequest value, $Res Function(_AssignRequest) _then) = __$AssignRequestCopyWithImpl;
@override @useResult
$Res call({
 int studentId
});




}
/// @nodoc
class __$AssignRequestCopyWithImpl<$Res>
    implements _$AssignRequestCopyWith<$Res> {
  __$AssignRequestCopyWithImpl(this._self, this._then);

  final _AssignRequest _self;
  final $Res Function(_AssignRequest) _then;

/// Create a copy of AssignRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,}) {
  return _then(_AssignRequest(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
