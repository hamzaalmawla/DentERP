// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'referrals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Referral {

 int get id; int get patientId; String get patientName; String get patientFileNo; int? get diagnosisId; int get fromClinicId; int get toClinicId; int get referredById; List<int> get planItemIds; String get procedure; String get note;@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus get status; DateTime get sentAt; int? get acceptedById; DateTime? get acceptedAt; int? get assignedStudentId; DateTime? get assignedAt; String get rejectReason; DateTime? get rejectedAt; DateTime? get completedAt; int get ageDays;
/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralCopyWith<Referral> get copyWith => _$ReferralCopyWithImpl<Referral>(this as Referral, _$identity);

  /// Serializes this Referral to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Referral;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Referral&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.patientFileNo, _this.patientFileNo) || other.patientFileNo == _this.patientFileNo)&&(identical(other.diagnosisId, _this.diagnosisId) || other.diagnosisId == _this.diagnosisId)&&(identical(other.fromClinicId, _this.fromClinicId) || other.fromClinicId == _this.fromClinicId)&&(identical(other.toClinicId, _this.toClinicId) || other.toClinicId == _this.toClinicId)&&(identical(other.referredById, _this.referredById) || other.referredById == _this.referredById)&&const DeepCollectionEquality().equals(other.planItemIds, _this.planItemIds)&&(identical(other.procedure, _this.procedure) || other.procedure == _this.procedure)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.acceptedById, _this.acceptedById) || other.acceptedById == _this.acceptedById)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt)&&(identical(other.assignedStudentId, _this.assignedStudentId) || other.assignedStudentId == _this.assignedStudentId)&&(identical(other.assignedAt, _this.assignedAt) || other.assignedAt == _this.assignedAt)&&(identical(other.rejectReason, _this.rejectReason) || other.rejectReason == _this.rejectReason)&&(identical(other.rejectedAt, _this.rejectedAt) || other.rejectedAt == _this.rejectedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.ageDays, _this.ageDays) || other.ageDays == _this.ageDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Referral;
  return Object.hashAll([runtimeType,_this.id,_this.patientId,_this.patientName,_this.patientFileNo,_this.diagnosisId,_this.fromClinicId,_this.toClinicId,_this.referredById,const DeepCollectionEquality().hash(_this.planItemIds),_this.procedure,_this.note,_this.status,_this.sentAt,_this.acceptedById,_this.acceptedAt,_this.assignedStudentId,_this.assignedAt,_this.rejectReason,_this.rejectedAt,_this.completedAt,_this.ageDays]);
}

@override
String toString() {
  final _this = this as Referral;
  return 'Referral(id: ${_this.id}, patientId: ${_this.patientId}, patientName: ${_this.patientName}, patientFileNo: ${_this.patientFileNo}, diagnosisId: ${_this.diagnosisId}, fromClinicId: ${_this.fromClinicId}, toClinicId: ${_this.toClinicId}, referredById: ${_this.referredById}, planItemIds: ${_this.planItemIds}, procedure: ${_this.procedure}, note: ${_this.note}, status: ${_this.status}, sentAt: ${_this.sentAt}, acceptedById: ${_this.acceptedById}, acceptedAt: ${_this.acceptedAt}, assignedStudentId: ${_this.assignedStudentId}, assignedAt: ${_this.assignedAt}, rejectReason: ${_this.rejectReason}, rejectedAt: ${_this.rejectedAt}, completedAt: ${_this.completedAt}, ageDays: ${_this.ageDays})';
}


}

/// @nodoc
abstract mixin class $ReferralCopyWith<$Res>  {
  factory $ReferralCopyWith(Referral value, $Res Function(Referral) _then) = _$ReferralCopyWithImpl;
@useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int? diagnosisId, int fromClinicId, int toClinicId, int referredById, List<int> planItemIds, String procedure, String note,@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus status, DateTime sentAt, int? acceptedById, DateTime? acceptedAt, int? assignedStudentId, DateTime? assignedAt, String rejectReason, DateTime? rejectedAt, DateTime? completedAt, int ageDays
});




}
/// @nodoc
class _$ReferralCopyWithImpl<$Res>
    implements $ReferralCopyWith<$Res> {
  _$ReferralCopyWithImpl(this._self, this._then);

  final Referral _self;
  final $Res Function(Referral) _then;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? diagnosisId = freezed,Object? fromClinicId = null,Object? toClinicId = null,Object? referredById = null,Object? planItemIds = null,Object? procedure = null,Object? note = null,Object? status = null,Object? sentAt = null,Object? acceptedById = freezed,Object? acceptedAt = freezed,Object? assignedStudentId = freezed,Object? assignedAt = freezed,Object? rejectReason = null,Object? rejectedAt = freezed,Object? completedAt = freezed,Object? ageDays = null,}) {
  return _then(Referral(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,diagnosisId: freezed == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int?,fromClinicId: null == fromClinicId ? _self.fromClinicId : fromClinicId // ignore: cast_nullable_to_non_nullable
as int,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,referredById: null == referredById ? _self.referredById : referredById // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self.planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReferralStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,acceptedById: freezed == acceptedById ? _self.acceptedById : acceptedById // ignore: cast_nullable_to_non_nullable
as int?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: null == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Referral].
extension ReferralPatterns on Referral {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Referral value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Referral() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Referral value)  $default,){
final _that = this;
switch (_that) {
case _Referral():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Referral value)?  $default,){
final _that = this;
switch (_that) {
case _Referral() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays)  $default,) {final _that = this;
switch (_that) {
case _Referral():
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays)?  $default,) {final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Referral implements Referral {
  const _Referral({required this.id, required this.patientId, required this.patientName, required this.patientFileNo, required this.diagnosisId, required this.fromClinicId, required this.toClinicId, required this.referredById, required  List<int> planItemIds, required this.procedure, required this.note, @JsonKey(unknownEnumValue: ReferralStatus.unknown) required this.status, required this.sentAt, required this.acceptedById, required this.acceptedAt, required this.assignedStudentId, required this.assignedAt, required this.rejectReason, required this.rejectedAt, required this.completedAt, required this.ageDays}): _planItemIds = planItemIds;
  factory _Referral.fromJson(Map<String, dynamic> json) => _$ReferralFromJson(json);

@override final  int id;
@override final  int patientId;
@override final  String patientName;
@override final  String patientFileNo;
@override final  int? diagnosisId;
@override final  int fromClinicId;
@override final  int toClinicId;
@override final  int referredById;
 final  List<int> _planItemIds;
@override List<int> get planItemIds {
  if (_planItemIds is EqualUnmodifiableListView) return _planItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_planItemIds);
}

@override final  String procedure;
@override final  String note;
@override@JsonKey(unknownEnumValue: ReferralStatus.unknown) final  ReferralStatus status;
@override final  DateTime sentAt;
@override final  int? acceptedById;
@override final  DateTime? acceptedAt;
@override final  int? assignedStudentId;
@override final  DateTime? assignedAt;
@override final  String rejectReason;
@override final  DateTime? rejectedAt;
@override final  DateTime? completedAt;
@override final  int ageDays;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralCopyWith<_Referral> get copyWith => __$ReferralCopyWithImpl<_Referral>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Referral&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientFileNo, patientFileNo) || other.patientFileNo == patientFileNo)&&(identical(other.diagnosisId, diagnosisId) || other.diagnosisId == diagnosisId)&&(identical(other.fromClinicId, fromClinicId) || other.fromClinicId == fromClinicId)&&(identical(other.toClinicId, toClinicId) || other.toClinicId == toClinicId)&&(identical(other.referredById, referredById) || other.referredById == referredById)&&const DeepCollectionEquality().equals(other.planItemIds, _planItemIds)&&(identical(other.procedure, procedure) || other.procedure == procedure)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.acceptedById, acceptedById) || other.acceptedById == acceptedById)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.assignedStudentId, assignedStudentId) || other.assignedStudentId == assignedStudentId)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.rejectedAt, rejectedAt) || other.rejectedAt == rejectedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.ageDays, ageDays) || other.ageDays == ageDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,patientId,patientName,patientFileNo,diagnosisId,fromClinicId,toClinicId,referredById,const DeepCollectionEquality().hash(_planItemIds),procedure,note,status,sentAt,acceptedById,acceptedAt,assignedStudentId,assignedAt,rejectReason,rejectedAt,completedAt,ageDays]);
}

@override
String toString() {
    return 'Referral(id: $id, patientId: $patientId, patientName: $patientName, patientFileNo: $patientFileNo, diagnosisId: $diagnosisId, fromClinicId: $fromClinicId, toClinicId: $toClinicId, referredById: $referredById, planItemIds: $planItemIds, procedure: $procedure, note: $note, status: $status, sentAt: $sentAt, acceptedById: $acceptedById, acceptedAt: $acceptedAt, assignedStudentId: $assignedStudentId, assignedAt: $assignedAt, rejectReason: $rejectReason, rejectedAt: $rejectedAt, completedAt: $completedAt, ageDays: $ageDays)';
}


}

/// @nodoc
abstract mixin class _$ReferralCopyWith<$Res> implements $ReferralCopyWith<$Res> {
  factory _$ReferralCopyWith(_Referral value, $Res Function(_Referral) _then) = __$ReferralCopyWithImpl;
@override @useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int? diagnosisId, int fromClinicId, int toClinicId, int referredById, List<int> planItemIds, String procedure, String note,@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus status, DateTime sentAt, int? acceptedById, DateTime? acceptedAt, int? assignedStudentId, DateTime? assignedAt, String rejectReason, DateTime? rejectedAt, DateTime? completedAt, int ageDays
});




}
/// @nodoc
class __$ReferralCopyWithImpl<$Res>
    implements _$ReferralCopyWith<$Res> {
  __$ReferralCopyWithImpl(this._self, this._then);

  final _Referral _self;
  final $Res Function(_Referral) _then;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? diagnosisId = freezed,Object? fromClinicId = null,Object? toClinicId = null,Object? referredById = null,Object? planItemIds = null,Object? procedure = null,Object? note = null,Object? status = null,Object? sentAt = null,Object? acceptedById = freezed,Object? acceptedAt = freezed,Object? assignedStudentId = freezed,Object? assignedAt = freezed,Object? rejectReason = null,Object? rejectedAt = freezed,Object? completedAt = freezed,Object? ageDays = null,}) {
  return _then(_Referral(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,diagnosisId: freezed == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int?,fromClinicId: null == fromClinicId ? _self.fromClinicId : fromClinicId // ignore: cast_nullable_to_non_nullable
as int,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,referredById: null == referredById ? _self.referredById : referredById // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self._planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReferralStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,acceptedById: freezed == acceptedById ? _self.acceptedById : acceptedById // ignore: cast_nullable_to_non_nullable
as int?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: null == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ReferralAssigned {

 int get id; int get patientId; String get patientName; String get patientFileNo; int? get diagnosisId; int get fromClinicId; int get toClinicId; int get referredById; List<int> get planItemIds; String get procedure; String get note;@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus get status; DateTime get sentAt; int? get acceptedById; DateTime? get acceptedAt; int? get assignedStudentId; DateTime? get assignedAt; String get rejectReason; DateTime? get rejectedAt; DateTime? get completedAt; int get ageDays; int get caseId;
/// Create a copy of ReferralAssigned
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralAssignedCopyWith<ReferralAssigned> get copyWith => _$ReferralAssignedCopyWithImpl<ReferralAssigned>(this as ReferralAssigned, _$identity);

  /// Serializes this ReferralAssigned to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReferralAssigned;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReferralAssigned&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.patientFileNo, _this.patientFileNo) || other.patientFileNo == _this.patientFileNo)&&(identical(other.diagnosisId, _this.diagnosisId) || other.diagnosisId == _this.diagnosisId)&&(identical(other.fromClinicId, _this.fromClinicId) || other.fromClinicId == _this.fromClinicId)&&(identical(other.toClinicId, _this.toClinicId) || other.toClinicId == _this.toClinicId)&&(identical(other.referredById, _this.referredById) || other.referredById == _this.referredById)&&const DeepCollectionEquality().equals(other.planItemIds, _this.planItemIds)&&(identical(other.procedure, _this.procedure) || other.procedure == _this.procedure)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.acceptedById, _this.acceptedById) || other.acceptedById == _this.acceptedById)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt)&&(identical(other.assignedStudentId, _this.assignedStudentId) || other.assignedStudentId == _this.assignedStudentId)&&(identical(other.assignedAt, _this.assignedAt) || other.assignedAt == _this.assignedAt)&&(identical(other.rejectReason, _this.rejectReason) || other.rejectReason == _this.rejectReason)&&(identical(other.rejectedAt, _this.rejectedAt) || other.rejectedAt == _this.rejectedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.ageDays, _this.ageDays) || other.ageDays == _this.ageDays)&&(identical(other.caseId, _this.caseId) || other.caseId == _this.caseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReferralAssigned;
  return Object.hashAll([runtimeType,_this.id,_this.patientId,_this.patientName,_this.patientFileNo,_this.diagnosisId,_this.fromClinicId,_this.toClinicId,_this.referredById,const DeepCollectionEquality().hash(_this.planItemIds),_this.procedure,_this.note,_this.status,_this.sentAt,_this.acceptedById,_this.acceptedAt,_this.assignedStudentId,_this.assignedAt,_this.rejectReason,_this.rejectedAt,_this.completedAt,_this.ageDays,_this.caseId]);
}

@override
String toString() {
  final _this = this as ReferralAssigned;
  return 'ReferralAssigned(id: ${_this.id}, patientId: ${_this.patientId}, patientName: ${_this.patientName}, patientFileNo: ${_this.patientFileNo}, diagnosisId: ${_this.diagnosisId}, fromClinicId: ${_this.fromClinicId}, toClinicId: ${_this.toClinicId}, referredById: ${_this.referredById}, planItemIds: ${_this.planItemIds}, procedure: ${_this.procedure}, note: ${_this.note}, status: ${_this.status}, sentAt: ${_this.sentAt}, acceptedById: ${_this.acceptedById}, acceptedAt: ${_this.acceptedAt}, assignedStudentId: ${_this.assignedStudentId}, assignedAt: ${_this.assignedAt}, rejectReason: ${_this.rejectReason}, rejectedAt: ${_this.rejectedAt}, completedAt: ${_this.completedAt}, ageDays: ${_this.ageDays}, caseId: ${_this.caseId})';
}


}

/// @nodoc
abstract mixin class $ReferralAssignedCopyWith<$Res>  {
  factory $ReferralAssignedCopyWith(ReferralAssigned value, $Res Function(ReferralAssigned) _then) = _$ReferralAssignedCopyWithImpl;
@useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int? diagnosisId, int fromClinicId, int toClinicId, int referredById, List<int> planItemIds, String procedure, String note,@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus status, DateTime sentAt, int? acceptedById, DateTime? acceptedAt, int? assignedStudentId, DateTime? assignedAt, String rejectReason, DateTime? rejectedAt, DateTime? completedAt, int ageDays, int caseId
});




}
/// @nodoc
class _$ReferralAssignedCopyWithImpl<$Res>
    implements $ReferralAssignedCopyWith<$Res> {
  _$ReferralAssignedCopyWithImpl(this._self, this._then);

  final ReferralAssigned _self;
  final $Res Function(ReferralAssigned) _then;

/// Create a copy of ReferralAssigned
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? diagnosisId = freezed,Object? fromClinicId = null,Object? toClinicId = null,Object? referredById = null,Object? planItemIds = null,Object? procedure = null,Object? note = null,Object? status = null,Object? sentAt = null,Object? acceptedById = freezed,Object? acceptedAt = freezed,Object? assignedStudentId = freezed,Object? assignedAt = freezed,Object? rejectReason = null,Object? rejectedAt = freezed,Object? completedAt = freezed,Object? ageDays = null,Object? caseId = null,}) {
  return _then(ReferralAssigned(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,diagnosisId: freezed == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int?,fromClinicId: null == fromClinicId ? _self.fromClinicId : fromClinicId // ignore: cast_nullable_to_non_nullable
as int,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,referredById: null == referredById ? _self.referredById : referredById // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self.planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReferralStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,acceptedById: freezed == acceptedById ? _self.acceptedById : acceptedById // ignore: cast_nullable_to_non_nullable
as int?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: null == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,caseId: null == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReferralAssigned].
extension ReferralAssignedPatterns on ReferralAssigned {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReferralAssigned value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReferralAssigned() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReferralAssigned value)  $default,){
final _that = this;
switch (_that) {
case _ReferralAssigned():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReferralAssigned value)?  $default,){
final _that = this;
switch (_that) {
case _ReferralAssigned() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays,  int caseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReferralAssigned() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays,_that.caseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays,  int caseId)  $default,) {final _that = this;
switch (_that) {
case _ReferralAssigned():
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays,_that.caseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int patientId,  String patientName,  String patientFileNo,  int? diagnosisId,  int fromClinicId,  int toClinicId,  int referredById,  List<int> planItemIds,  String procedure,  String note, @JsonKey(unknownEnumValue: ReferralStatus.unknown)  ReferralStatus status,  DateTime sentAt,  int? acceptedById,  DateTime? acceptedAt,  int? assignedStudentId,  DateTime? assignedAt,  String rejectReason,  DateTime? rejectedAt,  DateTime? completedAt,  int ageDays,  int caseId)?  $default,) {final _that = this;
switch (_that) {
case _ReferralAssigned() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.diagnosisId,_that.fromClinicId,_that.toClinicId,_that.referredById,_that.planItemIds,_that.procedure,_that.note,_that.status,_that.sentAt,_that.acceptedById,_that.acceptedAt,_that.assignedStudentId,_that.assignedAt,_that.rejectReason,_that.rejectedAt,_that.completedAt,_that.ageDays,_that.caseId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ReferralAssigned implements ReferralAssigned {
  const _ReferralAssigned({required this.id, required this.patientId, required this.patientName, required this.patientFileNo, required this.diagnosisId, required this.fromClinicId, required this.toClinicId, required this.referredById, required  List<int> planItemIds, required this.procedure, required this.note, @JsonKey(unknownEnumValue: ReferralStatus.unknown) required this.status, required this.sentAt, required this.acceptedById, required this.acceptedAt, required this.assignedStudentId, required this.assignedAt, required this.rejectReason, required this.rejectedAt, required this.completedAt, required this.ageDays, required this.caseId}): _planItemIds = planItemIds;
  factory _ReferralAssigned.fromJson(Map<String, dynamic> json) => _$ReferralAssignedFromJson(json);

@override final  int id;
@override final  int patientId;
@override final  String patientName;
@override final  String patientFileNo;
@override final  int? diagnosisId;
@override final  int fromClinicId;
@override final  int toClinicId;
@override final  int referredById;
 final  List<int> _planItemIds;
@override List<int> get planItemIds {
  if (_planItemIds is EqualUnmodifiableListView) return _planItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_planItemIds);
}

@override final  String procedure;
@override final  String note;
@override@JsonKey(unknownEnumValue: ReferralStatus.unknown) final  ReferralStatus status;
@override final  DateTime sentAt;
@override final  int? acceptedById;
@override final  DateTime? acceptedAt;
@override final  int? assignedStudentId;
@override final  DateTime? assignedAt;
@override final  String rejectReason;
@override final  DateTime? rejectedAt;
@override final  DateTime? completedAt;
@override final  int ageDays;
@override final  int caseId;

/// Create a copy of ReferralAssigned
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralAssignedCopyWith<_ReferralAssigned> get copyWith => __$ReferralAssignedCopyWithImpl<_ReferralAssigned>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralAssignedToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReferralAssigned&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientFileNo, patientFileNo) || other.patientFileNo == patientFileNo)&&(identical(other.diagnosisId, diagnosisId) || other.diagnosisId == diagnosisId)&&(identical(other.fromClinicId, fromClinicId) || other.fromClinicId == fromClinicId)&&(identical(other.toClinicId, toClinicId) || other.toClinicId == toClinicId)&&(identical(other.referredById, referredById) || other.referredById == referredById)&&const DeepCollectionEquality().equals(other.planItemIds, _planItemIds)&&(identical(other.procedure, procedure) || other.procedure == procedure)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.acceptedById, acceptedById) || other.acceptedById == acceptedById)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.assignedStudentId, assignedStudentId) || other.assignedStudentId == assignedStudentId)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.rejectedAt, rejectedAt) || other.rejectedAt == rejectedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.ageDays, ageDays) || other.ageDays == ageDays)&&(identical(other.caseId, caseId) || other.caseId == caseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,patientId,patientName,patientFileNo,diagnosisId,fromClinicId,toClinicId,referredById,const DeepCollectionEquality().hash(_planItemIds),procedure,note,status,sentAt,acceptedById,acceptedAt,assignedStudentId,assignedAt,rejectReason,rejectedAt,completedAt,ageDays,caseId]);
}

@override
String toString() {
    return 'ReferralAssigned(id: $id, patientId: $patientId, patientName: $patientName, patientFileNo: $patientFileNo, diagnosisId: $diagnosisId, fromClinicId: $fromClinicId, toClinicId: $toClinicId, referredById: $referredById, planItemIds: $planItemIds, procedure: $procedure, note: $note, status: $status, sentAt: $sentAt, acceptedById: $acceptedById, acceptedAt: $acceptedAt, assignedStudentId: $assignedStudentId, assignedAt: $assignedAt, rejectReason: $rejectReason, rejectedAt: $rejectedAt, completedAt: $completedAt, ageDays: $ageDays, caseId: $caseId)';
}


}

/// @nodoc
abstract mixin class _$ReferralAssignedCopyWith<$Res> implements $ReferralAssignedCopyWith<$Res> {
  factory _$ReferralAssignedCopyWith(_ReferralAssigned value, $Res Function(_ReferralAssigned) _then) = __$ReferralAssignedCopyWithImpl;
@override @useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int? diagnosisId, int fromClinicId, int toClinicId, int referredById, List<int> planItemIds, String procedure, String note,@JsonKey(unknownEnumValue: ReferralStatus.unknown) ReferralStatus status, DateTime sentAt, int? acceptedById, DateTime? acceptedAt, int? assignedStudentId, DateTime? assignedAt, String rejectReason, DateTime? rejectedAt, DateTime? completedAt, int ageDays, int caseId
});




}
/// @nodoc
class __$ReferralAssignedCopyWithImpl<$Res>
    implements _$ReferralAssignedCopyWith<$Res> {
  __$ReferralAssignedCopyWithImpl(this._self, this._then);

  final _ReferralAssigned _self;
  final $Res Function(_ReferralAssigned) _then;

/// Create a copy of ReferralAssigned
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? diagnosisId = freezed,Object? fromClinicId = null,Object? toClinicId = null,Object? referredById = null,Object? planItemIds = null,Object? procedure = null,Object? note = null,Object? status = null,Object? sentAt = null,Object? acceptedById = freezed,Object? acceptedAt = freezed,Object? assignedStudentId = freezed,Object? assignedAt = freezed,Object? rejectReason = null,Object? rejectedAt = freezed,Object? completedAt = freezed,Object? ageDays = null,Object? caseId = null,}) {
  return _then(_ReferralAssigned(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,diagnosisId: freezed == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int?,fromClinicId: null == fromClinicId ? _self.fromClinicId : fromClinicId // ignore: cast_nullable_to_non_nullable
as int,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,referredById: null == referredById ? _self.referredById : referredById // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self._planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReferralStatus,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,acceptedById: freezed == acceptedById ? _self.acceptedById : acceptedById // ignore: cast_nullable_to_non_nullable
as int?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedStudentId: freezed == assignedStudentId ? _self.assignedStudentId : assignedStudentId // ignore: cast_nullable_to_non_nullable
as int?,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: null == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String,rejectedAt: freezed == rejectedAt ? _self.rejectedAt : rejectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ageDays: null == ageDays ? _self.ageDays : ageDays // ignore: cast_nullable_to_non_nullable
as int,caseId: null == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ReferralCreateRequest {

 int get diagnosisId; List<int> get planItemIds; int get toClinicId; String get procedure; String get note;
/// Create a copy of ReferralCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralCreateRequestCopyWith<ReferralCreateRequest> get copyWith => _$ReferralCreateRequestCopyWithImpl<ReferralCreateRequest>(this as ReferralCreateRequest, _$identity);

  /// Serializes this ReferralCreateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReferralCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReferralCreateRequest&&(identical(other.diagnosisId, _this.diagnosisId) || other.diagnosisId == _this.diagnosisId)&&const DeepCollectionEquality().equals(other.planItemIds, _this.planItemIds)&&(identical(other.toClinicId, _this.toClinicId) || other.toClinicId == _this.toClinicId)&&(identical(other.procedure, _this.procedure) || other.procedure == _this.procedure)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReferralCreateRequest;
  return Object.hash(runtimeType,_this.diagnosisId,const DeepCollectionEquality().hash(_this.planItemIds),_this.toClinicId,_this.procedure,_this.note);
}

@override
String toString() {
  final _this = this as ReferralCreateRequest;
  return 'ReferralCreateRequest(diagnosisId: ${_this.diagnosisId}, planItemIds: ${_this.planItemIds}, toClinicId: ${_this.toClinicId}, procedure: ${_this.procedure}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ReferralCreateRequestCopyWith<$Res>  {
  factory $ReferralCreateRequestCopyWith(ReferralCreateRequest value, $Res Function(ReferralCreateRequest) _then) = _$ReferralCreateRequestCopyWithImpl;
@useResult
$Res call({
 int diagnosisId, List<int> planItemIds, int toClinicId, String procedure, String note
});




}
/// @nodoc
class _$ReferralCreateRequestCopyWithImpl<$Res>
    implements $ReferralCreateRequestCopyWith<$Res> {
  _$ReferralCreateRequestCopyWithImpl(this._self, this._then);

  final ReferralCreateRequest _self;
  final $Res Function(ReferralCreateRequest) _then;

/// Create a copy of ReferralCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? diagnosisId = null,Object? planItemIds = null,Object? toClinicId = null,Object? procedure = null,Object? note = null,}) {
  return _then(ReferralCreateRequest(
diagnosisId: null == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self.planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReferralCreateRequest].
extension ReferralCreateRequestPatterns on ReferralCreateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReferralCreateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReferralCreateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReferralCreateRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReferralCreateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReferralCreateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReferralCreateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int diagnosisId,  List<int> planItemIds,  int toClinicId,  String procedure,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReferralCreateRequest() when $default != null:
return $default(_that.diagnosisId,_that.planItemIds,_that.toClinicId,_that.procedure,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int diagnosisId,  List<int> planItemIds,  int toClinicId,  String procedure,  String note)  $default,) {final _that = this;
switch (_that) {
case _ReferralCreateRequest():
return $default(_that.diagnosisId,_that.planItemIds,_that.toClinicId,_that.procedure,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int diagnosisId,  List<int> planItemIds,  int toClinicId,  String procedure,  String note)?  $default,) {final _that = this;
switch (_that) {
case _ReferralCreateRequest() when $default != null:
return $default(_that.diagnosisId,_that.planItemIds,_that.toClinicId,_that.procedure,_that.note);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _ReferralCreateRequest implements ReferralCreateRequest {
  const _ReferralCreateRequest({required this.diagnosisId, required  List<int> planItemIds, required this.toClinicId, this.procedure = '', this.note = ''}): _planItemIds = planItemIds;
  factory _ReferralCreateRequest.fromJson(Map<String, dynamic> json) => _$ReferralCreateRequestFromJson(json);

@override final  int diagnosisId;
 final  List<int> _planItemIds;
@override List<int> get planItemIds {
  if (_planItemIds is EqualUnmodifiableListView) return _planItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_planItemIds);
}

@override final  int toClinicId;
@override@JsonKey() final  String procedure;
@override@JsonKey() final  String note;

/// Create a copy of ReferralCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralCreateRequestCopyWith<_ReferralCreateRequest> get copyWith => __$ReferralCreateRequestCopyWithImpl<_ReferralCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReferralCreateRequest&&(identical(other.diagnosisId, diagnosisId) || other.diagnosisId == diagnosisId)&&const DeepCollectionEquality().equals(other.planItemIds, _planItemIds)&&(identical(other.toClinicId, toClinicId) || other.toClinicId == toClinicId)&&(identical(other.procedure, procedure) || other.procedure == procedure)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,diagnosisId,const DeepCollectionEquality().hash(_planItemIds),toClinicId,procedure,note);
}

@override
String toString() {
    return 'ReferralCreateRequest(diagnosisId: $diagnosisId, planItemIds: $planItemIds, toClinicId: $toClinicId, procedure: $procedure, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ReferralCreateRequestCopyWith<$Res> implements $ReferralCreateRequestCopyWith<$Res> {
  factory _$ReferralCreateRequestCopyWith(_ReferralCreateRequest value, $Res Function(_ReferralCreateRequest) _then) = __$ReferralCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 int diagnosisId, List<int> planItemIds, int toClinicId, String procedure, String note
});




}
/// @nodoc
class __$ReferralCreateRequestCopyWithImpl<$Res>
    implements _$ReferralCreateRequestCopyWith<$Res> {
  __$ReferralCreateRequestCopyWithImpl(this._self, this._then);

  final _ReferralCreateRequest _self;
  final $Res Function(_ReferralCreateRequest) _then;

/// Create a copy of ReferralCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? diagnosisId = null,Object? planItemIds = null,Object? toClinicId = null,Object? procedure = null,Object? note = null,}) {
  return _then(_ReferralCreateRequest(
diagnosisId: null == diagnosisId ? _self.diagnosisId : diagnosisId // ignore: cast_nullable_to_non_nullable
as int,planItemIds: null == planItemIds ? _self._planItemIds : planItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,toClinicId: null == toClinicId ? _self.toClinicId : toClinicId // ignore: cast_nullable_to_non_nullable
as int,procedure: null == procedure ? _self.procedure : procedure // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReferralRejectRequest {

 String get reason;
/// Create a copy of ReferralRejectRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralRejectRequestCopyWith<ReferralRejectRequest> get copyWith => _$ReferralRejectRequestCopyWithImpl<ReferralRejectRequest>(this as ReferralRejectRequest, _$identity);

  /// Serializes this ReferralRejectRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReferralRejectRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReferralRejectRequest&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReferralRejectRequest;
  return Object.hash(runtimeType,_this.reason);
}

@override
String toString() {
  final _this = this as ReferralRejectRequest;
  return 'ReferralRejectRequest(reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ReferralRejectRequestCopyWith<$Res>  {
  factory $ReferralRejectRequestCopyWith(ReferralRejectRequest value, $Res Function(ReferralRejectRequest) _then) = _$ReferralRejectRequestCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$ReferralRejectRequestCopyWithImpl<$Res>
    implements $ReferralRejectRequestCopyWith<$Res> {
  _$ReferralRejectRequestCopyWithImpl(this._self, this._then);

  final ReferralRejectRequest _self;
  final $Res Function(ReferralRejectRequest) _then;

/// Create a copy of ReferralRejectRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,}) {
  return _then(ReferralRejectRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReferralRejectRequest].
extension ReferralRejectRequestPatterns on ReferralRejectRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReferralRejectRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReferralRejectRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReferralRejectRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReferralRejectRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReferralRejectRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReferralRejectRequest() when $default != null:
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
case _ReferralRejectRequest() when $default != null:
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
case _ReferralRejectRequest():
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
case _ReferralRejectRequest() when $default != null:
return $default(_that.reason);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _ReferralRejectRequest implements ReferralRejectRequest {
  const _ReferralRejectRequest({required this.reason});
  factory _ReferralRejectRequest.fromJson(Map<String, dynamic> json) => _$ReferralRejectRequestFromJson(json);

@override final  String reason;

/// Create a copy of ReferralRejectRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralRejectRequestCopyWith<_ReferralRejectRequest> get copyWith => __$ReferralRejectRequestCopyWithImpl<_ReferralRejectRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralRejectRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReferralRejectRequest&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'ReferralRejectRequest(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ReferralRejectRequestCopyWith<$Res> implements $ReferralRejectRequestCopyWith<$Res> {
  factory _$ReferralRejectRequestCopyWith(_ReferralRejectRequest value, $Res Function(_ReferralRejectRequest) _then) = __$ReferralRejectRequestCopyWithImpl;
@override @useResult
$Res call({
 String reason
});




}
/// @nodoc
class __$ReferralRejectRequestCopyWithImpl<$Res>
    implements _$ReferralRejectRequestCopyWith<$Res> {
  __$ReferralRejectRequestCopyWithImpl(this._self, this._then);

  final _ReferralRejectRequest _self;
  final $Res Function(_ReferralRejectRequest) _then;

/// Create a copy of ReferralRejectRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(_ReferralRejectRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReferralAssignRequest {

 int get studentId;
/// Create a copy of ReferralAssignRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralAssignRequestCopyWith<ReferralAssignRequest> get copyWith => _$ReferralAssignRequestCopyWithImpl<ReferralAssignRequest>(this as ReferralAssignRequest, _$identity);

  /// Serializes this ReferralAssignRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReferralAssignRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReferralAssignRequest&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReferralAssignRequest;
  return Object.hash(runtimeType,_this.studentId);
}

@override
String toString() {
  final _this = this as ReferralAssignRequest;
  return 'ReferralAssignRequest(studentId: ${_this.studentId})';
}


}

/// @nodoc
abstract mixin class $ReferralAssignRequestCopyWith<$Res>  {
  factory $ReferralAssignRequestCopyWith(ReferralAssignRequest value, $Res Function(ReferralAssignRequest) _then) = _$ReferralAssignRequestCopyWithImpl;
@useResult
$Res call({
 int studentId
});




}
/// @nodoc
class _$ReferralAssignRequestCopyWithImpl<$Res>
    implements $ReferralAssignRequestCopyWith<$Res> {
  _$ReferralAssignRequestCopyWithImpl(this._self, this._then);

  final ReferralAssignRequest _self;
  final $Res Function(ReferralAssignRequest) _then;

/// Create a copy of ReferralAssignRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,}) {
  return _then(ReferralAssignRequest(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReferralAssignRequest].
extension ReferralAssignRequestPatterns on ReferralAssignRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReferralAssignRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReferralAssignRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReferralAssignRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReferralAssignRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReferralAssignRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReferralAssignRequest() when $default != null:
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
case _ReferralAssignRequest() when $default != null:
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
case _ReferralAssignRequest():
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
case _ReferralAssignRequest() when $default != null:
return $default(_that.studentId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _ReferralAssignRequest implements ReferralAssignRequest {
  const _ReferralAssignRequest({required this.studentId});
  factory _ReferralAssignRequest.fromJson(Map<String, dynamic> json) => _$ReferralAssignRequestFromJson(json);

@override final  int studentId;

/// Create a copy of ReferralAssignRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralAssignRequestCopyWith<_ReferralAssignRequest> get copyWith => __$ReferralAssignRequestCopyWithImpl<_ReferralAssignRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralAssignRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReferralAssignRequest&&(identical(other.studentId, studentId) || other.studentId == studentId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId);
}

@override
String toString() {
    return 'ReferralAssignRequest(studentId: $studentId)';
}


}

/// @nodoc
abstract mixin class _$ReferralAssignRequestCopyWith<$Res> implements $ReferralAssignRequestCopyWith<$Res> {
  factory _$ReferralAssignRequestCopyWith(_ReferralAssignRequest value, $Res Function(_ReferralAssignRequest) _then) = __$ReferralAssignRequestCopyWithImpl;
@override @useResult
$Res call({
 int studentId
});




}
/// @nodoc
class __$ReferralAssignRequestCopyWithImpl<$Res>
    implements _$ReferralAssignRequestCopyWith<$Res> {
  __$ReferralAssignRequestCopyWithImpl(this._self, this._then);

  final _ReferralAssignRequest _self;
  final $Res Function(_ReferralAssignRequest) _then;

/// Create a copy of ReferralAssignRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,}) {
  return _then(_ReferralAssignRequest(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Candidate {

 int get studentId; int get enrollmentId; int get courseId; String get nameAr; String get nameEn; String? get universityId; int get completedCount; int get requiredCount;
/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CandidateCopyWith<Candidate> get copyWith => _$CandidateCopyWithImpl<Candidate>(this as Candidate, _$identity);

  /// Serializes this Candidate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Candidate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Candidate&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.enrollmentId, _this.enrollmentId) || other.enrollmentId == _this.enrollmentId)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.universityId, _this.universityId) || other.universityId == _this.universityId)&&(identical(other.completedCount, _this.completedCount) || other.completedCount == _this.completedCount)&&(identical(other.requiredCount, _this.requiredCount) || other.requiredCount == _this.requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Candidate;
  return Object.hash(runtimeType,_this.studentId,_this.enrollmentId,_this.courseId,_this.nameAr,_this.nameEn,_this.universityId,_this.completedCount,_this.requiredCount);
}

@override
String toString() {
  final _this = this as Candidate;
  return 'Candidate(studentId: ${_this.studentId}, enrollmentId: ${_this.enrollmentId}, courseId: ${_this.courseId}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, universityId: ${_this.universityId}, completedCount: ${_this.completedCount}, requiredCount: ${_this.requiredCount})';
}


}

/// @nodoc
abstract mixin class $CandidateCopyWith<$Res>  {
  factory $CandidateCopyWith(Candidate value, $Res Function(Candidate) _then) = _$CandidateCopyWithImpl;
@useResult
$Res call({
 int studentId, int enrollmentId, int courseId, String nameAr, String nameEn, String? universityId, int completedCount, int requiredCount
});




}
/// @nodoc
class _$CandidateCopyWithImpl<$Res>
    implements $CandidateCopyWith<$Res> {
  _$CandidateCopyWithImpl(this._self, this._then);

  final Candidate _self;
  final $Res Function(Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? studentId = null,Object? enrollmentId = null,Object? courseId = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? completedCount = null,Object? requiredCount = null,}) {
  return _then(Candidate(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,enrollmentId: null == enrollmentId ? _self.enrollmentId : enrollmentId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Candidate].
extension CandidatePatterns on Candidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Candidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Candidate value)  $default,){
final _that = this;
switch (_that) {
case _Candidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Candidate value)?  $default,){
final _that = this;
switch (_that) {
case _Candidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int studentId,  int enrollmentId,  int courseId,  String nameAr,  String nameEn,  String? universityId,  int completedCount,  int requiredCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.studentId,_that.enrollmentId,_that.courseId,_that.nameAr,_that.nameEn,_that.universityId,_that.completedCount,_that.requiredCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int studentId,  int enrollmentId,  int courseId,  String nameAr,  String nameEn,  String? universityId,  int completedCount,  int requiredCount)  $default,) {final _that = this;
switch (_that) {
case _Candidate():
return $default(_that.studentId,_that.enrollmentId,_that.courseId,_that.nameAr,_that.nameEn,_that.universityId,_that.completedCount,_that.requiredCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int studentId,  int enrollmentId,  int courseId,  String nameAr,  String nameEn,  String? universityId,  int completedCount,  int requiredCount)?  $default,) {final _that = this;
switch (_that) {
case _Candidate() when $default != null:
return $default(_that.studentId,_that.enrollmentId,_that.courseId,_that.nameAr,_that.nameEn,_that.universityId,_that.completedCount,_that.requiredCount);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Candidate implements Candidate {
  const _Candidate({required this.studentId, required this.enrollmentId, required this.courseId, required this.nameAr, required this.nameEn, required this.universityId, required this.completedCount, required this.requiredCount});
  factory _Candidate.fromJson(Map<String, dynamic> json) => _$CandidateFromJson(json);

@override final  int studentId;
@override final  int enrollmentId;
@override final  int courseId;
@override final  String nameAr;
@override final  String nameEn;
@override final  String? universityId;
@override final  int completedCount;
@override final  int requiredCount;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CandidateCopyWith<_Candidate> get copyWith => __$CandidateCopyWithImpl<_Candidate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CandidateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Candidate&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.enrollmentId, enrollmentId) || other.enrollmentId == enrollmentId)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.universityId, universityId) || other.universityId == universityId)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount)&&(identical(other.requiredCount, requiredCount) || other.requiredCount == requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,studentId,enrollmentId,courseId,nameAr,nameEn,universityId,completedCount,requiredCount);
}

@override
String toString() {
    return 'Candidate(studentId: $studentId, enrollmentId: $enrollmentId, courseId: $courseId, nameAr: $nameAr, nameEn: $nameEn, universityId: $universityId, completedCount: $completedCount, requiredCount: $requiredCount)';
}


}

/// @nodoc
abstract mixin class _$CandidateCopyWith<$Res> implements $CandidateCopyWith<$Res> {
  factory _$CandidateCopyWith(_Candidate value, $Res Function(_Candidate) _then) = __$CandidateCopyWithImpl;
@override @useResult
$Res call({
 int studentId, int enrollmentId, int courseId, String nameAr, String nameEn, String? universityId, int completedCount, int requiredCount
});




}
/// @nodoc
class __$CandidateCopyWithImpl<$Res>
    implements _$CandidateCopyWith<$Res> {
  __$CandidateCopyWithImpl(this._self, this._then);

  final _Candidate _self;
  final $Res Function(_Candidate) _then;

/// Create a copy of Candidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? studentId = null,Object? enrollmentId = null,Object? courseId = null,Object? nameAr = null,Object? nameEn = null,Object? universityId = freezed,Object? completedCount = null,Object? requiredCount = null,}) {
  return _then(_Candidate(
studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,enrollmentId: null == enrollmentId ? _self.enrollmentId : enrollmentId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,universityId: freezed == universityId ? _self.universityId : universityId // ignore: cast_nullable_to_non_nullable
as String?,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
