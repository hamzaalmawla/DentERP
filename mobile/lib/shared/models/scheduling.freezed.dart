// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scheduling.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduleEntry {

 int get assignmentId;@DateOnlyConverter() DateTime get day; int get sessionId; String get sessionNameAr; String get sessionNameEn; String? get startTime; String? get endTime; int get clinicId; String get clinicNumber; String get clinicNameAr; String get clinicNameEn; int get chairId; String get chairDisplayName; int get courseId; String get courseCode; String get courseNameAr; String get courseNameEn; int get studentId; bool? get present;
/// Create a copy of ScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleEntryCopyWith<ScheduleEntry> get copyWith => _$ScheduleEntryCopyWithImpl<ScheduleEntry>(this as ScheduleEntry, _$identity);

  /// Serializes this ScheduleEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScheduleEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleEntry&&(identical(other.assignmentId, _this.assignmentId) || other.assignmentId == _this.assignmentId)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.sessionNameAr, _this.sessionNameAr) || other.sessionNameAr == _this.sessionNameAr)&&(identical(other.sessionNameEn, _this.sessionNameEn) || other.sessionNameEn == _this.sessionNameEn)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.clinicNumber, _this.clinicNumber) || other.clinicNumber == _this.clinicNumber)&&(identical(other.clinicNameAr, _this.clinicNameAr) || other.clinicNameAr == _this.clinicNameAr)&&(identical(other.clinicNameEn, _this.clinicNameEn) || other.clinicNameEn == _this.clinicNameEn)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.chairDisplayName, _this.chairDisplayName) || other.chairDisplayName == _this.chairDisplayName)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.courseCode, _this.courseCode) || other.courseCode == _this.courseCode)&&(identical(other.courseNameAr, _this.courseNameAr) || other.courseNameAr == _this.courseNameAr)&&(identical(other.courseNameEn, _this.courseNameEn) || other.courseNameEn == _this.courseNameEn)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.present, _this.present) || other.present == _this.present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScheduleEntry;
  return Object.hashAll([runtimeType,_this.assignmentId,_this.day,_this.sessionId,_this.sessionNameAr,_this.sessionNameEn,_this.startTime,_this.endTime,_this.clinicId,_this.clinicNumber,_this.clinicNameAr,_this.clinicNameEn,_this.chairId,_this.chairDisplayName,_this.courseId,_this.courseCode,_this.courseNameAr,_this.courseNameEn,_this.studentId,_this.present]);
}

@override
String toString() {
  final _this = this as ScheduleEntry;
  return 'ScheduleEntry(assignmentId: ${_this.assignmentId}, day: ${_this.day}, sessionId: ${_this.sessionId}, sessionNameAr: ${_this.sessionNameAr}, sessionNameEn: ${_this.sessionNameEn}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, clinicId: ${_this.clinicId}, clinicNumber: ${_this.clinicNumber}, clinicNameAr: ${_this.clinicNameAr}, clinicNameEn: ${_this.clinicNameEn}, chairId: ${_this.chairId}, chairDisplayName: ${_this.chairDisplayName}, courseId: ${_this.courseId}, courseCode: ${_this.courseCode}, courseNameAr: ${_this.courseNameAr}, courseNameEn: ${_this.courseNameEn}, studentId: ${_this.studentId}, present: ${_this.present})';
}


}

/// @nodoc
abstract mixin class $ScheduleEntryCopyWith<$Res>  {
  factory $ScheduleEntryCopyWith(ScheduleEntry value, $Res Function(ScheduleEntry) _then) = _$ScheduleEntryCopyWithImpl;
@useResult
$Res call({
 int assignmentId,@DateOnlyConverter() DateTime day, int sessionId, String sessionNameAr, String sessionNameEn, String? startTime, String? endTime, int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn, int chairId, String chairDisplayName, int courseId, String courseCode, String courseNameAr, String courseNameEn, int studentId, bool? present
});




}
/// @nodoc
class _$ScheduleEntryCopyWithImpl<$Res>
    implements $ScheduleEntryCopyWith<$Res> {
  _$ScheduleEntryCopyWithImpl(this._self, this._then);

  final ScheduleEntry _self;
  final $Res Function(ScheduleEntry) _then;

/// Create a copy of ScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? assignmentId = null,Object? day = null,Object? sessionId = null,Object? sessionNameAr = null,Object? sessionNameEn = null,Object? startTime = freezed,Object? endTime = freezed,Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? chairId = null,Object? chairDisplayName = null,Object? courseId = null,Object? courseCode = null,Object? courseNameAr = null,Object? courseNameEn = null,Object? studentId = null,Object? present = freezed,}) {
  return _then(ScheduleEntry(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,sessionNameAr: null == sessionNameAr ? _self.sessionNameAr : sessionNameAr // ignore: cast_nullable_to_non_nullable
as String,sessionNameEn: null == sessionNameEn ? _self.sessionNameEn : sessionNameEn // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,chairDisplayName: null == chairDisplayName ? _self.chairDisplayName : chairDisplayName // ignore: cast_nullable_to_non_nullable
as String,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,courseCode: null == courseCode ? _self.courseCode : courseCode // ignore: cast_nullable_to_non_nullable
as String,courseNameAr: null == courseNameAr ? _self.courseNameAr : courseNameAr // ignore: cast_nullable_to_non_nullable
as String,courseNameEn: null == courseNameEn ? _self.courseNameEn : courseNameEn // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleEntry].
extension ScheduleEntryPatterns on ScheduleEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleEntry value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int assignmentId, @DateOnlyConverter()  DateTime day,  int sessionId,  String sessionNameAr,  String sessionNameEn,  String? startTime,  String? endTime,  int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  int chairId,  String chairDisplayName,  int courseId,  String courseCode,  String courseNameAr,  String courseNameEn,  int studentId,  bool? present)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleEntry() when $default != null:
return $default(_that.assignmentId,_that.day,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.startTime,_that.endTime,_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.chairId,_that.chairDisplayName,_that.courseId,_that.courseCode,_that.courseNameAr,_that.courseNameEn,_that.studentId,_that.present);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int assignmentId, @DateOnlyConverter()  DateTime day,  int sessionId,  String sessionNameAr,  String sessionNameEn,  String? startTime,  String? endTime,  int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  int chairId,  String chairDisplayName,  int courseId,  String courseCode,  String courseNameAr,  String courseNameEn,  int studentId,  bool? present)  $default,) {final _that = this;
switch (_that) {
case _ScheduleEntry():
return $default(_that.assignmentId,_that.day,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.startTime,_that.endTime,_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.chairId,_that.chairDisplayName,_that.courseId,_that.courseCode,_that.courseNameAr,_that.courseNameEn,_that.studentId,_that.present);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int assignmentId, @DateOnlyConverter()  DateTime day,  int sessionId,  String sessionNameAr,  String sessionNameEn,  String? startTime,  String? endTime,  int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn,  int chairId,  String chairDisplayName,  int courseId,  String courseCode,  String courseNameAr,  String courseNameEn,  int studentId,  bool? present)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleEntry() when $default != null:
return $default(_that.assignmentId,_that.day,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.startTime,_that.endTime,_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.chairId,_that.chairDisplayName,_that.courseId,_that.courseCode,_that.courseNameAr,_that.courseNameEn,_that.studentId,_that.present);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ScheduleEntry implements ScheduleEntry {
  const _ScheduleEntry({required this.assignmentId, @DateOnlyConverter() required this.day, required this.sessionId, required this.sessionNameAr, required this.sessionNameEn, required this.startTime, required this.endTime, required this.clinicId, required this.clinicNumber, required this.clinicNameAr, required this.clinicNameEn, required this.chairId, required this.chairDisplayName, required this.courseId, required this.courseCode, required this.courseNameAr, required this.courseNameEn, required this.studentId, required this.present});
  factory _ScheduleEntry.fromJson(Map<String, dynamic> json) => _$ScheduleEntryFromJson(json);

@override final  int assignmentId;
@override@DateOnlyConverter() final  DateTime day;
@override final  int sessionId;
@override final  String sessionNameAr;
@override final  String sessionNameEn;
@override final  String? startTime;
@override final  String? endTime;
@override final  int clinicId;
@override final  String clinicNumber;
@override final  String clinicNameAr;
@override final  String clinicNameEn;
@override final  int chairId;
@override final  String chairDisplayName;
@override final  int courseId;
@override final  String courseCode;
@override final  String courseNameAr;
@override final  String courseNameEn;
@override final  int studentId;
@override final  bool? present;

/// Create a copy of ScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleEntryCopyWith<_ScheduleEntry> get copyWith => __$ScheduleEntryCopyWithImpl<_ScheduleEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleEntry&&(identical(other.assignmentId, assignmentId) || other.assignmentId == assignmentId)&&(identical(other.day, day) || other.day == day)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.sessionNameAr, sessionNameAr) || other.sessionNameAr == sessionNameAr)&&(identical(other.sessionNameEn, sessionNameEn) || other.sessionNameEn == sessionNameEn)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.clinicNumber, clinicNumber) || other.clinicNumber == clinicNumber)&&(identical(other.clinicNameAr, clinicNameAr) || other.clinicNameAr == clinicNameAr)&&(identical(other.clinicNameEn, clinicNameEn) || other.clinicNameEn == clinicNameEn)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.chairDisplayName, chairDisplayName) || other.chairDisplayName == chairDisplayName)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.courseCode, courseCode) || other.courseCode == courseCode)&&(identical(other.courseNameAr, courseNameAr) || other.courseNameAr == courseNameAr)&&(identical(other.courseNameEn, courseNameEn) || other.courseNameEn == courseNameEn)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.present, present) || other.present == present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,assignmentId,day,sessionId,sessionNameAr,sessionNameEn,startTime,endTime,clinicId,clinicNumber,clinicNameAr,clinicNameEn,chairId,chairDisplayName,courseId,courseCode,courseNameAr,courseNameEn,studentId,present]);
}

@override
String toString() {
    return 'ScheduleEntry(assignmentId: $assignmentId, day: $day, sessionId: $sessionId, sessionNameAr: $sessionNameAr, sessionNameEn: $sessionNameEn, startTime: $startTime, endTime: $endTime, clinicId: $clinicId, clinicNumber: $clinicNumber, clinicNameAr: $clinicNameAr, clinicNameEn: $clinicNameEn, chairId: $chairId, chairDisplayName: $chairDisplayName, courseId: $courseId, courseCode: $courseCode, courseNameAr: $courseNameAr, courseNameEn: $courseNameEn, studentId: $studentId, present: $present)';
}


}

/// @nodoc
abstract mixin class _$ScheduleEntryCopyWith<$Res> implements $ScheduleEntryCopyWith<$Res> {
  factory _$ScheduleEntryCopyWith(_ScheduleEntry value, $Res Function(_ScheduleEntry) _then) = __$ScheduleEntryCopyWithImpl;
@override @useResult
$Res call({
 int assignmentId,@DateOnlyConverter() DateTime day, int sessionId, String sessionNameAr, String sessionNameEn, String? startTime, String? endTime, int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn, int chairId, String chairDisplayName, int courseId, String courseCode, String courseNameAr, String courseNameEn, int studentId, bool? present
});




}
/// @nodoc
class __$ScheduleEntryCopyWithImpl<$Res>
    implements _$ScheduleEntryCopyWith<$Res> {
  __$ScheduleEntryCopyWithImpl(this._self, this._then);

  final _ScheduleEntry _self;
  final $Res Function(_ScheduleEntry) _then;

/// Create a copy of ScheduleEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? assignmentId = null,Object? day = null,Object? sessionId = null,Object? sessionNameAr = null,Object? sessionNameEn = null,Object? startTime = freezed,Object? endTime = freezed,Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? chairId = null,Object? chairDisplayName = null,Object? courseId = null,Object? courseCode = null,Object? courseNameAr = null,Object? courseNameEn = null,Object? studentId = null,Object? present = freezed,}) {
  return _then(_ScheduleEntry(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,sessionNameAr: null == sessionNameAr ? _self.sessionNameAr : sessionNameAr // ignore: cast_nullable_to_non_nullable
as String,sessionNameEn: null == sessionNameEn ? _self.sessionNameEn : sessionNameEn // ignore: cast_nullable_to_non_nullable
as String,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String?,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,chairDisplayName: null == chairDisplayName ? _self.chairDisplayName : chairDisplayName // ignore: cast_nullable_to_non_nullable
as String,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,courseCode: null == courseCode ? _self.courseCode : courseCode // ignore: cast_nullable_to_non_nullable
as String,courseNameAr: null == courseNameAr ? _self.courseNameAr : courseNameAr // ignore: cast_nullable_to_non_nullable
as String,courseNameEn: null == courseNameEn ? _self.courseNameEn : courseNameEn // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ClinicDay {

 int get clinicId; String get clinicNumber; String get clinicNameAr; String get clinicNameEn;@DateOnlyConverter() DateTime get day; List<PlanSession> get sessions; List<PlanChair> get chairs; List<PlanCourse> get courses; List<DayCell> get cells;
/// Create a copy of ClinicDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClinicDayCopyWith<ClinicDay> get copyWith => _$ClinicDayCopyWithImpl<ClinicDay>(this as ClinicDay, _$identity);

  /// Serializes this ClinicDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClinicDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClinicDay&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.clinicNumber, _this.clinicNumber) || other.clinicNumber == _this.clinicNumber)&&(identical(other.clinicNameAr, _this.clinicNameAr) || other.clinicNameAr == _this.clinicNameAr)&&(identical(other.clinicNameEn, _this.clinicNameEn) || other.clinicNameEn == _this.clinicNameEn)&&(identical(other.day, _this.day) || other.day == _this.day)&&const DeepCollectionEquality().equals(other.sessions, _this.sessions)&&const DeepCollectionEquality().equals(other.chairs, _this.chairs)&&const DeepCollectionEquality().equals(other.courses, _this.courses)&&const DeepCollectionEquality().equals(other.cells, _this.cells));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClinicDay;
  return Object.hash(runtimeType,_this.clinicId,_this.clinicNumber,_this.clinicNameAr,_this.clinicNameEn,_this.day,const DeepCollectionEquality().hash(_this.sessions),const DeepCollectionEquality().hash(_this.chairs),const DeepCollectionEquality().hash(_this.courses),const DeepCollectionEquality().hash(_this.cells));
}

@override
String toString() {
  final _this = this as ClinicDay;
  return 'ClinicDay(clinicId: ${_this.clinicId}, clinicNumber: ${_this.clinicNumber}, clinicNameAr: ${_this.clinicNameAr}, clinicNameEn: ${_this.clinicNameEn}, day: ${_this.day}, sessions: ${_this.sessions}, chairs: ${_this.chairs}, courses: ${_this.courses}, cells: ${_this.cells})';
}


}

/// @nodoc
abstract mixin class $ClinicDayCopyWith<$Res>  {
  factory $ClinicDayCopyWith(ClinicDay value, $Res Function(ClinicDay) _then) = _$ClinicDayCopyWithImpl;
@useResult
$Res call({
 int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn,@DateOnlyConverter() DateTime day, List<PlanSession> sessions, List<PlanChair> chairs, List<PlanCourse> courses, List<DayCell> cells
});




}
/// @nodoc
class _$ClinicDayCopyWithImpl<$Res>
    implements $ClinicDayCopyWith<$Res> {
  _$ClinicDayCopyWithImpl(this._self, this._then);

  final ClinicDay _self;
  final $Res Function(ClinicDay) _then;

/// Create a copy of ClinicDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? day = null,Object? sessions = null,Object? chairs = null,Object? courses = null,Object? cells = null,}) {
  return _then(ClinicDay(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<PlanSession>,chairs: null == chairs ? _self.chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<PlanChair>,courses: null == courses ? _self.courses : courses // ignore: cast_nullable_to_non_nullable
as List<PlanCourse>,cells: null == cells ? _self.cells : cells // ignore: cast_nullable_to_non_nullable
as List<DayCell>,
  ));
}

}


/// Adds pattern-matching-related methods to [ClinicDay].
extension ClinicDayPatterns on ClinicDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClinicDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClinicDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClinicDay value)  $default,){
final _that = this;
switch (_that) {
case _ClinicDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClinicDay value)?  $default,){
final _that = this;
switch (_that) {
case _ClinicDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn, @DateOnlyConverter()  DateTime day,  List<PlanSession> sessions,  List<PlanChair> chairs,  List<PlanCourse> courses,  List<DayCell> cells)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClinicDay() when $default != null:
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.day,_that.sessions,_that.chairs,_that.courses,_that.cells);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn, @DateOnlyConverter()  DateTime day,  List<PlanSession> sessions,  List<PlanChair> chairs,  List<PlanCourse> courses,  List<DayCell> cells)  $default,) {final _that = this;
switch (_that) {
case _ClinicDay():
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.day,_that.sessions,_that.chairs,_that.courses,_that.cells);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int clinicId,  String clinicNumber,  String clinicNameAr,  String clinicNameEn, @DateOnlyConverter()  DateTime day,  List<PlanSession> sessions,  List<PlanChair> chairs,  List<PlanCourse> courses,  List<DayCell> cells)?  $default,) {final _that = this;
switch (_that) {
case _ClinicDay() when $default != null:
return $default(_that.clinicId,_that.clinicNumber,_that.clinicNameAr,_that.clinicNameEn,_that.day,_that.sessions,_that.chairs,_that.courses,_that.cells);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ClinicDay implements ClinicDay {
  const _ClinicDay({required this.clinicId, required this.clinicNumber, required this.clinicNameAr, required this.clinicNameEn, @DateOnlyConverter() required this.day, required  List<PlanSession> sessions, required  List<PlanChair> chairs, required  List<PlanCourse> courses, required  List<DayCell> cells}): _sessions = sessions,_chairs = chairs,_courses = courses,_cells = cells;
  factory _ClinicDay.fromJson(Map<String, dynamic> json) => _$ClinicDayFromJson(json);

@override final  int clinicId;
@override final  String clinicNumber;
@override final  String clinicNameAr;
@override final  String clinicNameEn;
@override@DateOnlyConverter() final  DateTime day;
 final  List<PlanSession> _sessions;
@override List<PlanSession> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}

 final  List<PlanChair> _chairs;
@override List<PlanChair> get chairs {
  if (_chairs is EqualUnmodifiableListView) return _chairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chairs);
}

 final  List<PlanCourse> _courses;
@override List<PlanCourse> get courses {
  if (_courses is EqualUnmodifiableListView) return _courses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_courses);
}

 final  List<DayCell> _cells;
@override List<DayCell> get cells {
  if (_cells is EqualUnmodifiableListView) return _cells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cells);
}


/// Create a copy of ClinicDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClinicDayCopyWith<_ClinicDay> get copyWith => __$ClinicDayCopyWithImpl<_ClinicDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClinicDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClinicDay&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.clinicNumber, clinicNumber) || other.clinicNumber == clinicNumber)&&(identical(other.clinicNameAr, clinicNameAr) || other.clinicNameAr == clinicNameAr)&&(identical(other.clinicNameEn, clinicNameEn) || other.clinicNameEn == clinicNameEn)&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.sessions, _sessions)&&const DeepCollectionEquality().equals(other.chairs, _chairs)&&const DeepCollectionEquality().equals(other.courses, _courses)&&const DeepCollectionEquality().equals(other.cells, _cells));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clinicId,clinicNumber,clinicNameAr,clinicNameEn,day,const DeepCollectionEquality().hash(_sessions),const DeepCollectionEquality().hash(_chairs),const DeepCollectionEquality().hash(_courses),const DeepCollectionEquality().hash(_cells));
}

@override
String toString() {
    return 'ClinicDay(clinicId: $clinicId, clinicNumber: $clinicNumber, clinicNameAr: $clinicNameAr, clinicNameEn: $clinicNameEn, day: $day, sessions: $sessions, chairs: $chairs, courses: $courses, cells: $cells)';
}


}

/// @nodoc
abstract mixin class _$ClinicDayCopyWith<$Res> implements $ClinicDayCopyWith<$Res> {
  factory _$ClinicDayCopyWith(_ClinicDay value, $Res Function(_ClinicDay) _then) = __$ClinicDayCopyWithImpl;
@override @useResult
$Res call({
 int clinicId, String clinicNumber, String clinicNameAr, String clinicNameEn,@DateOnlyConverter() DateTime day, List<PlanSession> sessions, List<PlanChair> chairs, List<PlanCourse> courses, List<DayCell> cells
});




}
/// @nodoc
class __$ClinicDayCopyWithImpl<$Res>
    implements _$ClinicDayCopyWith<$Res> {
  __$ClinicDayCopyWithImpl(this._self, this._then);

  final _ClinicDay _self;
  final $Res Function(_ClinicDay) _then;

/// Create a copy of ClinicDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clinicId = null,Object? clinicNumber = null,Object? clinicNameAr = null,Object? clinicNameEn = null,Object? day = null,Object? sessions = null,Object? chairs = null,Object? courses = null,Object? cells = null,}) {
  return _then(_ClinicDay(
clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,clinicNumber: null == clinicNumber ? _self.clinicNumber : clinicNumber // ignore: cast_nullable_to_non_nullable
as String,clinicNameAr: null == clinicNameAr ? _self.clinicNameAr : clinicNameAr // ignore: cast_nullable_to_non_nullable
as String,clinicNameEn: null == clinicNameEn ? _self.clinicNameEn : clinicNameEn // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessions: null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<PlanSession>,chairs: null == chairs ? _self._chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<PlanChair>,courses: null == courses ? _self._courses : courses // ignore: cast_nullable_to_non_nullable
as List<PlanCourse>,cells: null == cells ? _self._cells : cells // ignore: cast_nullable_to_non_nullable
as List<DayCell>,
  ));
}


}


/// @nodoc
mixin _$PlanSession {

 int get id; String get nameAr; String get nameEn; String get startTime; String get endTime;
/// Create a copy of PlanSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSessionCopyWith<PlanSession> get copyWith => _$PlanSessionCopyWithImpl<PlanSession>(this as PlanSession, _$identity);

  /// Serializes this PlanSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSession&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanSession;
  return Object.hash(runtimeType,_this.id,_this.nameAr,_this.nameEn,_this.startTime,_this.endTime);
}

@override
String toString() {
  final _this = this as PlanSession;
  return 'PlanSession(id: ${_this.id}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, startTime: ${_this.startTime}, endTime: ${_this.endTime})';
}


}

/// @nodoc
abstract mixin class $PlanSessionCopyWith<$Res>  {
  factory $PlanSessionCopyWith(PlanSession value, $Res Function(PlanSession) _then) = _$PlanSessionCopyWithImpl;
@useResult
$Res call({
 int id, String nameAr, String nameEn, String startTime, String endTime
});




}
/// @nodoc
class _$PlanSessionCopyWithImpl<$Res>
    implements $PlanSessionCopyWith<$Res> {
  _$PlanSessionCopyWithImpl(this._self, this._then);

  final PlanSession _self;
  final $Res Function(PlanSession) _then;

/// Create a copy of PlanSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? startTime = null,Object? endTime = null,}) {
  return _then(PlanSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanSession].
extension PlanSessionPatterns on PlanSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanSession value)  $default,){
final _that = this;
switch (_that) {
case _PlanSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanSession value)?  $default,){
final _that = this;
switch (_that) {
case _PlanSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String startTime,  String endTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanSession() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String startTime,  String endTime)  $default,) {final _that = this;
switch (_that) {
case _PlanSession():
return $default(_that.id,_that.nameAr,_that.nameEn,_that.startTime,_that.endTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String nameAr,  String nameEn,  String startTime,  String endTime)?  $default,) {final _that = this;
switch (_that) {
case _PlanSession() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.startTime,_that.endTime);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PlanSession implements PlanSession {
  const _PlanSession({required this.id, required this.nameAr, required this.nameEn, required this.startTime, required this.endTime});
  factory _PlanSession.fromJson(Map<String, dynamic> json) => _$PlanSessionFromJson(json);

@override final  int id;
@override final  String nameAr;
@override final  String nameEn;
@override final  String startTime;
@override final  String endTime;

/// Create a copy of PlanSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanSessionCopyWith<_PlanSession> get copyWith => __$PlanSessionCopyWithImpl<_PlanSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanSession&&(identical(other.id, id) || other.id == id)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameAr,nameEn,startTime,endTime);
}

@override
String toString() {
    return 'PlanSession(id: $id, nameAr: $nameAr, nameEn: $nameEn, startTime: $startTime, endTime: $endTime)';
}


}

/// @nodoc
abstract mixin class _$PlanSessionCopyWith<$Res> implements $PlanSessionCopyWith<$Res> {
  factory _$PlanSessionCopyWith(_PlanSession value, $Res Function(_PlanSession) _then) = __$PlanSessionCopyWithImpl;
@override @useResult
$Res call({
 int id, String nameAr, String nameEn, String startTime, String endTime
});




}
/// @nodoc
class __$PlanSessionCopyWithImpl<$Res>
    implements _$PlanSessionCopyWith<$Res> {
  __$PlanSessionCopyWithImpl(this._self, this._then);

  final _PlanSession _self;
  final $Res Function(_PlanSession) _then;

/// Create a copy of PlanSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? startTime = null,Object? endTime = null,}) {
  return _then(_PlanSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlanChair {

 int get id; int get number; String get displayName; bool get inService;
/// Create a copy of PlanChair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanChairCopyWith<PlanChair> get copyWith => _$PlanChairCopyWithImpl<PlanChair>(this as PlanChair, _$identity);

  /// Serializes this PlanChair to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanChair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanChair&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.inService, _this.inService) || other.inService == _this.inService));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanChair;
  return Object.hash(runtimeType,_this.id,_this.number,_this.displayName,_this.inService);
}

@override
String toString() {
  final _this = this as PlanChair;
  return 'PlanChair(id: ${_this.id}, number: ${_this.number}, displayName: ${_this.displayName}, inService: ${_this.inService})';
}


}

/// @nodoc
abstract mixin class $PlanChairCopyWith<$Res>  {
  factory $PlanChairCopyWith(PlanChair value, $Res Function(PlanChair) _then) = _$PlanChairCopyWithImpl;
@useResult
$Res call({
 int id, int number, String displayName, bool inService
});




}
/// @nodoc
class _$PlanChairCopyWithImpl<$Res>
    implements $PlanChairCopyWith<$Res> {
  _$PlanChairCopyWithImpl(this._self, this._then);

  final PlanChair _self;
  final $Res Function(PlanChair) _then;

/// Create a copy of PlanChair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? displayName = null,Object? inService = null,}) {
  return _then(PlanChair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,inService: null == inService ? _self.inService : inService // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanChair].
extension PlanChairPatterns on PlanChair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanChair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanChair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanChair value)  $default,){
final _that = this;
switch (_that) {
case _PlanChair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanChair value)?  $default,){
final _that = this;
switch (_that) {
case _PlanChair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number,  String displayName,  bool inService)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanChair() when $default != null:
return $default(_that.id,_that.number,_that.displayName,_that.inService);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number,  String displayName,  bool inService)  $default,) {final _that = this;
switch (_that) {
case _PlanChair():
return $default(_that.id,_that.number,_that.displayName,_that.inService);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number,  String displayName,  bool inService)?  $default,) {final _that = this;
switch (_that) {
case _PlanChair() when $default != null:
return $default(_that.id,_that.number,_that.displayName,_that.inService);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PlanChair implements PlanChair {
  const _PlanChair({required this.id, required this.number, required this.displayName, required this.inService});
  factory _PlanChair.fromJson(Map<String, dynamic> json) => _$PlanChairFromJson(json);

@override final  int id;
@override final  int number;
@override final  String displayName;
@override final  bool inService;

/// Create a copy of PlanChair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanChairCopyWith<_PlanChair> get copyWith => __$PlanChairCopyWithImpl<_PlanChair>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanChairToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanChair&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.inService, inService) || other.inService == inService));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,displayName,inService);
}

@override
String toString() {
    return 'PlanChair(id: $id, number: $number, displayName: $displayName, inService: $inService)';
}


}

/// @nodoc
abstract mixin class _$PlanChairCopyWith<$Res> implements $PlanChairCopyWith<$Res> {
  factory _$PlanChairCopyWith(_PlanChair value, $Res Function(_PlanChair) _then) = __$PlanChairCopyWithImpl;
@override @useResult
$Res call({
 int id, int number, String displayName, bool inService
});




}
/// @nodoc
class __$PlanChairCopyWithImpl<$Res>
    implements _$PlanChairCopyWith<$Res> {
  __$PlanChairCopyWithImpl(this._self, this._then);

  final _PlanChair _self;
  final $Res Function(_PlanChair) _then;

/// Create a copy of PlanChair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? displayName = null,Object? inService = null,}) {
  return _then(_PlanChair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,inService: null == inService ? _self.inService : inService // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PlanCourse {

 int get id; String get code; String get nameAr; String get nameEn; int get studentsPerChair;
/// Create a copy of PlanCourse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanCourseCopyWith<PlanCourse> get copyWith => _$PlanCourseCopyWithImpl<PlanCourse>(this as PlanCourse, _$identity);

  /// Serializes this PlanCourse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanCourse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanCourse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.studentsPerChair, _this.studentsPerChair) || other.studentsPerChair == _this.studentsPerChair));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanCourse;
  return Object.hash(runtimeType,_this.id,_this.code,_this.nameAr,_this.nameEn,_this.studentsPerChair);
}

@override
String toString() {
  final _this = this as PlanCourse;
  return 'PlanCourse(id: ${_this.id}, code: ${_this.code}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, studentsPerChair: ${_this.studentsPerChair})';
}


}

/// @nodoc
abstract mixin class $PlanCourseCopyWith<$Res>  {
  factory $PlanCourseCopyWith(PlanCourse value, $Res Function(PlanCourse) _then) = _$PlanCourseCopyWithImpl;
@useResult
$Res call({
 int id, String code, String nameAr, String nameEn, int studentsPerChair
});




}
/// @nodoc
class _$PlanCourseCopyWithImpl<$Res>
    implements $PlanCourseCopyWith<$Res> {
  _$PlanCourseCopyWithImpl(this._self, this._then);

  final PlanCourse _self;
  final $Res Function(PlanCourse) _then;

/// Create a copy of PlanCourse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? nameAr = null,Object? nameEn = null,Object? studentsPerChair = null,}) {
  return _then(PlanCourse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,studentsPerChair: null == studentsPerChair ? _self.studentsPerChair : studentsPerChair // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanCourse].
extension PlanCoursePatterns on PlanCourse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanCourse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanCourse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanCourse value)  $default,){
final _that = this;
switch (_that) {
case _PlanCourse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanCourse value)?  $default,){
final _that = this;
switch (_that) {
case _PlanCourse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code,  String nameAr,  String nameEn,  int studentsPerChair)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanCourse() when $default != null:
return $default(_that.id,_that.code,_that.nameAr,_that.nameEn,_that.studentsPerChair);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code,  String nameAr,  String nameEn,  int studentsPerChair)  $default,) {final _that = this;
switch (_that) {
case _PlanCourse():
return $default(_that.id,_that.code,_that.nameAr,_that.nameEn,_that.studentsPerChair);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code,  String nameAr,  String nameEn,  int studentsPerChair)?  $default,) {final _that = this;
switch (_that) {
case _PlanCourse() when $default != null:
return $default(_that.id,_that.code,_that.nameAr,_that.nameEn,_that.studentsPerChair);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PlanCourse implements PlanCourse {
  const _PlanCourse({required this.id, required this.code, required this.nameAr, required this.nameEn, required this.studentsPerChair});
  factory _PlanCourse.fromJson(Map<String, dynamic> json) => _$PlanCourseFromJson(json);

@override final  int id;
@override final  String code;
@override final  String nameAr;
@override final  String nameEn;
@override final  int studentsPerChair;

/// Create a copy of PlanCourse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanCourseCopyWith<_PlanCourse> get copyWith => __$PlanCourseCopyWithImpl<_PlanCourse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanCourseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanCourse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.studentsPerChair, studentsPerChair) || other.studentsPerChair == studentsPerChair));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,nameAr,nameEn,studentsPerChair);
}

@override
String toString() {
    return 'PlanCourse(id: $id, code: $code, nameAr: $nameAr, nameEn: $nameEn, studentsPerChair: $studentsPerChair)';
}


}

/// @nodoc
abstract mixin class _$PlanCourseCopyWith<$Res> implements $PlanCourseCopyWith<$Res> {
  factory _$PlanCourseCopyWith(_PlanCourse value, $Res Function(_PlanCourse) _then) = __$PlanCourseCopyWithImpl;
@override @useResult
$Res call({
 int id, String code, String nameAr, String nameEn, int studentsPerChair
});




}
/// @nodoc
class __$PlanCourseCopyWithImpl<$Res>
    implements _$PlanCourseCopyWith<$Res> {
  __$PlanCourseCopyWithImpl(this._self, this._then);

  final _PlanCourse _self;
  final $Res Function(_PlanCourse) _then;

/// Create a copy of PlanCourse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? nameAr = null,Object? nameEn = null,Object? studentsPerChair = null,}) {
  return _then(_PlanCourse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,studentsPerChair: null == studentsPerChair ? _self.studentsPerChair : studentsPerChair // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DayCell {

 int get sessionId; int get chairId; int get courseId; List<DayStudent> get students;
/// Create a copy of DayCell
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayCellCopyWith<DayCell> get copyWith => _$DayCellCopyWithImpl<DayCell>(this as DayCell, _$identity);

  /// Serializes this DayCell to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayCell;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayCell&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&const DeepCollectionEquality().equals(other.students, _this.students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayCell;
  return Object.hash(runtimeType,_this.sessionId,_this.chairId,_this.courseId,const DeepCollectionEquality().hash(_this.students));
}

@override
String toString() {
  final _this = this as DayCell;
  return 'DayCell(sessionId: ${_this.sessionId}, chairId: ${_this.chairId}, courseId: ${_this.courseId}, students: ${_this.students})';
}


}

/// @nodoc
abstract mixin class $DayCellCopyWith<$Res>  {
  factory $DayCellCopyWith(DayCell value, $Res Function(DayCell) _then) = _$DayCellCopyWithImpl;
@useResult
$Res call({
 int sessionId, int chairId, int courseId, List<DayStudent> students
});




}
/// @nodoc
class _$DayCellCopyWithImpl<$Res>
    implements $DayCellCopyWith<$Res> {
  _$DayCellCopyWithImpl(this._self, this._then);

  final DayCell _self;
  final $Res Function(DayCell) _then;

/// Create a copy of DayCell
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? chairId = null,Object? courseId = null,Object? students = null,}) {
  return _then(DayCell(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<DayStudent>,
  ));
}

}


/// Adds pattern-matching-related methods to [DayCell].
extension DayCellPatterns on DayCell {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayCell value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayCell() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayCell value)  $default,){
final _that = this;
switch (_that) {
case _DayCell():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayCell value)?  $default,){
final _that = this;
switch (_that) {
case _DayCell() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sessionId,  int chairId,  int courseId,  List<DayStudent> students)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayCell() when $default != null:
return $default(_that.sessionId,_that.chairId,_that.courseId,_that.students);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sessionId,  int chairId,  int courseId,  List<DayStudent> students)  $default,) {final _that = this;
switch (_that) {
case _DayCell():
return $default(_that.sessionId,_that.chairId,_that.courseId,_that.students);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sessionId,  int chairId,  int courseId,  List<DayStudent> students)?  $default,) {final _that = this;
switch (_that) {
case _DayCell() when $default != null:
return $default(_that.sessionId,_that.chairId,_that.courseId,_that.students);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _DayCell implements DayCell {
  const _DayCell({required this.sessionId, required this.chairId, required this.courseId, required  List<DayStudent> students}): _students = students;
  factory _DayCell.fromJson(Map<String, dynamic> json) => _$DayCellFromJson(json);

@override final  int sessionId;
@override final  int chairId;
@override final  int courseId;
 final  List<DayStudent> _students;
@override List<DayStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}


/// Create a copy of DayCell
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayCellCopyWith<_DayCell> get copyWith => __$DayCellCopyWithImpl<_DayCell>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayCellToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayCell&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&const DeepCollectionEquality().equals(other.students, _students));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,chairId,courseId,const DeepCollectionEquality().hash(_students));
}

@override
String toString() {
    return 'DayCell(sessionId: $sessionId, chairId: $chairId, courseId: $courseId, students: $students)';
}


}

/// @nodoc
abstract mixin class _$DayCellCopyWith<$Res> implements $DayCellCopyWith<$Res> {
  factory _$DayCellCopyWith(_DayCell value, $Res Function(_DayCell) _then) = __$DayCellCopyWithImpl;
@override @useResult
$Res call({
 int sessionId, int chairId, int courseId, List<DayStudent> students
});




}
/// @nodoc
class __$DayCellCopyWithImpl<$Res>
    implements _$DayCellCopyWith<$Res> {
  __$DayCellCopyWithImpl(this._self, this._then);

  final _DayCell _self;
  final $Res Function(_DayCell) _then;

/// Create a copy of DayCell
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? chairId = null,Object? courseId = null,Object? students = null,}) {
  return _then(_DayCell(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<DayStudent>,
  ));
}


}


/// @nodoc
mixin _$DayStudent {

 int get assignmentId; int get studentId; String get nameAr; String get nameEn; String? get universityId; bool? get present;
/// Create a copy of DayStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayStudentCopyWith<DayStudent> get copyWith => _$DayStudentCopyWithImpl<DayStudent>(this as DayStudent, _$identity);

  /// Serializes this DayStudent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayStudent&&(identical(other.assignmentId, _this.assignmentId) || other.assignmentId == _this.assignmentId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.universityId, _this.universityId) || other.universityId == _this.universityId)&&(identical(other.present, _this.present) || other.present == _this.present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayStudent;
  return Object.hash(runtimeType,_this.assignmentId,_this.studentId,_this.nameAr,_this.nameEn,_this.universityId,_this.present);
}

@override
String toString() {
  final _this = this as DayStudent;
  return 'DayStudent(assignmentId: ${_this.assignmentId}, studentId: ${_this.studentId}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, universityId: ${_this.universityId}, present: ${_this.present})';
}


}

/// @nodoc
abstract mixin class $DayStudentCopyWith<$Res>  {
  factory $DayStudentCopyWith(DayStudent value, $Res Function(DayStudent) _then) = _$DayStudentCopyWithImpl;
@useResult
$Res call({
 int assignmentId, int studentId, String nameAr, String nameEn, String? universityId, bool? present
});




}
/// @nodoc
class _$DayStudentCopyWithImpl<$Res>
    implements $DayStudentCopyWith<$Res> {
  _$DayStudentCopyWithImpl(this._self, this._then);

  final DayStudent _self;
  final $Res Function(DayStudent) _then;

/// Create a copy of DayStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? assignmentId = null,Object? studentId = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? present = freezed,}) {
  return _then(DayStudent(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [DayStudent].
extension DayStudentPatterns on DayStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayStudent value)  $default,){
final _that = this;
switch (_that) {
case _DayStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayStudent value)?  $default,){
final _that = this;
switch (_that) {
case _DayStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int assignmentId,  int studentId,  String nameAr,  String nameEn,  String? universityId,  bool? present)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayStudent() when $default != null:
return $default(_that.assignmentId,_that.studentId,_that.nameAr,_that.nameEn,_that.universityId,_that.present);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int assignmentId,  int studentId,  String nameAr,  String nameEn,  String? universityId,  bool? present)  $default,) {final _that = this;
switch (_that) {
case _DayStudent():
return $default(_that.assignmentId,_that.studentId,_that.nameAr,_that.nameEn,_that.universityId,_that.present);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int assignmentId,  int studentId,  String nameAr,  String nameEn,  String? universityId,  bool? present)?  $default,) {final _that = this;
switch (_that) {
case _DayStudent() when $default != null:
return $default(_that.assignmentId,_that.studentId,_that.nameAr,_that.nameEn,_that.universityId,_that.present);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _DayStudent implements DayStudent {
  const _DayStudent({required this.assignmentId, required this.studentId, required this.nameAr, required this.nameEn, required this.universityId, required this.present});
  factory _DayStudent.fromJson(Map<String, dynamic> json) => _$DayStudentFromJson(json);

@override final  int assignmentId;
@override final  int studentId;
@override final  String nameAr;
@override final  String nameEn;
@override final  String? universityId;
@override final  bool? present;

/// Create a copy of DayStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayStudentCopyWith<_DayStudent> get copyWith => __$DayStudentCopyWithImpl<_DayStudent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayStudentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayStudent&&(identical(other.assignmentId, assignmentId) || other.assignmentId == assignmentId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.present, present) || other.present == present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,assignmentId,studentId,nameAr,nameEn,universityId,present);
}

@override
String toString() {
    return 'DayStudent(assignmentId: $assignmentId, studentId: $studentId, nameAr: $nameAr, nameEn: $nameEn, universityId: $universityId, present: $present)';
}


}

/// @nodoc
abstract mixin class _$DayStudentCopyWith<$Res> implements $DayStudentCopyWith<$Res> {
  factory _$DayStudentCopyWith(_DayStudent value, $Res Function(_DayStudent) _then) = __$DayStudentCopyWithImpl;
@override @useResult
$Res call({
 int assignmentId, int studentId, String nameAr, String nameEn, String? universityId, bool? present
});




}
/// @nodoc
class __$DayStudentCopyWithImpl<$Res>
    implements _$DayStudentCopyWith<$Res> {
  __$DayStudentCopyWithImpl(this._self, this._then);

  final _DayStudent _self;
  final $Res Function(_DayStudent) _then;

/// Create a copy of DayStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? assignmentId = null,Object? studentId = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? present = freezed,}) {
  return _then(_DayStudent(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ChairAssignment {

 int get id;@DateOnlyConverter() DateTime get day; int get sessionId; int get clinicId; int get chairId; int get courseId; int get studentId; bool? get present;
/// Create a copy of ChairAssignment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairAssignmentCopyWith<ChairAssignment> get copyWith => _$ChairAssignmentCopyWithImpl<ChairAssignment>(this as ChairAssignment, _$identity);

  /// Serializes this ChairAssignment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairAssignment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairAssignment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.present, _this.present) || other.present == _this.present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairAssignment;
  return Object.hash(runtimeType,_this.id,_this.day,_this.sessionId,_this.clinicId,_this.chairId,_this.courseId,_this.studentId,_this.present);
}

@override
String toString() {
  final _this = this as ChairAssignment;
  return 'ChairAssignment(id: ${_this.id}, day: ${_this.day}, sessionId: ${_this.sessionId}, clinicId: ${_this.clinicId}, chairId: ${_this.chairId}, courseId: ${_this.courseId}, studentId: ${_this.studentId}, present: ${_this.present})';
}


}

/// @nodoc
abstract mixin class $ChairAssignmentCopyWith<$Res>  {
  factory $ChairAssignmentCopyWith(ChairAssignment value, $Res Function(ChairAssignment) _then) = _$ChairAssignmentCopyWithImpl;
@useResult
$Res call({
 int id,@DateOnlyConverter() DateTime day, int sessionId, int clinicId, int chairId, int courseId, int studentId, bool? present
});




}
/// @nodoc
class _$ChairAssignmentCopyWithImpl<$Res>
    implements $ChairAssignmentCopyWith<$Res> {
  _$ChairAssignmentCopyWithImpl(this._self, this._then);

  final ChairAssignment _self;
  final $Res Function(ChairAssignment) _then;

/// Create a copy of ChairAssignment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? day = null,Object? sessionId = null,Object? clinicId = null,Object? chairId = null,Object? courseId = null,Object? studentId = null,Object? present = freezed,}) {
  return _then(ChairAssignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairAssignment].
extension ChairAssignmentPatterns on ChairAssignment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairAssignment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairAssignment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairAssignment value)  $default,){
final _that = this;
switch (_that) {
case _ChairAssignment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairAssignment value)?  $default,){
final _that = this;
switch (_that) {
case _ChairAssignment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @DateOnlyConverter()  DateTime day,  int sessionId,  int clinicId,  int chairId,  int courseId,  int studentId,  bool? present)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairAssignment() when $default != null:
return $default(_that.id,_that.day,_that.sessionId,_that.clinicId,_that.chairId,_that.courseId,_that.studentId,_that.present);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @DateOnlyConverter()  DateTime day,  int sessionId,  int clinicId,  int chairId,  int courseId,  int studentId,  bool? present)  $default,) {final _that = this;
switch (_that) {
case _ChairAssignment():
return $default(_that.id,_that.day,_that.sessionId,_that.clinicId,_that.chairId,_that.courseId,_that.studentId,_that.present);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @DateOnlyConverter()  DateTime day,  int sessionId,  int clinicId,  int chairId,  int courseId,  int studentId,  bool? present)?  $default,) {final _that = this;
switch (_that) {
case _ChairAssignment() when $default != null:
return $default(_that.id,_that.day,_that.sessionId,_that.clinicId,_that.chairId,_that.courseId,_that.studentId,_that.present);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ChairAssignment implements ChairAssignment {
  const _ChairAssignment({required this.id, @DateOnlyConverter() required this.day, required this.sessionId, required this.clinicId, required this.chairId, required this.courseId, required this.studentId, required this.present});
  factory _ChairAssignment.fromJson(Map<String, dynamic> json) => _$ChairAssignmentFromJson(json);

@override final  int id;
@override@DateOnlyConverter() final  DateTime day;
@override final  int sessionId;
@override final  int clinicId;
@override final  int chairId;
@override final  int courseId;
@override final  int studentId;
@override final  bool? present;

/// Create a copy of ChairAssignment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairAssignmentCopyWith<_ChairAssignment> get copyWith => __$ChairAssignmentCopyWithImpl<_ChairAssignment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairAssignmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairAssignment&&(identical(other.id, id) || other.id == id)&&(identical(other.day, day) || other.day == day)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.present, present) || other.present == present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,day,sessionId,clinicId,chairId,courseId,studentId,present);
}

@override
String toString() {
    return 'ChairAssignment(id: $id, day: $day, sessionId: $sessionId, clinicId: $clinicId, chairId: $chairId, courseId: $courseId, studentId: $studentId, present: $present)';
}


}

/// @nodoc
abstract mixin class _$ChairAssignmentCopyWith<$Res> implements $ChairAssignmentCopyWith<$Res> {
  factory _$ChairAssignmentCopyWith(_ChairAssignment value, $Res Function(_ChairAssignment) _then) = __$ChairAssignmentCopyWithImpl;
@override @useResult
$Res call({
 int id,@DateOnlyConverter() DateTime day, int sessionId, int clinicId, int chairId, int courseId, int studentId, bool? present
});




}
/// @nodoc
class __$ChairAssignmentCopyWithImpl<$Res>
    implements _$ChairAssignmentCopyWith<$Res> {
  __$ChairAssignmentCopyWithImpl(this._self, this._then);

  final _ChairAssignment _self;
  final $Res Function(_ChairAssignment) _then;

/// Create a copy of ChairAssignment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? day = null,Object? sessionId = null,Object? clinicId = null,Object? chairId = null,Object? courseId = null,Object? studentId = null,Object? present = freezed,}) {
  return _then(_ChairAssignment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,present: freezed == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$AttendanceRequest {

 List<AttendanceMark> get marks;
/// Create a copy of AttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceRequestCopyWith<AttendanceRequest> get copyWith => _$AttendanceRequestCopyWithImpl<AttendanceRequest>(this as AttendanceRequest, _$identity);

  /// Serializes this AttendanceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AttendanceRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceRequest&&const DeepCollectionEquality().equals(other.marks, _this.marks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttendanceRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.marks));
}

@override
String toString() {
  final _this = this as AttendanceRequest;
  return 'AttendanceRequest(marks: ${_this.marks})';
}


}

/// @nodoc
abstract mixin class $AttendanceRequestCopyWith<$Res>  {
  factory $AttendanceRequestCopyWith(AttendanceRequest value, $Res Function(AttendanceRequest) _then) = _$AttendanceRequestCopyWithImpl;
@useResult
$Res call({
 List<AttendanceMark> marks
});




}
/// @nodoc
class _$AttendanceRequestCopyWithImpl<$Res>
    implements $AttendanceRequestCopyWith<$Res> {
  _$AttendanceRequestCopyWithImpl(this._self, this._then);

  final AttendanceRequest _self;
  final $Res Function(AttendanceRequest) _then;

/// Create a copy of AttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marks = null,}) {
  return _then(AttendanceRequest(
marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<AttendanceMark>,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceRequest].
extension AttendanceRequestPatterns on AttendanceRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceRequest value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AttendanceMark> marks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceRequest() when $default != null:
return $default(_that.marks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AttendanceMark> marks)  $default,) {final _that = this;
switch (_that) {
case _AttendanceRequest():
return $default(_that.marks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AttendanceMark> marks)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceRequest() when $default != null:
return $default(_that.marks);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _AttendanceRequest implements AttendanceRequest {
  const _AttendanceRequest({required  List<AttendanceMark> marks}): _marks = marks;
  factory _AttendanceRequest.fromJson(Map<String, dynamic> json) => _$AttendanceRequestFromJson(json);

 final  List<AttendanceMark> _marks;
@override List<AttendanceMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}


/// Create a copy of AttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceRequestCopyWith<_AttendanceRequest> get copyWith => __$AttendanceRequestCopyWithImpl<_AttendanceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceRequest&&const DeepCollectionEquality().equals(other.marks, _marks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_marks));
}

@override
String toString() {
    return 'AttendanceRequest(marks: $marks)';
}


}

/// @nodoc
abstract mixin class _$AttendanceRequestCopyWith<$Res> implements $AttendanceRequestCopyWith<$Res> {
  factory _$AttendanceRequestCopyWith(_AttendanceRequest value, $Res Function(_AttendanceRequest) _then) = __$AttendanceRequestCopyWithImpl;
@override @useResult
$Res call({
 List<AttendanceMark> marks
});




}
/// @nodoc
class __$AttendanceRequestCopyWithImpl<$Res>
    implements _$AttendanceRequestCopyWith<$Res> {
  __$AttendanceRequestCopyWithImpl(this._self, this._then);

  final _AttendanceRequest _self;
  final $Res Function(_AttendanceRequest) _then;

/// Create a copy of AttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marks = null,}) {
  return _then(_AttendanceRequest(
marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<AttendanceMark>,
  ));
}


}


/// @nodoc
mixin _$AttendanceMark {

 int get assignmentId; bool get present;
/// Create a copy of AttendanceMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMarkCopyWith<AttendanceMark> get copyWith => _$AttendanceMarkCopyWithImpl<AttendanceMark>(this as AttendanceMark, _$identity);

  /// Serializes this AttendanceMark to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AttendanceMark;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMark&&(identical(other.assignmentId, _this.assignmentId) || other.assignmentId == _this.assignmentId)&&(identical(other.present, _this.present) || other.present == _this.present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttendanceMark;
  return Object.hash(runtimeType,_this.assignmentId,_this.present);
}

@override
String toString() {
  final _this = this as AttendanceMark;
  return 'AttendanceMark(assignmentId: ${_this.assignmentId}, present: ${_this.present})';
}


}

/// @nodoc
abstract mixin class $AttendanceMarkCopyWith<$Res>  {
  factory $AttendanceMarkCopyWith(AttendanceMark value, $Res Function(AttendanceMark) _then) = _$AttendanceMarkCopyWithImpl;
@useResult
$Res call({
 int assignmentId, bool present
});




}
/// @nodoc
class _$AttendanceMarkCopyWithImpl<$Res>
    implements $AttendanceMarkCopyWith<$Res> {
  _$AttendanceMarkCopyWithImpl(this._self, this._then);

  final AttendanceMark _self;
  final $Res Function(AttendanceMark) _then;

/// Create a copy of AttendanceMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? assignmentId = null,Object? present = null,}) {
  return _then(AttendanceMark(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,present: null == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendanceMark].
extension AttendanceMarkPatterns on AttendanceMark {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendanceMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendanceMark() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendanceMark value)  $default,){
final _that = this;
switch (_that) {
case _AttendanceMark():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendanceMark value)?  $default,){
final _that = this;
switch (_that) {
case _AttendanceMark() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int assignmentId,  bool present)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendanceMark() when $default != null:
return $default(_that.assignmentId,_that.present);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int assignmentId,  bool present)  $default,) {final _that = this;
switch (_that) {
case _AttendanceMark():
return $default(_that.assignmentId,_that.present);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int assignmentId,  bool present)?  $default,) {final _that = this;
switch (_that) {
case _AttendanceMark() when $default != null:
return $default(_that.assignmentId,_that.present);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _AttendanceMark implements AttendanceMark {
  const _AttendanceMark({required this.assignmentId, required this.present});
  factory _AttendanceMark.fromJson(Map<String, dynamic> json) => _$AttendanceMarkFromJson(json);

@override final  int assignmentId;
@override final  bool present;

/// Create a copy of AttendanceMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMarkCopyWith<_AttendanceMark> get copyWith => __$AttendanceMarkCopyWithImpl<_AttendanceMark>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceMarkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMark&&(identical(other.assignmentId, assignmentId) || other.assignmentId == assignmentId)&&(identical(other.present, present) || other.present == present));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,assignmentId,present);
}

@override
String toString() {
    return 'AttendanceMark(assignmentId: $assignmentId, present: $present)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMarkCopyWith<$Res> implements $AttendanceMarkCopyWith<$Res> {
  factory _$AttendanceMarkCopyWith(_AttendanceMark value, $Res Function(_AttendanceMark) _then) = __$AttendanceMarkCopyWithImpl;
@override @useResult
$Res call({
 int assignmentId, bool present
});




}
/// @nodoc
class __$AttendanceMarkCopyWithImpl<$Res>
    implements _$AttendanceMarkCopyWith<$Res> {
  __$AttendanceMarkCopyWithImpl(this._self, this._then);

  final _AttendanceMark _self;
  final $Res Function(_AttendanceMark) _then;

/// Create a copy of AttendanceMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? assignmentId = null,Object? present = null,}) {
  return _then(_AttendanceMark(
assignmentId: null == assignmentId ? _self.assignmentId : assignmentId // ignore: cast_nullable_to_non_nullable
as int,present: null == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MoveRequest {

 int get chairId;
/// Create a copy of MoveRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoveRequestCopyWith<MoveRequest> get copyWith => _$MoveRequestCopyWithImpl<MoveRequest>(this as MoveRequest, _$identity);

  /// Serializes this MoveRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MoveRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoveRequest&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MoveRequest;
  return Object.hash(runtimeType,_this.chairId);
}

@override
String toString() {
  final _this = this as MoveRequest;
  return 'MoveRequest(chairId: ${_this.chairId})';
}


}

/// @nodoc
abstract mixin class $MoveRequestCopyWith<$Res>  {
  factory $MoveRequestCopyWith(MoveRequest value, $Res Function(MoveRequest) _then) = _$MoveRequestCopyWithImpl;
@useResult
$Res call({
 int chairId
});




}
/// @nodoc
class _$MoveRequestCopyWithImpl<$Res>
    implements $MoveRequestCopyWith<$Res> {
  _$MoveRequestCopyWithImpl(this._self, this._then);

  final MoveRequest _self;
  final $Res Function(MoveRequest) _then;

/// Create a copy of MoveRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chairId = null,}) {
  return _then(MoveRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MoveRequest].
extension MoveRequestPatterns on MoveRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoveRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoveRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoveRequest value)  $default,){
final _that = this;
switch (_that) {
case _MoveRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoveRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MoveRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int chairId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoveRequest() when $default != null:
return $default(_that.chairId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int chairId)  $default,) {final _that = this;
switch (_that) {
case _MoveRequest():
return $default(_that.chairId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int chairId)?  $default,) {final _that = this;
switch (_that) {
case _MoveRequest() when $default != null:
return $default(_that.chairId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _MoveRequest implements MoveRequest {
  const _MoveRequest({required this.chairId});
  factory _MoveRequest.fromJson(Map<String, dynamic> json) => _$MoveRequestFromJson(json);

@override final  int chairId;

/// Create a copy of MoveRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoveRequestCopyWith<_MoveRequest> get copyWith => __$MoveRequestCopyWithImpl<_MoveRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoveRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoveRequest&&(identical(other.chairId, chairId) || other.chairId == chairId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chairId);
}

@override
String toString() {
    return 'MoveRequest(chairId: $chairId)';
}


}

/// @nodoc
abstract mixin class _$MoveRequestCopyWith<$Res> implements $MoveRequestCopyWith<$Res> {
  factory _$MoveRequestCopyWith(_MoveRequest value, $Res Function(_MoveRequest) _then) = __$MoveRequestCopyWithImpl;
@override @useResult
$Res call({
 int chairId
});




}
/// @nodoc
class __$MoveRequestCopyWithImpl<$Res>
    implements _$MoveRequestCopyWith<$Res> {
  __$MoveRequestCopyWithImpl(this._self, this._then);

  final _MoveRequest _self;
  final $Res Function(_MoveRequest) _then;

/// Create a copy of MoveRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chairId = null,}) {
  return _then(_MoveRequest(
chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ClinicNow {

 int get id; String get number; String get nameAr; String get nameEn; int get layoutRows; int get layoutCols; bool get closed; int? get sessionId; String get sessionNameAr; String get sessionNameEn; Map<String, int> get counts; List<ChairNow> get chairs;
/// Create a copy of ClinicNow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClinicNowCopyWith<ClinicNow> get copyWith => _$ClinicNowCopyWithImpl<ClinicNow>(this as ClinicNow, _$identity);

  /// Serializes this ClinicNow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClinicNow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClinicNow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.layoutRows, _this.layoutRows) || other.layoutRows == _this.layoutRows)&&(identical(other.layoutCols, _this.layoutCols) || other.layoutCols == _this.layoutCols)&&(identical(other.closed, _this.closed) || other.closed == _this.closed)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.sessionNameAr, _this.sessionNameAr) || other.sessionNameAr == _this.sessionNameAr)&&(identical(other.sessionNameEn, _this.sessionNameEn) || other.sessionNameEn == _this.sessionNameEn)&&const DeepCollectionEquality().equals(other.counts, _this.counts)&&const DeepCollectionEquality().equals(other.chairs, _this.chairs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClinicNow;
  return Object.hash(runtimeType,_this.id,_this.number,_this.nameAr,_this.nameEn,_this.layoutRows,_this.layoutCols,_this.closed,_this.sessionId,_this.sessionNameAr,_this.sessionNameEn,const DeepCollectionEquality().hash(_this.counts),const DeepCollectionEquality().hash(_this.chairs));
}

@override
String toString() {
  final _this = this as ClinicNow;
  return 'ClinicNow(id: ${_this.id}, number: ${_this.number}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, layoutRows: ${_this.layoutRows}, layoutCols: ${_this.layoutCols}, closed: ${_this.closed}, sessionId: ${_this.sessionId}, sessionNameAr: ${_this.sessionNameAr}, sessionNameEn: ${_this.sessionNameEn}, counts: ${_this.counts}, chairs: ${_this.chairs})';
}


}

/// @nodoc
abstract mixin class $ClinicNowCopyWith<$Res>  {
  factory $ClinicNowCopyWith(ClinicNow value, $Res Function(ClinicNow) _then) = _$ClinicNowCopyWithImpl;
@useResult
$Res call({
 int id, String number, String nameAr, String nameEn, int layoutRows, int layoutCols, bool closed, int? sessionId, String sessionNameAr, String sessionNameEn, Map<String, int> counts, List<ChairNow> chairs
});




}
/// @nodoc
class _$ClinicNowCopyWithImpl<$Res>
    implements $ClinicNowCopyWith<$Res> {
  _$ClinicNowCopyWithImpl(this._self, this._then);

  final ClinicNow _self;
  final $Res Function(ClinicNow) _then;

/// Create a copy of ClinicNow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? nameAr = null,Object? nameEn = null,Object? layoutRows = null,Object? layoutCols = null,Object? closed = null,Object? sessionId = freezed,Object? sessionNameAr = null,Object? sessionNameEn = null,Object? counts = null,Object? chairs = null,}) {
  return _then(ClinicNow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,layoutRows: null == layoutRows ? _self.layoutRows : layoutRows // ignore: cast_nullable_to_non_nullable
as int,layoutCols: null == layoutCols ? _self.layoutCols : layoutCols // ignore: cast_nullable_to_non_nullable
as int,closed: null == closed ? _self.closed : closed // ignore: cast_nullable_to_non_nullable
as bool,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int?,sessionNameAr: null == sessionNameAr ? _self.sessionNameAr : sessionNameAr // ignore: cast_nullable_to_non_nullable
as String,sessionNameEn: null == sessionNameEn ? _self.sessionNameEn : sessionNameEn // ignore: cast_nullable_to_non_nullable
as String,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,chairs: null == chairs ? _self.chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<ChairNow>,
  ));
}

}


/// Adds pattern-matching-related methods to [ClinicNow].
extension ClinicNowPatterns on ClinicNow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClinicNow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClinicNow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClinicNow value)  $default,){
final _that = this;
switch (_that) {
case _ClinicNow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClinicNow value)?  $default,){
final _that = this;
switch (_that) {
case _ClinicNow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String number,  String nameAr,  String nameEn,  int layoutRows,  int layoutCols,  bool closed,  int? sessionId,  String sessionNameAr,  String sessionNameEn,  Map<String, int> counts,  List<ChairNow> chairs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClinicNow() when $default != null:
return $default(_that.id,_that.number,_that.nameAr,_that.nameEn,_that.layoutRows,_that.layoutCols,_that.closed,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.counts,_that.chairs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String number,  String nameAr,  String nameEn,  int layoutRows,  int layoutCols,  bool closed,  int? sessionId,  String sessionNameAr,  String sessionNameEn,  Map<String, int> counts,  List<ChairNow> chairs)  $default,) {final _that = this;
switch (_that) {
case _ClinicNow():
return $default(_that.id,_that.number,_that.nameAr,_that.nameEn,_that.layoutRows,_that.layoutCols,_that.closed,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.counts,_that.chairs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String number,  String nameAr,  String nameEn,  int layoutRows,  int layoutCols,  bool closed,  int? sessionId,  String sessionNameAr,  String sessionNameEn,  Map<String, int> counts,  List<ChairNow> chairs)?  $default,) {final _that = this;
switch (_that) {
case _ClinicNow() when $default != null:
return $default(_that.id,_that.number,_that.nameAr,_that.nameEn,_that.layoutRows,_that.layoutCols,_that.closed,_that.sessionId,_that.sessionNameAr,_that.sessionNameEn,_that.counts,_that.chairs);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ClinicNow implements ClinicNow {
  const _ClinicNow({required this.id, required this.number, required this.nameAr, required this.nameEn, required this.layoutRows, required this.layoutCols, required this.closed, required this.sessionId, required this.sessionNameAr, required this.sessionNameEn, required  Map<String, int> counts, required  List<ChairNow> chairs}): _counts = counts,_chairs = chairs;
  factory _ClinicNow.fromJson(Map<String, dynamic> json) => _$ClinicNowFromJson(json);

@override final  int id;
@override final  String number;
@override final  String nameAr;
@override final  String nameEn;
@override final  int layoutRows;
@override final  int layoutCols;
@override final  bool closed;
@override final  int? sessionId;
@override final  String sessionNameAr;
@override final  String sessionNameEn;
 final  Map<String, int> _counts;
@override Map<String, int> get counts {
  if (_counts is EqualUnmodifiableMapView) return _counts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_counts);
}

 final  List<ChairNow> _chairs;
@override List<ChairNow> get chairs {
  if (_chairs is EqualUnmodifiableListView) return _chairs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chairs);
}


/// Create a copy of ClinicNow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClinicNowCopyWith<_ClinicNow> get copyWith => __$ClinicNowCopyWithImpl<_ClinicNow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClinicNowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClinicNow&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.layoutRows, layoutRows) || other.layoutRows == layoutRows)&&(identical(other.layoutCols, layoutCols) || other.layoutCols == layoutCols)&&(identical(other.closed, closed) || other.closed == closed)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.sessionNameAr, sessionNameAr) || other.sessionNameAr == sessionNameAr)&&(identical(other.sessionNameEn, sessionNameEn) || other.sessionNameEn == sessionNameEn)&&const DeepCollectionEquality().equals(other.counts, _counts)&&const DeepCollectionEquality().equals(other.chairs, _chairs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,nameAr,nameEn,layoutRows,layoutCols,closed,sessionId,sessionNameAr,sessionNameEn,const DeepCollectionEquality().hash(_counts),const DeepCollectionEquality().hash(_chairs));
}

@override
String toString() {
    return 'ClinicNow(id: $id, number: $number, nameAr: $nameAr, nameEn: $nameEn, layoutRows: $layoutRows, layoutCols: $layoutCols, closed: $closed, sessionId: $sessionId, sessionNameAr: $sessionNameAr, sessionNameEn: $sessionNameEn, counts: $counts, chairs: $chairs)';
}


}

/// @nodoc
abstract mixin class _$ClinicNowCopyWith<$Res> implements $ClinicNowCopyWith<$Res> {
  factory _$ClinicNowCopyWith(_ClinicNow value, $Res Function(_ClinicNow) _then) = __$ClinicNowCopyWithImpl;
@override @useResult
$Res call({
 int id, String number, String nameAr, String nameEn, int layoutRows, int layoutCols, bool closed, int? sessionId, String sessionNameAr, String sessionNameEn, Map<String, int> counts, List<ChairNow> chairs
});




}
/// @nodoc
class __$ClinicNowCopyWithImpl<$Res>
    implements _$ClinicNowCopyWith<$Res> {
  __$ClinicNowCopyWithImpl(this._self, this._then);

  final _ClinicNow _self;
  final $Res Function(_ClinicNow) _then;

/// Create a copy of ClinicNow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? nameAr = null,Object? nameEn = null,Object? layoutRows = null,Object? layoutCols = null,Object? closed = null,Object? sessionId = freezed,Object? sessionNameAr = null,Object? sessionNameEn = null,Object? counts = null,Object? chairs = null,}) {
  return _then(_ClinicNow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,layoutRows: null == layoutRows ? _self.layoutRows : layoutRows // ignore: cast_nullable_to_non_nullable
as int,layoutCols: null == layoutCols ? _self.layoutCols : layoutCols // ignore: cast_nullable_to_non_nullable
as int,closed: null == closed ? _self.closed : closed // ignore: cast_nullable_to_non_nullable
as bool,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int?,sessionNameAr: null == sessionNameAr ? _self.sessionNameAr : sessionNameAr // ignore: cast_nullable_to_non_nullable
as String,sessionNameEn: null == sessionNameEn ? _self.sessionNameEn : sessionNameEn // ignore: cast_nullable_to_non_nullable
as String,counts: null == counts ? _self._counts : counts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,chairs: null == chairs ? _self._chairs : chairs // ignore: cast_nullable_to_non_nullable
as List<ChairNow>,
  ));
}


}


/// @nodoc
mixin _$ChairNow {

 int get id; int get number; String get label; String get displayName;@JsonKey(unknownEnumValue: ChairState.unknown) ChairState get state; int? get layoutRow; int? get layoutCol; List<BoardStudent> get students; DateTime? get seatedAt; String get seatedByNameAr; String get seatedByNameEn; String get statusReason; DateTime? get statusSince; int? get ticketId; String get faultNameAr; String get faultNameEn;
/// Create a copy of ChairNow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChairNowCopyWith<ChairNow> get copyWith => _$ChairNowCopyWithImpl<ChairNow>(this as ChairNow, _$identity);

  /// Serializes this ChairNow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChairNow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChairNow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.layoutRow, _this.layoutRow) || other.layoutRow == _this.layoutRow)&&(identical(other.layoutCol, _this.layoutCol) || other.layoutCol == _this.layoutCol)&&const DeepCollectionEquality().equals(other.students, _this.students)&&(identical(other.seatedAt, _this.seatedAt) || other.seatedAt == _this.seatedAt)&&(identical(other.seatedByNameAr, _this.seatedByNameAr) || other.seatedByNameAr == _this.seatedByNameAr)&&(identical(other.seatedByNameEn, _this.seatedByNameEn) || other.seatedByNameEn == _this.seatedByNameEn)&&(identical(other.statusReason, _this.statusReason) || other.statusReason == _this.statusReason)&&(identical(other.statusSince, _this.statusSince) || other.statusSince == _this.statusSince)&&(identical(other.ticketId, _this.ticketId) || other.ticketId == _this.ticketId)&&(identical(other.faultNameAr, _this.faultNameAr) || other.faultNameAr == _this.faultNameAr)&&(identical(other.faultNameEn, _this.faultNameEn) || other.faultNameEn == _this.faultNameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChairNow;
  return Object.hash(runtimeType,_this.id,_this.number,_this.label,_this.displayName,_this.state,_this.layoutRow,_this.layoutCol,const DeepCollectionEquality().hash(_this.students),_this.seatedAt,_this.seatedByNameAr,_this.seatedByNameEn,_this.statusReason,_this.statusSince,_this.ticketId,_this.faultNameAr,_this.faultNameEn);
}

@override
String toString() {
  final _this = this as ChairNow;
  return 'ChairNow(id: ${_this.id}, number: ${_this.number}, label: ${_this.label}, displayName: ${_this.displayName}, state: ${_this.state}, layoutRow: ${_this.layoutRow}, layoutCol: ${_this.layoutCol}, students: ${_this.students}, seatedAt: ${_this.seatedAt}, seatedByNameAr: ${_this.seatedByNameAr}, seatedByNameEn: ${_this.seatedByNameEn}, statusReason: ${_this.statusReason}, statusSince: ${_this.statusSince}, ticketId: ${_this.ticketId}, faultNameAr: ${_this.faultNameAr}, faultNameEn: ${_this.faultNameEn})';
}


}

/// @nodoc
abstract mixin class $ChairNowCopyWith<$Res>  {
  factory $ChairNowCopyWith(ChairNow value, $Res Function(ChairNow) _then) = _$ChairNowCopyWithImpl;
@useResult
$Res call({
 int id, int number, String label, String displayName,@JsonKey(unknownEnumValue: ChairState.unknown) ChairState state, int? layoutRow, int? layoutCol, List<BoardStudent> students, DateTime? seatedAt, String seatedByNameAr, String seatedByNameEn, String statusReason, DateTime? statusSince, int? ticketId, String faultNameAr, String faultNameEn
});




}
/// @nodoc
class _$ChairNowCopyWithImpl<$Res>
    implements $ChairNowCopyWith<$Res> {
  _$ChairNowCopyWithImpl(this._self, this._then);

  final ChairNow _self;
  final $Res Function(ChairNow) _then;

/// Create a copy of ChairNow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? label = null,Object? displayName = null,Object? state = null,Object? layoutRow = freezed,Object? layoutCol = freezed,Object? students = null,Object? seatedAt = freezed,Object? seatedByNameAr = null,Object? seatedByNameEn = null,Object? statusReason = null,Object? statusSince = freezed,Object? ticketId = freezed,Object? faultNameAr = null,Object? faultNameEn = null,}) {
  return _then(ChairNow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ChairState,layoutRow: freezed == layoutRow ? _self.layoutRow : layoutRow // ignore: cast_nullable_to_non_nullable
as int?,layoutCol: freezed == layoutCol ? _self.layoutCol : layoutCol // ignore: cast_nullable_to_non_nullable
as int?,students: null == students ? _self.students : students // ignore: cast_nullable_to_non_nullable
as List<BoardStudent>,seatedAt: freezed == seatedAt ? _self.seatedAt : seatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,seatedByNameAr: null == seatedByNameAr ? _self.seatedByNameAr : seatedByNameAr // ignore: cast_nullable_to_non_nullable
as String,seatedByNameEn: null == seatedByNameEn ? _self.seatedByNameEn : seatedByNameEn // ignore: cast_nullable_to_non_nullable
as String,statusReason: null == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String,statusSince: freezed == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as int?,faultNameAr: null == faultNameAr ? _self.faultNameAr : faultNameAr // ignore: cast_nullable_to_non_nullable
as String,faultNameEn: null == faultNameEn ? _self.faultNameEn : faultNameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChairNow].
extension ChairNowPatterns on ChairNow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChairNow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChairNow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChairNow value)  $default,){
final _that = this;
switch (_that) {
case _ChairNow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChairNow value)?  $default,){
final _that = this;
switch (_that) {
case _ChairNow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number,  String label,  String displayName, @JsonKey(unknownEnumValue: ChairState.unknown)  ChairState state,  int? layoutRow,  int? layoutCol,  List<BoardStudent> students,  DateTime? seatedAt,  String seatedByNameAr,  String seatedByNameEn,  String statusReason,  DateTime? statusSince,  int? ticketId,  String faultNameAr,  String faultNameEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChairNow() when $default != null:
return $default(_that.id,_that.number,_that.label,_that.displayName,_that.state,_that.layoutRow,_that.layoutCol,_that.students,_that.seatedAt,_that.seatedByNameAr,_that.seatedByNameEn,_that.statusReason,_that.statusSince,_that.ticketId,_that.faultNameAr,_that.faultNameEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number,  String label,  String displayName, @JsonKey(unknownEnumValue: ChairState.unknown)  ChairState state,  int? layoutRow,  int? layoutCol,  List<BoardStudent> students,  DateTime? seatedAt,  String seatedByNameAr,  String seatedByNameEn,  String statusReason,  DateTime? statusSince,  int? ticketId,  String faultNameAr,  String faultNameEn)  $default,) {final _that = this;
switch (_that) {
case _ChairNow():
return $default(_that.id,_that.number,_that.label,_that.displayName,_that.state,_that.layoutRow,_that.layoutCol,_that.students,_that.seatedAt,_that.seatedByNameAr,_that.seatedByNameEn,_that.statusReason,_that.statusSince,_that.ticketId,_that.faultNameAr,_that.faultNameEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number,  String label,  String displayName, @JsonKey(unknownEnumValue: ChairState.unknown)  ChairState state,  int? layoutRow,  int? layoutCol,  List<BoardStudent> students,  DateTime? seatedAt,  String seatedByNameAr,  String seatedByNameEn,  String statusReason,  DateTime? statusSince,  int? ticketId,  String faultNameAr,  String faultNameEn)?  $default,) {final _that = this;
switch (_that) {
case _ChairNow() when $default != null:
return $default(_that.id,_that.number,_that.label,_that.displayName,_that.state,_that.layoutRow,_that.layoutCol,_that.students,_that.seatedAt,_that.seatedByNameAr,_that.seatedByNameEn,_that.statusReason,_that.statusSince,_that.ticketId,_that.faultNameAr,_that.faultNameEn);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ChairNow implements ChairNow {
  const _ChairNow({required this.id, required this.number, required this.label, required this.displayName, @JsonKey(unknownEnumValue: ChairState.unknown) required this.state, required this.layoutRow, required this.layoutCol, required  List<BoardStudent> students, required this.seatedAt, required this.seatedByNameAr, required this.seatedByNameEn, required this.statusReason, required this.statusSince, required this.ticketId, required this.faultNameAr, required this.faultNameEn}): _students = students;
  factory _ChairNow.fromJson(Map<String, dynamic> json) => _$ChairNowFromJson(json);

@override final  int id;
@override final  int number;
@override final  String label;
@override final  String displayName;
@override@JsonKey(unknownEnumValue: ChairState.unknown) final  ChairState state;
@override final  int? layoutRow;
@override final  int? layoutCol;
 final  List<BoardStudent> _students;
@override List<BoardStudent> get students {
  if (_students is EqualUnmodifiableListView) return _students;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_students);
}

@override final  DateTime? seatedAt;
@override final  String seatedByNameAr;
@override final  String seatedByNameEn;
@override final  String statusReason;
@override final  DateTime? statusSince;
@override final  int? ticketId;
@override final  String faultNameAr;
@override final  String faultNameEn;

/// Create a copy of ChairNow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChairNowCopyWith<_ChairNow> get copyWith => __$ChairNowCopyWithImpl<_ChairNow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChairNowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChairNow&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.label, label) || other.label == label)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.state, state) || other.state == state)&&(identical(other.layoutRow, layoutRow) || other.layoutRow == layoutRow)&&(identical(other.layoutCol, layoutCol) || other.layoutCol == layoutCol)&&const DeepCollectionEquality().equals(other.students, _students)&&(identical(other.seatedAt, seatedAt) || other.seatedAt == seatedAt)&&(identical(other.seatedByNameAr, seatedByNameAr) || other.seatedByNameAr == seatedByNameAr)&&(identical(other.seatedByNameEn, seatedByNameEn) || other.seatedByNameEn == seatedByNameEn)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.statusSince, statusSince) || other.statusSince == statusSince)&&(identical(other.ticketId, ticketId) || other.ticketId == ticketId)&&(identical(other.faultNameAr, faultNameAr) || other.faultNameAr == faultNameAr)&&(identical(other.faultNameEn, faultNameEn) || other.faultNameEn == faultNameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,label,displayName,state,layoutRow,layoutCol,const DeepCollectionEquality().hash(_students),seatedAt,seatedByNameAr,seatedByNameEn,statusReason,statusSince,ticketId,faultNameAr,faultNameEn);
}

@override
String toString() {
    return 'ChairNow(id: $id, number: $number, label: $label, displayName: $displayName, state: $state, layoutRow: $layoutRow, layoutCol: $layoutCol, students: $students, seatedAt: $seatedAt, seatedByNameAr: $seatedByNameAr, seatedByNameEn: $seatedByNameEn, statusReason: $statusReason, statusSince: $statusSince, ticketId: $ticketId, faultNameAr: $faultNameAr, faultNameEn: $faultNameEn)';
}


}

/// @nodoc
abstract mixin class _$ChairNowCopyWith<$Res> implements $ChairNowCopyWith<$Res> {
  factory _$ChairNowCopyWith(_ChairNow value, $Res Function(_ChairNow) _then) = __$ChairNowCopyWithImpl;
@override @useResult
$Res call({
 int id, int number, String label, String displayName,@JsonKey(unknownEnumValue: ChairState.unknown) ChairState state, int? layoutRow, int? layoutCol, List<BoardStudent> students, DateTime? seatedAt, String seatedByNameAr, String seatedByNameEn, String statusReason, DateTime? statusSince, int? ticketId, String faultNameAr, String faultNameEn
});




}
/// @nodoc
class __$ChairNowCopyWithImpl<$Res>
    implements _$ChairNowCopyWith<$Res> {
  __$ChairNowCopyWithImpl(this._self, this._then);

  final _ChairNow _self;
  final $Res Function(_ChairNow) _then;

/// Create a copy of ChairNow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? label = null,Object? displayName = null,Object? state = null,Object? layoutRow = freezed,Object? layoutCol = freezed,Object? students = null,Object? seatedAt = freezed,Object? seatedByNameAr = null,Object? seatedByNameEn = null,Object? statusReason = null,Object? statusSince = freezed,Object? ticketId = freezed,Object? faultNameAr = null,Object? faultNameEn = null,}) {
  return _then(_ChairNow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ChairState,layoutRow: freezed == layoutRow ? _self.layoutRow : layoutRow // ignore: cast_nullable_to_non_nullable
as int?,layoutCol: freezed == layoutCol ? _self.layoutCol : layoutCol // ignore: cast_nullable_to_non_nullable
as int?,students: null == students ? _self._students : students // ignore: cast_nullable_to_non_nullable
as List<BoardStudent>,seatedAt: freezed == seatedAt ? _self.seatedAt : seatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,seatedByNameAr: null == seatedByNameAr ? _self.seatedByNameAr : seatedByNameAr // ignore: cast_nullable_to_non_nullable
as String,seatedByNameEn: null == seatedByNameEn ? _self.seatedByNameEn : seatedByNameEn // ignore: cast_nullable_to_non_nullable
as String,statusReason: null == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String,statusSince: freezed == statusSince ? _self.statusSince : statusSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as int?,faultNameAr: null == faultNameAr ? _self.faultNameAr : faultNameAr // ignore: cast_nullable_to_non_nullable
as String,faultNameEn: null == faultNameEn ? _self.faultNameEn : faultNameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BoardStudent {

 int get id; String get nameAr; String get nameEn; String? get universityId;
/// Create a copy of BoardStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoardStudentCopyWith<BoardStudent> get copyWith => _$BoardStudentCopyWithImpl<BoardStudent>(this as BoardStudent, _$identity);

  /// Serializes this BoardStudent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoardStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoardStudent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.universityId, _this.universityId) || other.universityId == _this.universityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoardStudent;
  return Object.hash(runtimeType,_this.id,_this.nameAr,_this.nameEn,_this.universityId);
}

@override
String toString() {
  final _this = this as BoardStudent;
  return 'BoardStudent(id: ${_this.id}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, universityId: ${_this.universityId})';
}


}

/// @nodoc
abstract mixin class $BoardStudentCopyWith<$Res>  {
  factory $BoardStudentCopyWith(BoardStudent value, $Res Function(BoardStudent) _then) = _$BoardStudentCopyWithImpl;
@useResult
$Res call({
 int id, String nameAr, String nameEn, String? universityId
});




}
/// @nodoc
class _$BoardStudentCopyWithImpl<$Res>
    implements $BoardStudentCopyWith<$Res> {
  _$BoardStudentCopyWithImpl(this._self, this._then);

  final BoardStudent _self;
  final $Res Function(BoardStudent) _then;

/// Create a copy of BoardStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,}) {
  return _then(BoardStudent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BoardStudent].
extension BoardStudentPatterns on BoardStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoardStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoardStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoardStudent value)  $default,){
final _that = this;
switch (_that) {
case _BoardStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoardStudent value)?  $default,){
final _that = this;
switch (_that) {
case _BoardStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String? universityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoardStudent() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String? universityId)  $default,) {final _that = this;
switch (_that) {
case _BoardStudent():
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String nameAr,  String nameEn,  String? universityId)?  $default,) {final _that = this;
switch (_that) {
case _BoardStudent() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _BoardStudent implements BoardStudent {
  const _BoardStudent({required this.id, required this.nameAr, required this.nameEn, required this.universityId});
  factory _BoardStudent.fromJson(Map<String, dynamic> json) => _$BoardStudentFromJson(json);

@override final  int id;
@override final  String nameAr;
@override final  String nameEn;
@override final  String? universityId;

/// Create a copy of BoardStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoardStudentCopyWith<_BoardStudent> get copyWith => __$BoardStudentCopyWithImpl<_BoardStudent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoardStudentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoardStudent&&(identical(other.id, id) || other.id == id)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.universityId, universityId) || other.universityId == universityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameAr,nameEn,universityId);
}

@override
String toString() {
    return 'BoardStudent(id: $id, nameAr: $nameAr, nameEn: $nameEn, universityId: $universityId)';
}


}

/// @nodoc
abstract mixin class _$BoardStudentCopyWith<$Res> implements $BoardStudentCopyWith<$Res> {
  factory _$BoardStudentCopyWith(_BoardStudent value, $Res Function(_BoardStudent) _then) = __$BoardStudentCopyWithImpl;
@override @useResult
$Res call({
 int id, String nameAr, String nameEn, String? universityId
});




}
/// @nodoc
class __$BoardStudentCopyWithImpl<$Res>
    implements _$BoardStudentCopyWith<$Res> {
  __$BoardStudentCopyWithImpl(this._self, this._then);

  final _BoardStudent _self;
  final $Res Function(_BoardStudent) _then;

/// Create a copy of BoardStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,}) {
  return _then(_BoardStudent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SeatableStudent {

 int get id; String get nameAr; String get nameEn; String? get universityId; bool get inClinicCourse;/// How many students the student's course in the clinic allows at one chair; null without
/// a course there.
 int? get studentsPerChair; int? get chairId; int? get plannedChairId;
/// Create a copy of SeatableStudent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeatableStudentCopyWith<SeatableStudent> get copyWith => _$SeatableStudentCopyWithImpl<SeatableStudent>(this as SeatableStudent, _$identity);

  /// Serializes this SeatableStudent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeatableStudent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeatableStudent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.universityId, _this.universityId) || other.universityId == _this.universityId)&&(identical(other.inClinicCourse, _this.inClinicCourse) || other.inClinicCourse == _this.inClinicCourse)&&(identical(other.studentsPerChair, _this.studentsPerChair) || other.studentsPerChair == _this.studentsPerChair)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.plannedChairId, _this.plannedChairId) || other.plannedChairId == _this.plannedChairId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeatableStudent;
  return Object.hash(runtimeType,_this.id,_this.nameAr,_this.nameEn,_this.universityId,_this.inClinicCourse,_this.studentsPerChair,_this.chairId,_this.plannedChairId);
}

@override
String toString() {
  final _this = this as SeatableStudent;
  return 'SeatableStudent(id: ${_this.id}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, universityId: ${_this.universityId}, inClinicCourse: ${_this.inClinicCourse}, studentsPerChair: ${_this.studentsPerChair}, chairId: ${_this.chairId}, plannedChairId: ${_this.plannedChairId})';
}


}

/// @nodoc
abstract mixin class $SeatableStudentCopyWith<$Res>  {
  factory $SeatableStudentCopyWith(SeatableStudent value, $Res Function(SeatableStudent) _then) = _$SeatableStudentCopyWithImpl;
@useResult
$Res call({
 int id, String nameAr, String nameEn, String? universityId, bool inClinicCourse, int? studentsPerChair, int? chairId, int? plannedChairId
});




}
/// @nodoc
class _$SeatableStudentCopyWithImpl<$Res>
    implements $SeatableStudentCopyWith<$Res> {
  _$SeatableStudentCopyWithImpl(this._self, this._then);

  final SeatableStudent _self;
  final $Res Function(SeatableStudent) _then;

/// Create a copy of SeatableStudent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? inClinicCourse = null,Object? studentsPerChair = freezed,Object? chairId = freezed,Object? plannedChairId = freezed,}) {
  return _then(SeatableStudent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,inClinicCourse: null == inClinicCourse ? _self.inClinicCourse : inClinicCourse // ignore: cast_nullable_to_non_nullable
as bool,studentsPerChair: freezed == studentsPerChair ? _self.studentsPerChair : studentsPerChair // ignore: cast_nullable_to_non_nullable
as int?,chairId: freezed == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int?,plannedChairId: freezed == plannedChairId ? _self.plannedChairId : plannedChairId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SeatableStudent].
extension SeatableStudentPatterns on SeatableStudent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeatableStudent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeatableStudent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeatableStudent value)  $default,){
final _that = this;
switch (_that) {
case _SeatableStudent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeatableStudent value)?  $default,){
final _that = this;
switch (_that) {
case _SeatableStudent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String? universityId,  bool inClinicCourse,  int? studentsPerChair,  int? chairId,  int? plannedChairId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeatableStudent() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId,_that.inClinicCourse,_that.studentsPerChair,_that.chairId,_that.plannedChairId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn,  String? universityId,  bool inClinicCourse,  int? studentsPerChair,  int? chairId,  int? plannedChairId)  $default,) {final _that = this;
switch (_that) {
case _SeatableStudent():
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId,_that.inClinicCourse,_that.studentsPerChair,_that.chairId,_that.plannedChairId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String nameAr,  String nameEn,  String? universityId,  bool inClinicCourse,  int? studentsPerChair,  int? chairId,  int? plannedChairId)?  $default,) {final _that = this;
switch (_that) {
case _SeatableStudent() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn,_that.universityId,_that.inClinicCourse,_that.studentsPerChair,_that.chairId,_that.plannedChairId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _SeatableStudent implements SeatableStudent {
  const _SeatableStudent({required this.id, required this.nameAr, required this.nameEn, required this.universityId, required this.inClinicCourse, required this.studentsPerChair, required this.chairId, required this.plannedChairId});
  factory _SeatableStudent.fromJson(Map<String, dynamic> json) => _$SeatableStudentFromJson(json);

@override final  int id;
@override final  String nameAr;
@override final  String nameEn;
@override final  String? universityId;
@override final  bool inClinicCourse;
/// How many students the student's course in the clinic allows at one chair; null without
/// a course there.
@override final  int? studentsPerChair;
@override final  int? chairId;
@override final  int? plannedChairId;

/// Create a copy of SeatableStudent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeatableStudentCopyWith<_SeatableStudent> get copyWith => __$SeatableStudentCopyWithImpl<_SeatableStudent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeatableStudentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeatableStudent&&(identical(other.id, id) || other.id == id)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.inClinicCourse, inClinicCourse) || other.inClinicCourse == inClinicCourse)&&(identical(other.studentsPerChair, studentsPerChair) || other.studentsPerChair == studentsPerChair)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.plannedChairId, plannedChairId) || other.plannedChairId == plannedChairId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameAr,nameEn,universityId,inClinicCourse,studentsPerChair,chairId,plannedChairId);
}

@override
String toString() {
    return 'SeatableStudent(id: $id, nameAr: $nameAr, nameEn: $nameEn, universityId: $universityId, inClinicCourse: $inClinicCourse, studentsPerChair: $studentsPerChair, chairId: $chairId, plannedChairId: $plannedChairId)';
}


}

/// @nodoc
abstract mixin class _$SeatableStudentCopyWith<$Res> implements $SeatableStudentCopyWith<$Res> {
  factory _$SeatableStudentCopyWith(_SeatableStudent value, $Res Function(_SeatableStudent) _then) = __$SeatableStudentCopyWithImpl;
@override @useResult
$Res call({
 int id, String nameAr, String nameEn, String? universityId, bool inClinicCourse, int? studentsPerChair, int? chairId, int? plannedChairId
});




}
/// @nodoc
class __$SeatableStudentCopyWithImpl<$Res>
    implements _$SeatableStudentCopyWith<$Res> {
  __$SeatableStudentCopyWithImpl(this._self, this._then);

  final _SeatableStudent _self;
  final $Res Function(_SeatableStudent) _then;

/// Create a copy of SeatableStudent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? inClinicCourse = null,Object? studentsPerChair = freezed,Object? chairId = freezed,Object? plannedChairId = freezed,}) {
  return _then(_SeatableStudent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,inClinicCourse: null == inClinicCourse ? _self.inClinicCourse : inClinicCourse // ignore: cast_nullable_to_non_nullable
as bool,studentsPerChair: freezed == studentsPerChair ? _self.studentsPerChair : studentsPerChair // ignore: cast_nullable_to_non_nullable
as int?,chairId: freezed == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int?,plannedChairId: freezed == plannedChairId ? _self.plannedChairId : plannedChairId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$SeatRequest {

 List<int> get studentIds;
/// Create a copy of SeatRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeatRequestCopyWith<SeatRequest> get copyWith => _$SeatRequestCopyWithImpl<SeatRequest>(this as SeatRequest, _$identity);

  /// Serializes this SeatRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeatRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeatRequest&&const DeepCollectionEquality().equals(other.studentIds, _this.studentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeatRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.studentIds));
}

@override
String toString() {
  final _this = this as SeatRequest;
  return 'SeatRequest(studentIds: ${_this.studentIds})';
}


}

/// @nodoc
abstract mixin class $SeatRequestCopyWith<$Res>  {
  factory $SeatRequestCopyWith(SeatRequest value, $Res Function(SeatRequest) _then) = _$SeatRequestCopyWithImpl;
@useResult
$Res call({
 List<int> studentIds
});




}
/// @nodoc
class _$SeatRequestCopyWithImpl<$Res>
    implements $SeatRequestCopyWith<$Res> {
  _$SeatRequestCopyWithImpl(this._self, this._then);

  final SeatRequest _self;
  final $Res Function(SeatRequest) _then;

/// Create a copy of SeatRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentIds = null,}) {
  return _then(SeatRequest(
studentIds: null == studentIds ? _self.studentIds : studentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SeatRequest].
extension SeatRequestPatterns on SeatRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeatRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeatRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeatRequest value)  $default,){
final _that = this;
switch (_that) {
case _SeatRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeatRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SeatRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> studentIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeatRequest() when $default != null:
return $default(_that.studentIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> studentIds)  $default,) {final _that = this;
switch (_that) {
case _SeatRequest():
return $default(_that.studentIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> studentIds)?  $default,) {final _that = this;
switch (_that) {
case _SeatRequest() when $default != null:
return $default(_that.studentIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _SeatRequest implements SeatRequest {
  const _SeatRequest({required  List<int> studentIds}): _studentIds = studentIds;
  factory _SeatRequest.fromJson(Map<String, dynamic> json) => _$SeatRequestFromJson(json);

 final  List<int> _studentIds;
@override List<int> get studentIds {
  if (_studentIds is EqualUnmodifiableListView) return _studentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_studentIds);
}


/// Create a copy of SeatRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeatRequestCopyWith<_SeatRequest> get copyWith => __$SeatRequestCopyWithImpl<_SeatRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeatRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeatRequest&&const DeepCollectionEquality().equals(other.studentIds, _studentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_studentIds));
}

@override
String toString() {
    return 'SeatRequest(studentIds: $studentIds)';
}


}

/// @nodoc
abstract mixin class _$SeatRequestCopyWith<$Res> implements $SeatRequestCopyWith<$Res> {
  factory _$SeatRequestCopyWith(_SeatRequest value, $Res Function(_SeatRequest) _then) = __$SeatRequestCopyWithImpl;
@override @useResult
$Res call({
 List<int> studentIds
});




}
/// @nodoc
class __$SeatRequestCopyWithImpl<$Res>
    implements _$SeatRequestCopyWith<$Res> {
  __$SeatRequestCopyWithImpl(this._self, this._then);

  final _SeatRequest _self;
  final $Res Function(_SeatRequest) _then;

/// Create a copy of SeatRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentIds = null,}) {
  return _then(_SeatRequest(
studentIds: null == studentIds ? _self._studentIds : studentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$Occupancy {

 int get id; int get chairId; int get clinicId;@DateOnlyConverter() DateTime get day; int get sessionId; List<int> get studentIds; int get seatedById; DateTime get seatedAt; DateTime get endsAt; int? get freedById; DateTime? get freedAt;@JsonKey(unknownEnumValue: EndReason.unknown) EndReason? get endReason;
/// Create a copy of Occupancy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OccupancyCopyWith<Occupancy> get copyWith => _$OccupancyCopyWithImpl<Occupancy>(this as Occupancy, _$identity);

  /// Serializes this Occupancy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Occupancy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Occupancy&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.chairId, _this.chairId) || other.chairId == _this.chairId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&const DeepCollectionEquality().equals(other.studentIds, _this.studentIds)&&(identical(other.seatedById, _this.seatedById) || other.seatedById == _this.seatedById)&&(identical(other.seatedAt, _this.seatedAt) || other.seatedAt == _this.seatedAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.freedById, _this.freedById) || other.freedById == _this.freedById)&&(identical(other.freedAt, _this.freedAt) || other.freedAt == _this.freedAt)&&(identical(other.endReason, _this.endReason) || other.endReason == _this.endReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Occupancy;
  return Object.hash(runtimeType,_this.id,_this.chairId,_this.clinicId,_this.day,_this.sessionId,const DeepCollectionEquality().hash(_this.studentIds),_this.seatedById,_this.seatedAt,_this.endsAt,_this.freedById,_this.freedAt,_this.endReason);
}

@override
String toString() {
  final _this = this as Occupancy;
  return 'Occupancy(id: ${_this.id}, chairId: ${_this.chairId}, clinicId: ${_this.clinicId}, day: ${_this.day}, sessionId: ${_this.sessionId}, studentIds: ${_this.studentIds}, seatedById: ${_this.seatedById}, seatedAt: ${_this.seatedAt}, endsAt: ${_this.endsAt}, freedById: ${_this.freedById}, freedAt: ${_this.freedAt}, endReason: ${_this.endReason})';
}


}

/// @nodoc
abstract mixin class $OccupancyCopyWith<$Res>  {
  factory $OccupancyCopyWith(Occupancy value, $Res Function(Occupancy) _then) = _$OccupancyCopyWithImpl;
@useResult
$Res call({
 int id, int chairId, int clinicId,@DateOnlyConverter() DateTime day, int sessionId, List<int> studentIds, int seatedById, DateTime seatedAt, DateTime endsAt, int? freedById, DateTime? freedAt,@JsonKey(unknownEnumValue: EndReason.unknown) EndReason? endReason
});




}
/// @nodoc
class _$OccupancyCopyWithImpl<$Res>
    implements $OccupancyCopyWith<$Res> {
  _$OccupancyCopyWithImpl(this._self, this._then);

  final Occupancy _self;
  final $Res Function(Occupancy) _then;

/// Create a copy of Occupancy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? chairId = null,Object? clinicId = null,Object? day = null,Object? sessionId = null,Object? studentIds = null,Object? seatedById = null,Object? seatedAt = null,Object? endsAt = null,Object? freedById = freezed,Object? freedAt = freezed,Object? endReason = freezed,}) {
  return _then(Occupancy(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,studentIds: null == studentIds ? _self.studentIds : studentIds // ignore: cast_nullable_to_non_nullable
as List<int>,seatedById: null == seatedById ? _self.seatedById : seatedById // ignore: cast_nullable_to_non_nullable
as int,seatedAt: null == seatedAt ? _self.seatedAt : seatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,freedById: freezed == freedById ? _self.freedById : freedById // ignore: cast_nullable_to_non_nullable
as int?,freedAt: freezed == freedAt ? _self.freedAt : freedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as EndReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [Occupancy].
extension OccupancyPatterns on Occupancy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Occupancy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Occupancy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Occupancy value)  $default,){
final _that = this;
switch (_that) {
case _Occupancy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Occupancy value)?  $default,){
final _that = this;
switch (_that) {
case _Occupancy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int chairId,  int clinicId, @DateOnlyConverter()  DateTime day,  int sessionId,  List<int> studentIds,  int seatedById,  DateTime seatedAt,  DateTime endsAt,  int? freedById,  DateTime? freedAt, @JsonKey(unknownEnumValue: EndReason.unknown)  EndReason? endReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Occupancy() when $default != null:
return $default(_that.id,_that.chairId,_that.clinicId,_that.day,_that.sessionId,_that.studentIds,_that.seatedById,_that.seatedAt,_that.endsAt,_that.freedById,_that.freedAt,_that.endReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int chairId,  int clinicId, @DateOnlyConverter()  DateTime day,  int sessionId,  List<int> studentIds,  int seatedById,  DateTime seatedAt,  DateTime endsAt,  int? freedById,  DateTime? freedAt, @JsonKey(unknownEnumValue: EndReason.unknown)  EndReason? endReason)  $default,) {final _that = this;
switch (_that) {
case _Occupancy():
return $default(_that.id,_that.chairId,_that.clinicId,_that.day,_that.sessionId,_that.studentIds,_that.seatedById,_that.seatedAt,_that.endsAt,_that.freedById,_that.freedAt,_that.endReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int chairId,  int clinicId, @DateOnlyConverter()  DateTime day,  int sessionId,  List<int> studentIds,  int seatedById,  DateTime seatedAt,  DateTime endsAt,  int? freedById,  DateTime? freedAt, @JsonKey(unknownEnumValue: EndReason.unknown)  EndReason? endReason)?  $default,) {final _that = this;
switch (_that) {
case _Occupancy() when $default != null:
return $default(_that.id,_that.chairId,_that.clinicId,_that.day,_that.sessionId,_that.studentIds,_that.seatedById,_that.seatedAt,_that.endsAt,_that.freedById,_that.freedAt,_that.endReason);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Occupancy implements Occupancy {
  const _Occupancy({required this.id, required this.chairId, required this.clinicId, @DateOnlyConverter() required this.day, required this.sessionId, required  List<int> studentIds, required this.seatedById, required this.seatedAt, required this.endsAt, required this.freedById, required this.freedAt, @JsonKey(unknownEnumValue: EndReason.unknown) required this.endReason}): _studentIds = studentIds;
  factory _Occupancy.fromJson(Map<String, dynamic> json) => _$OccupancyFromJson(json);

@override final  int id;
@override final  int chairId;
@override final  int clinicId;
@override@DateOnlyConverter() final  DateTime day;
@override final  int sessionId;
 final  List<int> _studentIds;
@override List<int> get studentIds {
  if (_studentIds is EqualUnmodifiableListView) return _studentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_studentIds);
}

@override final  int seatedById;
@override final  DateTime seatedAt;
@override final  DateTime endsAt;
@override final  int? freedById;
@override final  DateTime? freedAt;
@override@JsonKey(unknownEnumValue: EndReason.unknown) final  EndReason? endReason;

/// Create a copy of Occupancy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OccupancyCopyWith<_Occupancy> get copyWith => __$OccupancyCopyWithImpl<_Occupancy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OccupancyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Occupancy&&(identical(other.id, id) || other.id == id)&&(identical(other.chairId, chairId) || other.chairId == chairId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.day, day) || other.day == day)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&const DeepCollectionEquality().equals(other.studentIds, _studentIds)&&(identical(other.seatedById, seatedById) || other.seatedById == seatedById)&&(identical(other.seatedAt, seatedAt) || other.seatedAt == seatedAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.freedById, freedById) || other.freedById == freedById)&&(identical(other.freedAt, freedAt) || other.freedAt == freedAt)&&(identical(other.endReason, endReason) || other.endReason == endReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,chairId,clinicId,day,sessionId,const DeepCollectionEquality().hash(_studentIds),seatedById,seatedAt,endsAt,freedById,freedAt,endReason);
}

@override
String toString() {
    return 'Occupancy(id: $id, chairId: $chairId, clinicId: $clinicId, day: $day, sessionId: $sessionId, studentIds: $studentIds, seatedById: $seatedById, seatedAt: $seatedAt, endsAt: $endsAt, freedById: $freedById, freedAt: $freedAt, endReason: $endReason)';
}


}

/// @nodoc
abstract mixin class _$OccupancyCopyWith<$Res> implements $OccupancyCopyWith<$Res> {
  factory _$OccupancyCopyWith(_Occupancy value, $Res Function(_Occupancy) _then) = __$OccupancyCopyWithImpl;
@override @useResult
$Res call({
 int id, int chairId, int clinicId,@DateOnlyConverter() DateTime day, int sessionId, List<int> studentIds, int seatedById, DateTime seatedAt, DateTime endsAt, int? freedById, DateTime? freedAt,@JsonKey(unknownEnumValue: EndReason.unknown) EndReason? endReason
});




}
/// @nodoc
class __$OccupancyCopyWithImpl<$Res>
    implements _$OccupancyCopyWith<$Res> {
  __$OccupancyCopyWithImpl(this._self, this._then);

  final _Occupancy _self;
  final $Res Function(_Occupancy) _then;

/// Create a copy of Occupancy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? chairId = null,Object? clinicId = null,Object? day = null,Object? sessionId = null,Object? studentIds = null,Object? seatedById = null,Object? seatedAt = null,Object? endsAt = null,Object? freedById = freezed,Object? freedAt = freezed,Object? endReason = freezed,}) {
  return _then(_Occupancy(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,chairId: null == chairId ? _self.chairId : chairId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,studentIds: null == studentIds ? _self._studentIds : studentIds // ignore: cast_nullable_to_non_nullable
as List<int>,seatedById: null == seatedById ? _self.seatedById : seatedById // ignore: cast_nullable_to_non_nullable
as int,seatedAt: null == seatedAt ? _self.seatedAt : seatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,freedById: freezed == freedById ? _self.freedById : freedById // ignore: cast_nullable_to_non_nullable
as int?,freedAt: freezed == freedAt ? _self.freedAt : freedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as EndReason?,
  ));
}


}

// dart format on
