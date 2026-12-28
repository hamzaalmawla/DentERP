// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diagnoses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Diagnosis {

 int get id; int get patientId; int get studentId; int get clinicId;@JsonKey(unknownEnumValue: DiagnosisStatus.unknown) DiagnosisStatus get status; int get version; int? get previousId; int? get supervisorId; String get chiefComplaint; List<HistoryAnswer> get medicalHistory; List<ToothFinding> get toothFindings; List<SoftTissueFinding> get softTissueFindings; String get softTissueNotes; List<IndexScore> get indexScores; String get xrayFindings; List<int> get xrayMediaIds; String get diagnosisText; List<PlanItem> get planItems; String get returnComment; DateTime get createdAt; DateTime? get submittedAt; DateTime? get returnedAt; DateTime? get approvedAt;
/// Create a copy of Diagnosis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiagnosisCopyWith<Diagnosis> get copyWith => _$DiagnosisCopyWithImpl<Diagnosis>(this as Diagnosis, _$identity);

  /// Serializes this Diagnosis to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Diagnosis;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Diagnosis&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.previousId, _this.previousId) || other.previousId == _this.previousId)&&(identical(other.supervisorId, _this.supervisorId) || other.supervisorId == _this.supervisorId)&&(identical(other.chiefComplaint, _this.chiefComplaint) || other.chiefComplaint == _this.chiefComplaint)&&const DeepCollectionEquality().equals(other.medicalHistory, _this.medicalHistory)&&const DeepCollectionEquality().equals(other.toothFindings, _this.toothFindings)&&const DeepCollectionEquality().equals(other.softTissueFindings, _this.softTissueFindings)&&(identical(other.softTissueNotes, _this.softTissueNotes) || other.softTissueNotes == _this.softTissueNotes)&&const DeepCollectionEquality().equals(other.indexScores, _this.indexScores)&&(identical(other.xrayFindings, _this.xrayFindings) || other.xrayFindings == _this.xrayFindings)&&const DeepCollectionEquality().equals(other.xrayMediaIds, _this.xrayMediaIds)&&(identical(other.diagnosisText, _this.diagnosisText) || other.diagnosisText == _this.diagnosisText)&&const DeepCollectionEquality().equals(other.planItems, _this.planItems)&&(identical(other.returnComment, _this.returnComment) || other.returnComment == _this.returnComment)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.returnedAt, _this.returnedAt) || other.returnedAt == _this.returnedAt)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Diagnosis;
  return Object.hashAll([runtimeType,_this.id,_this.patientId,_this.studentId,_this.clinicId,_this.status,_this.version,_this.previousId,_this.supervisorId,_this.chiefComplaint,const DeepCollectionEquality().hash(_this.medicalHistory),const DeepCollectionEquality().hash(_this.toothFindings),const DeepCollectionEquality().hash(_this.softTissueFindings),_this.softTissueNotes,const DeepCollectionEquality().hash(_this.indexScores),_this.xrayFindings,const DeepCollectionEquality().hash(_this.xrayMediaIds),_this.diagnosisText,const DeepCollectionEquality().hash(_this.planItems),_this.returnComment,_this.createdAt,_this.submittedAt,_this.returnedAt,_this.approvedAt]);
}

@override
String toString() {
  final _this = this as Diagnosis;
  return 'Diagnosis(id: ${_this.id}, patientId: ${_this.patientId}, studentId: ${_this.studentId}, clinicId: ${_this.clinicId}, status: ${_this.status}, version: ${_this.version}, previousId: ${_this.previousId}, supervisorId: ${_this.supervisorId}, chiefComplaint: ${_this.chiefComplaint}, medicalHistory: ${_this.medicalHistory}, toothFindings: ${_this.toothFindings}, softTissueFindings: ${_this.softTissueFindings}, softTissueNotes: ${_this.softTissueNotes}, indexScores: ${_this.indexScores}, xrayFindings: ${_this.xrayFindings}, xrayMediaIds: ${_this.xrayMediaIds}, diagnosisText: ${_this.diagnosisText}, planItems: ${_this.planItems}, returnComment: ${_this.returnComment}, createdAt: ${_this.createdAt}, submittedAt: ${_this.submittedAt}, returnedAt: ${_this.returnedAt}, approvedAt: ${_this.approvedAt})';
}


}

/// @nodoc
abstract mixin class $DiagnosisCopyWith<$Res>  {
  factory $DiagnosisCopyWith(Diagnosis value, $Res Function(Diagnosis) _then) = _$DiagnosisCopyWithImpl;
@useResult
$Res call({
 int id, int patientId, int studentId, int clinicId,@JsonKey(unknownEnumValue: DiagnosisStatus.unknown) DiagnosisStatus status, int version, int? previousId, int? supervisorId, String chiefComplaint, List<HistoryAnswer> medicalHistory, List<ToothFinding> toothFindings, List<SoftTissueFinding> softTissueFindings, String softTissueNotes, List<IndexScore> indexScores, String xrayFindings, List<int> xrayMediaIds, String diagnosisText, List<PlanItem> planItems, String returnComment, DateTime createdAt, DateTime? submittedAt, DateTime? returnedAt, DateTime? approvedAt
});




}
/// @nodoc
class _$DiagnosisCopyWithImpl<$Res>
    implements $DiagnosisCopyWith<$Res> {
  _$DiagnosisCopyWithImpl(this._self, this._then);

  final Diagnosis _self;
  final $Res Function(Diagnosis) _then;

/// Create a copy of Diagnosis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? studentId = null,Object? clinicId = null,Object? status = null,Object? version = null,Object? previousId = freezed,Object? supervisorId = freezed,Object? chiefComplaint = null,Object? medicalHistory = null,Object? toothFindings = null,Object? softTissueFindings = null,Object? softTissueNotes = null,Object? indexScores = null,Object? xrayFindings = null,Object? xrayMediaIds = null,Object? diagnosisText = null,Object? planItems = null,Object? returnComment = null,Object? createdAt = null,Object? submittedAt = freezed,Object? returnedAt = freezed,Object? approvedAt = freezed,}) {
  return _then(Diagnosis(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DiagnosisStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,previousId: freezed == previousId ? _self.previousId : previousId // ignore: cast_nullable_to_non_nullable
as int?,supervisorId: freezed == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int?,chiefComplaint: null == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String,medicalHistory: null == medicalHistory ? _self.medicalHistory : medicalHistory // ignore: cast_nullable_to_non_nullable
as List<HistoryAnswer>,toothFindings: null == toothFindings ? _self.toothFindings : toothFindings // ignore: cast_nullable_to_non_nullable
as List<ToothFinding>,softTissueFindings: null == softTissueFindings ? _self.softTissueFindings : softTissueFindings // ignore: cast_nullable_to_non_nullable
as List<SoftTissueFinding>,softTissueNotes: null == softTissueNotes ? _self.softTissueNotes : softTissueNotes // ignore: cast_nullable_to_non_nullable
as String,indexScores: null == indexScores ? _self.indexScores : indexScores // ignore: cast_nullable_to_non_nullable
as List<IndexScore>,xrayFindings: null == xrayFindings ? _self.xrayFindings : xrayFindings // ignore: cast_nullable_to_non_nullable
as String,xrayMediaIds: null == xrayMediaIds ? _self.xrayMediaIds : xrayMediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,diagnosisText: null == diagnosisText ? _self.diagnosisText : diagnosisText // ignore: cast_nullable_to_non_nullable
as String,planItems: null == planItems ? _self.planItems : planItems // ignore: cast_nullable_to_non_nullable
as List<PlanItem>,returnComment: null == returnComment ? _self.returnComment : returnComment // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Diagnosis].
extension DiagnosisPatterns on Diagnosis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Diagnosis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Diagnosis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Diagnosis value)  $default,){
final _that = this;
switch (_that) {
case _Diagnosis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Diagnosis value)?  $default,){
final _that = this;
switch (_that) {
case _Diagnosis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int patientId,  int studentId,  int clinicId, @JsonKey(unknownEnumValue: DiagnosisStatus.unknown)  DiagnosisStatus status,  int version,  int? previousId,  int? supervisorId,  String chiefComplaint,  List<HistoryAnswer> medicalHistory,  List<ToothFinding> toothFindings,  List<SoftTissueFinding> softTissueFindings,  String softTissueNotes,  List<IndexScore> indexScores,  String xrayFindings,  List<int> xrayMediaIds,  String diagnosisText,  List<PlanItem> planItems,  String returnComment,  DateTime createdAt,  DateTime? submittedAt,  DateTime? returnedAt,  DateTime? approvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Diagnosis() when $default != null:
return $default(_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.status,_that.version,_that.previousId,_that.supervisorId,_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems,_that.returnComment,_that.createdAt,_that.submittedAt,_that.returnedAt,_that.approvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int patientId,  int studentId,  int clinicId, @JsonKey(unknownEnumValue: DiagnosisStatus.unknown)  DiagnosisStatus status,  int version,  int? previousId,  int? supervisorId,  String chiefComplaint,  List<HistoryAnswer> medicalHistory,  List<ToothFinding> toothFindings,  List<SoftTissueFinding> softTissueFindings,  String softTissueNotes,  List<IndexScore> indexScores,  String xrayFindings,  List<int> xrayMediaIds,  String diagnosisText,  List<PlanItem> planItems,  String returnComment,  DateTime createdAt,  DateTime? submittedAt,  DateTime? returnedAt,  DateTime? approvedAt)  $default,) {final _that = this;
switch (_that) {
case _Diagnosis():
return $default(_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.status,_that.version,_that.previousId,_that.supervisorId,_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems,_that.returnComment,_that.createdAt,_that.submittedAt,_that.returnedAt,_that.approvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int patientId,  int studentId,  int clinicId, @JsonKey(unknownEnumValue: DiagnosisStatus.unknown)  DiagnosisStatus status,  int version,  int? previousId,  int? supervisorId,  String chiefComplaint,  List<HistoryAnswer> medicalHistory,  List<ToothFinding> toothFindings,  List<SoftTissueFinding> softTissueFindings,  String softTissueNotes,  List<IndexScore> indexScores,  String xrayFindings,  List<int> xrayMediaIds,  String diagnosisText,  List<PlanItem> planItems,  String returnComment,  DateTime createdAt,  DateTime? submittedAt,  DateTime? returnedAt,  DateTime? approvedAt)?  $default,) {final _that = this;
switch (_that) {
case _Diagnosis() when $default != null:
return $default(_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.status,_that.version,_that.previousId,_that.supervisorId,_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems,_that.returnComment,_that.createdAt,_that.submittedAt,_that.returnedAt,_that.approvedAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Diagnosis implements Diagnosis {
  const _Diagnosis({required this.id, required this.patientId, required this.studentId, required this.clinicId, @JsonKey(unknownEnumValue: DiagnosisStatus.unknown) required this.status, required this.version, required this.previousId, required this.supervisorId, required this.chiefComplaint, required  List<HistoryAnswer> medicalHistory, required  List<ToothFinding> toothFindings, required  List<SoftTissueFinding> softTissueFindings, required this.softTissueNotes, required  List<IndexScore> indexScores, required this.xrayFindings, required  List<int> xrayMediaIds, required this.diagnosisText, required  List<PlanItem> planItems, required this.returnComment, required this.createdAt, required this.submittedAt, required this.returnedAt, required this.approvedAt}): _medicalHistory = medicalHistory,_toothFindings = toothFindings,_softTissueFindings = softTissueFindings,_indexScores = indexScores,_xrayMediaIds = xrayMediaIds,_planItems = planItems;
  factory _Diagnosis.fromJson(Map<String, dynamic> json) => _$DiagnosisFromJson(json);

@override final  int id;
@override final  int patientId;
@override final  int studentId;
@override final  int clinicId;
@override@JsonKey(unknownEnumValue: DiagnosisStatus.unknown) final  DiagnosisStatus status;
@override final  int version;
@override final  int? previousId;
@override final  int? supervisorId;
@override final  String chiefComplaint;
 final  List<HistoryAnswer> _medicalHistory;
@override List<HistoryAnswer> get medicalHistory {
  if (_medicalHistory is EqualUnmodifiableListView) return _medicalHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medicalHistory);
}

 final  List<ToothFinding> _toothFindings;
@override List<ToothFinding> get toothFindings {
  if (_toothFindings is EqualUnmodifiableListView) return _toothFindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toothFindings);
}

 final  List<SoftTissueFinding> _softTissueFindings;
@override List<SoftTissueFinding> get softTissueFindings {
  if (_softTissueFindings is EqualUnmodifiableListView) return _softTissueFindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_softTissueFindings);
}

@override final  String softTissueNotes;
 final  List<IndexScore> _indexScores;
@override List<IndexScore> get indexScores {
  if (_indexScores is EqualUnmodifiableListView) return _indexScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_indexScores);
}

@override final  String xrayFindings;
 final  List<int> _xrayMediaIds;
@override List<int> get xrayMediaIds {
  if (_xrayMediaIds is EqualUnmodifiableListView) return _xrayMediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_xrayMediaIds);
}

@override final  String diagnosisText;
 final  List<PlanItem> _planItems;
@override List<PlanItem> get planItems {
  if (_planItems is EqualUnmodifiableListView) return _planItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_planItems);
}

@override final  String returnComment;
@override final  DateTime createdAt;
@override final  DateTime? submittedAt;
@override final  DateTime? returnedAt;
@override final  DateTime? approvedAt;

/// Create a copy of Diagnosis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiagnosisCopyWith<_Diagnosis> get copyWith => __$DiagnosisCopyWithImpl<_Diagnosis>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiagnosisToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Diagnosis&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.status, status) || other.status == status)&&(identical(other.version, version) || other.version == version)&&(identical(other.previousId, previousId) || other.previousId == previousId)&&(identical(other.supervisorId, supervisorId) || other.supervisorId == supervisorId)&&(identical(other.chiefComplaint, chiefComplaint) || other.chiefComplaint == chiefComplaint)&&const DeepCollectionEquality().equals(other.medicalHistory, _medicalHistory)&&const DeepCollectionEquality().equals(other.toothFindings, _toothFindings)&&const DeepCollectionEquality().equals(other.softTissueFindings, _softTissueFindings)&&(identical(other.softTissueNotes, softTissueNotes) || other.softTissueNotes == softTissueNotes)&&const DeepCollectionEquality().equals(other.indexScores, _indexScores)&&(identical(other.xrayFindings, xrayFindings) || other.xrayFindings == xrayFindings)&&const DeepCollectionEquality().equals(other.xrayMediaIds, _xrayMediaIds)&&(identical(other.diagnosisText, diagnosisText) || other.diagnosisText == diagnosisText)&&const DeepCollectionEquality().equals(other.planItems, _planItems)&&(identical(other.returnComment, returnComment) || other.returnComment == returnComment)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.returnedAt, returnedAt) || other.returnedAt == returnedAt)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,patientId,studentId,clinicId,status,version,previousId,supervisorId,chiefComplaint,const DeepCollectionEquality().hash(_medicalHistory),const DeepCollectionEquality().hash(_toothFindings),const DeepCollectionEquality().hash(_softTissueFindings),softTissueNotes,const DeepCollectionEquality().hash(_indexScores),xrayFindings,const DeepCollectionEquality().hash(_xrayMediaIds),diagnosisText,const DeepCollectionEquality().hash(_planItems),returnComment,createdAt,submittedAt,returnedAt,approvedAt]);
}

@override
String toString() {
    return 'Diagnosis(id: $id, patientId: $patientId, studentId: $studentId, clinicId: $clinicId, status: $status, version: $version, previousId: $previousId, supervisorId: $supervisorId, chiefComplaint: $chiefComplaint, medicalHistory: $medicalHistory, toothFindings: $toothFindings, softTissueFindings: $softTissueFindings, softTissueNotes: $softTissueNotes, indexScores: $indexScores, xrayFindings: $xrayFindings, xrayMediaIds: $xrayMediaIds, diagnosisText: $diagnosisText, planItems: $planItems, returnComment: $returnComment, createdAt: $createdAt, submittedAt: $submittedAt, returnedAt: $returnedAt, approvedAt: $approvedAt)';
}


}

/// @nodoc
abstract mixin class _$DiagnosisCopyWith<$Res> implements $DiagnosisCopyWith<$Res> {
  factory _$DiagnosisCopyWith(_Diagnosis value, $Res Function(_Diagnosis) _then) = __$DiagnosisCopyWithImpl;
@override @useResult
$Res call({
 int id, int patientId, int studentId, int clinicId,@JsonKey(unknownEnumValue: DiagnosisStatus.unknown) DiagnosisStatus status, int version, int? previousId, int? supervisorId, String chiefComplaint, List<HistoryAnswer> medicalHistory, List<ToothFinding> toothFindings, List<SoftTissueFinding> softTissueFindings, String softTissueNotes, List<IndexScore> indexScores, String xrayFindings, List<int> xrayMediaIds, String diagnosisText, List<PlanItem> planItems, String returnComment, DateTime createdAt, DateTime? submittedAt, DateTime? returnedAt, DateTime? approvedAt
});




}
/// @nodoc
class __$DiagnosisCopyWithImpl<$Res>
    implements _$DiagnosisCopyWith<$Res> {
  __$DiagnosisCopyWithImpl(this._self, this._then);

  final _Diagnosis _self;
  final $Res Function(_Diagnosis) _then;

/// Create a copy of Diagnosis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? studentId = null,Object? clinicId = null,Object? status = null,Object? version = null,Object? previousId = freezed,Object? supervisorId = freezed,Object? chiefComplaint = null,Object? medicalHistory = null,Object? toothFindings = null,Object? softTissueFindings = null,Object? softTissueNotes = null,Object? indexScores = null,Object? xrayFindings = null,Object? xrayMediaIds = null,Object? diagnosisText = null,Object? planItems = null,Object? returnComment = null,Object? createdAt = null,Object? submittedAt = freezed,Object? returnedAt = freezed,Object? approvedAt = freezed,}) {
  return _then(_Diagnosis(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DiagnosisStatus,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,previousId: freezed == previousId ? _self.previousId : previousId // ignore: cast_nullable_to_non_nullable
as int?,supervisorId: freezed == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int?,chiefComplaint: null == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String,medicalHistory: null == medicalHistory ? _self._medicalHistory : medicalHistory // ignore: cast_nullable_to_non_nullable
as List<HistoryAnswer>,toothFindings: null == toothFindings ? _self._toothFindings : toothFindings // ignore: cast_nullable_to_non_nullable
as List<ToothFinding>,softTissueFindings: null == softTissueFindings ? _self._softTissueFindings : softTissueFindings // ignore: cast_nullable_to_non_nullable
as List<SoftTissueFinding>,softTissueNotes: null == softTissueNotes ? _self.softTissueNotes : softTissueNotes // ignore: cast_nullable_to_non_nullable
as String,indexScores: null == indexScores ? _self._indexScores : indexScores // ignore: cast_nullable_to_non_nullable
as List<IndexScore>,xrayFindings: null == xrayFindings ? _self.xrayFindings : xrayFindings // ignore: cast_nullable_to_non_nullable
as String,xrayMediaIds: null == xrayMediaIds ? _self._xrayMediaIds : xrayMediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,diagnosisText: null == diagnosisText ? _self.diagnosisText : diagnosisText // ignore: cast_nullable_to_non_nullable
as String,planItems: null == planItems ? _self._planItems : planItems // ignore: cast_nullable_to_non_nullable
as List<PlanItem>,returnComment: null == returnComment ? _self.returnComment : returnComment // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$HistoryAnswer {

 int get itemId; String get answer; String get details;
/// Create a copy of HistoryAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryAnswerCopyWith<HistoryAnswer> get copyWith => _$HistoryAnswerCopyWithImpl<HistoryAnswer>(this as HistoryAnswer, _$identity);

  /// Serializes this HistoryAnswer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistoryAnswer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryAnswer&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&(identical(other.details, _this.details) || other.details == _this.details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistoryAnswer;
  return Object.hash(runtimeType,_this.itemId,_this.answer,_this.details);
}

@override
String toString() {
  final _this = this as HistoryAnswer;
  return 'HistoryAnswer(itemId: ${_this.itemId}, answer: ${_this.answer}, details: ${_this.details})';
}


}

/// @nodoc
abstract mixin class $HistoryAnswerCopyWith<$Res>  {
  factory $HistoryAnswerCopyWith(HistoryAnswer value, $Res Function(HistoryAnswer) _then) = _$HistoryAnswerCopyWithImpl;
@useResult
$Res call({
 int itemId, String answer, String details
});




}
/// @nodoc
class _$HistoryAnswerCopyWithImpl<$Res>
    implements $HistoryAnswerCopyWith<$Res> {
  _$HistoryAnswerCopyWithImpl(this._self, this._then);

  final HistoryAnswer _self;
  final $Res Function(HistoryAnswer) _then;

/// Create a copy of HistoryAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? answer = null,Object? details = null,}) {
  return _then(HistoryAnswer(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryAnswer].
extension HistoryAnswerPatterns on HistoryAnswer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryAnswer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryAnswer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryAnswer value)  $default,){
final _that = this;
switch (_that) {
case _HistoryAnswer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryAnswer value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryAnswer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itemId,  String answer,  String details)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryAnswer() when $default != null:
return $default(_that.itemId,_that.answer,_that.details);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itemId,  String answer,  String details)  $default,) {final _that = this;
switch (_that) {
case _HistoryAnswer():
return $default(_that.itemId,_that.answer,_that.details);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itemId,  String answer,  String details)?  $default,) {final _that = this;
switch (_that) {
case _HistoryAnswer() when $default != null:
return $default(_that.itemId,_that.answer,_that.details);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _HistoryAnswer implements HistoryAnswer {
  const _HistoryAnswer({required this.itemId, required this.answer, this.details = ''});
  factory _HistoryAnswer.fromJson(Map<String, dynamic> json) => _$HistoryAnswerFromJson(json);

@override final  int itemId;
@override final  String answer;
@override@JsonKey() final  String details;

/// Create a copy of HistoryAnswer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryAnswerCopyWith<_HistoryAnswer> get copyWith => __$HistoryAnswerCopyWithImpl<_HistoryAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistoryAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryAnswer&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.details, details) || other.details == details));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itemId,answer,details);
}

@override
String toString() {
    return 'HistoryAnswer(itemId: $itemId, answer: $answer, details: $details)';
}


}

/// @nodoc
abstract mixin class _$HistoryAnswerCopyWith<$Res> implements $HistoryAnswerCopyWith<$Res> {
  factory _$HistoryAnswerCopyWith(_HistoryAnswer value, $Res Function(_HistoryAnswer) _then) = __$HistoryAnswerCopyWithImpl;
@override @useResult
$Res call({
 int itemId, String answer, String details
});




}
/// @nodoc
class __$HistoryAnswerCopyWithImpl<$Res>
    implements _$HistoryAnswerCopyWith<$Res> {
  __$HistoryAnswerCopyWithImpl(this._self, this._then);

  final _HistoryAnswer _self;
  final $Res Function(_HistoryAnswer) _then;

/// Create a copy of HistoryAnswer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? answer = null,Object? details = null,}) {
  return _then(_HistoryAnswer(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ToothFinding {

 int get tooth; int get codeId;
/// Create a copy of ToothFinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToothFindingCopyWith<ToothFinding> get copyWith => _$ToothFindingCopyWithImpl<ToothFinding>(this as ToothFinding, _$identity);

  /// Serializes this ToothFinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ToothFinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToothFinding&&(identical(other.tooth, _this.tooth) || other.tooth == _this.tooth)&&(identical(other.codeId, _this.codeId) || other.codeId == _this.codeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ToothFinding;
  return Object.hash(runtimeType,_this.tooth,_this.codeId);
}

@override
String toString() {
  final _this = this as ToothFinding;
  return 'ToothFinding(tooth: ${_this.tooth}, codeId: ${_this.codeId})';
}


}

/// @nodoc
abstract mixin class $ToothFindingCopyWith<$Res>  {
  factory $ToothFindingCopyWith(ToothFinding value, $Res Function(ToothFinding) _then) = _$ToothFindingCopyWithImpl;
@useResult
$Res call({
 int tooth, int codeId
});




}
/// @nodoc
class _$ToothFindingCopyWithImpl<$Res>
    implements $ToothFindingCopyWith<$Res> {
  _$ToothFindingCopyWithImpl(this._self, this._then);

  final ToothFinding _self;
  final $Res Function(ToothFinding) _then;

/// Create a copy of ToothFinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tooth = null,Object? codeId = null,}) {
  return _then(ToothFinding(
tooth: null == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int,codeId: null == codeId ? _self.codeId : codeId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ToothFinding].
extension ToothFindingPatterns on ToothFinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToothFinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToothFinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToothFinding value)  $default,){
final _that = this;
switch (_that) {
case _ToothFinding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToothFinding value)?  $default,){
final _that = this;
switch (_that) {
case _ToothFinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int tooth,  int codeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToothFinding() when $default != null:
return $default(_that.tooth,_that.codeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int tooth,  int codeId)  $default,) {final _that = this;
switch (_that) {
case _ToothFinding():
return $default(_that.tooth,_that.codeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int tooth,  int codeId)?  $default,) {final _that = this;
switch (_that) {
case _ToothFinding() when $default != null:
return $default(_that.tooth,_that.codeId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ToothFinding implements ToothFinding {
  const _ToothFinding({required this.tooth, required this.codeId});
  factory _ToothFinding.fromJson(Map<String, dynamic> json) => _$ToothFindingFromJson(json);

@override final  int tooth;
@override final  int codeId;

/// Create a copy of ToothFinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToothFindingCopyWith<_ToothFinding> get copyWith => __$ToothFindingCopyWithImpl<_ToothFinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToothFindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToothFinding&&(identical(other.tooth, tooth) || other.tooth == tooth)&&(identical(other.codeId, codeId) || other.codeId == codeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tooth,codeId);
}

@override
String toString() {
    return 'ToothFinding(tooth: $tooth, codeId: $codeId)';
}


}

/// @nodoc
abstract mixin class _$ToothFindingCopyWith<$Res> implements $ToothFindingCopyWith<$Res> {
  factory _$ToothFindingCopyWith(_ToothFinding value, $Res Function(_ToothFinding) _then) = __$ToothFindingCopyWithImpl;
@override @useResult
$Res call({
 int tooth, int codeId
});




}
/// @nodoc
class __$ToothFindingCopyWithImpl<$Res>
    implements _$ToothFindingCopyWith<$Res> {
  __$ToothFindingCopyWithImpl(this._self, this._then);

  final _ToothFinding _self;
  final $Res Function(_ToothFinding) _then;

/// Create a copy of ToothFinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tooth = null,Object? codeId = null,}) {
  return _then(_ToothFinding(
tooth: null == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int,codeId: null == codeId ? _self.codeId : codeId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SoftTissueFinding {

 int get siteId; bool get isNormal; String get note;
/// Create a copy of SoftTissueFinding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoftTissueFindingCopyWith<SoftTissueFinding> get copyWith => _$SoftTissueFindingCopyWithImpl<SoftTissueFinding>(this as SoftTissueFinding, _$identity);

  /// Serializes this SoftTissueFinding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SoftTissueFinding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoftTissueFinding&&(identical(other.siteId, _this.siteId) || other.siteId == _this.siteId)&&(identical(other.isNormal, _this.isNormal) || other.isNormal == _this.isNormal)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SoftTissueFinding;
  return Object.hash(runtimeType,_this.siteId,_this.isNormal,_this.note);
}

@override
String toString() {
  final _this = this as SoftTissueFinding;
  return 'SoftTissueFinding(siteId: ${_this.siteId}, isNormal: ${_this.isNormal}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $SoftTissueFindingCopyWith<$Res>  {
  factory $SoftTissueFindingCopyWith(SoftTissueFinding value, $Res Function(SoftTissueFinding) _then) = _$SoftTissueFindingCopyWithImpl;
@useResult
$Res call({
 int siteId, bool isNormal, String note
});




}
/// @nodoc
class _$SoftTissueFindingCopyWithImpl<$Res>
    implements $SoftTissueFindingCopyWith<$Res> {
  _$SoftTissueFindingCopyWithImpl(this._self, this._then);

  final SoftTissueFinding _self;
  final $Res Function(SoftTissueFinding) _then;

/// Create a copy of SoftTissueFinding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? isNormal = null,Object? note = null,}) {
  return _then(SoftTissueFinding(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as int,isNormal: null == isNormal ? _self.isNormal : isNormal // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SoftTissueFinding].
extension SoftTissueFindingPatterns on SoftTissueFinding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoftTissueFinding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoftTissueFinding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoftTissueFinding value)  $default,){
final _that = this;
switch (_that) {
case _SoftTissueFinding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoftTissueFinding value)?  $default,){
final _that = this;
switch (_that) {
case _SoftTissueFinding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int siteId,  bool isNormal,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoftTissueFinding() when $default != null:
return $default(_that.siteId,_that.isNormal,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int siteId,  bool isNormal,  String note)  $default,) {final _that = this;
switch (_that) {
case _SoftTissueFinding():
return $default(_that.siteId,_that.isNormal,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int siteId,  bool isNormal,  String note)?  $default,) {final _that = this;
switch (_that) {
case _SoftTissueFinding() when $default != null:
return $default(_that.siteId,_that.isNormal,_that.note);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _SoftTissueFinding implements SoftTissueFinding {
  const _SoftTissueFinding({required this.siteId, required this.isNormal, this.note = ''});
  factory _SoftTissueFinding.fromJson(Map<String, dynamic> json) => _$SoftTissueFindingFromJson(json);

@override final  int siteId;
@override final  bool isNormal;
@override@JsonKey() final  String note;

/// Create a copy of SoftTissueFinding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoftTissueFindingCopyWith<_SoftTissueFinding> get copyWith => __$SoftTissueFindingCopyWithImpl<_SoftTissueFinding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoftTissueFindingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoftTissueFinding&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.isNormal, isNormal) || other.isNormal == isNormal)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,siteId,isNormal,note);
}

@override
String toString() {
    return 'SoftTissueFinding(siteId: $siteId, isNormal: $isNormal, note: $note)';
}


}

/// @nodoc
abstract mixin class _$SoftTissueFindingCopyWith<$Res> implements $SoftTissueFindingCopyWith<$Res> {
  factory _$SoftTissueFindingCopyWith(_SoftTissueFinding value, $Res Function(_SoftTissueFinding) _then) = __$SoftTissueFindingCopyWithImpl;
@override @useResult
$Res call({
 int siteId, bool isNormal, String note
});




}
/// @nodoc
class __$SoftTissueFindingCopyWithImpl<$Res>
    implements _$SoftTissueFindingCopyWith<$Res> {
  __$SoftTissueFindingCopyWithImpl(this._self, this._then);

  final _SoftTissueFinding _self;
  final $Res Function(_SoftTissueFinding) _then;

/// Create a copy of SoftTissueFinding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? isNormal = null,Object? note = null,}) {
  return _then(_SoftTissueFinding(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as int,isNormal: null == isNormal ? _self.isNormal : isNormal // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$IndexScore {

 int get definitionId; int get score;
/// Create a copy of IndexScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexScoreCopyWith<IndexScore> get copyWith => _$IndexScoreCopyWithImpl<IndexScore>(this as IndexScore, _$identity);

  /// Serializes this IndexScore to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IndexScore;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexScore&&(identical(other.definitionId, _this.definitionId) || other.definitionId == _this.definitionId)&&(identical(other.score, _this.score) || other.score == _this.score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IndexScore;
  return Object.hash(runtimeType,_this.definitionId,_this.score);
}

@override
String toString() {
  final _this = this as IndexScore;
  return 'IndexScore(definitionId: ${_this.definitionId}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $IndexScoreCopyWith<$Res>  {
  factory $IndexScoreCopyWith(IndexScore value, $Res Function(IndexScore) _then) = _$IndexScoreCopyWithImpl;
@useResult
$Res call({
 int definitionId, int score
});




}
/// @nodoc
class _$IndexScoreCopyWithImpl<$Res>
    implements $IndexScoreCopyWith<$Res> {
  _$IndexScoreCopyWithImpl(this._self, this._then);

  final IndexScore _self;
  final $Res Function(IndexScore) _then;

/// Create a copy of IndexScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? definitionId = null,Object? score = null,}) {
  return _then(IndexScore(
definitionId: null == definitionId ? _self.definitionId : definitionId // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [IndexScore].
extension IndexScorePatterns on IndexScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexScore value)  $default,){
final _that = this;
switch (_that) {
case _IndexScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexScore value)?  $default,){
final _that = this;
switch (_that) {
case _IndexScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int definitionId,  int score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexScore() when $default != null:
return $default(_that.definitionId,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int definitionId,  int score)  $default,) {final _that = this;
switch (_that) {
case _IndexScore():
return $default(_that.definitionId,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int definitionId,  int score)?  $default,) {final _that = this;
switch (_that) {
case _IndexScore() when $default != null:
return $default(_that.definitionId,_that.score);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _IndexScore implements IndexScore {
  const _IndexScore({required this.definitionId, required this.score});
  factory _IndexScore.fromJson(Map<String, dynamic> json) => _$IndexScoreFromJson(json);

@override final  int definitionId;
@override final  int score;

/// Create a copy of IndexScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexScoreCopyWith<_IndexScore> get copyWith => __$IndexScoreCopyWithImpl<_IndexScore>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IndexScoreToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexScore&&(identical(other.definitionId, definitionId) || other.definitionId == definitionId)&&(identical(other.score, score) || other.score == score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,definitionId,score);
}

@override
String toString() {
    return 'IndexScore(definitionId: $definitionId, score: $score)';
}


}

/// @nodoc
abstract mixin class _$IndexScoreCopyWith<$Res> implements $IndexScoreCopyWith<$Res> {
  factory _$IndexScoreCopyWith(_IndexScore value, $Res Function(_IndexScore) _then) = __$IndexScoreCopyWithImpl;
@override @useResult
$Res call({
 int definitionId, int score
});




}
/// @nodoc
class __$IndexScoreCopyWithImpl<$Res>
    implements _$IndexScoreCopyWith<$Res> {
  __$IndexScoreCopyWithImpl(this._self, this._then);

  final _IndexScore _self;
  final $Res Function(_IndexScore) _then;

/// Create a copy of IndexScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? definitionId = null,Object? score = null,}) {
  return _then(_IndexScore(
definitionId: null == definitionId ? _self.definitionId : definitionId // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PlanItem {

 int get id; int get treatmentTypeId; int get departmentId; List<int> get teeth; String get note;@JsonKey(unknownEnumValue: PlanItemStatus.unknown) PlanItemStatus get status;
/// Create a copy of PlanItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanItemCopyWith<PlanItem> get copyWith => _$PlanItemCopyWithImpl<PlanItem>(this as PlanItem, _$identity);

  /// Serializes this PlanItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.treatmentTypeId, _this.treatmentTypeId) || other.treatmentTypeId == _this.treatmentTypeId)&&(identical(other.departmentId, _this.departmentId) || other.departmentId == _this.departmentId)&&const DeepCollectionEquality().equals(other.teeth, _this.teeth)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanItem;
  return Object.hash(runtimeType,_this.id,_this.treatmentTypeId,_this.departmentId,const DeepCollectionEquality().hash(_this.teeth),_this.note,_this.status);
}

@override
String toString() {
  final _this = this as PlanItem;
  return 'PlanItem(id: ${_this.id}, treatmentTypeId: ${_this.treatmentTypeId}, departmentId: ${_this.departmentId}, teeth: ${_this.teeth}, note: ${_this.note}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $PlanItemCopyWith<$Res>  {
  factory $PlanItemCopyWith(PlanItem value, $Res Function(PlanItem) _then) = _$PlanItemCopyWithImpl;
@useResult
$Res call({
 int id, int treatmentTypeId, int departmentId, List<int> teeth, String note,@JsonKey(unknownEnumValue: PlanItemStatus.unknown) PlanItemStatus status
});




}
/// @nodoc
class _$PlanItemCopyWithImpl<$Res>
    implements $PlanItemCopyWith<$Res> {
  _$PlanItemCopyWithImpl(this._self, this._then);

  final PlanItem _self;
  final $Res Function(PlanItem) _then;

/// Create a copy of PlanItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? treatmentTypeId = null,Object? departmentId = null,Object? teeth = null,Object? note = null,Object? status = null,}) {
  return _then(PlanItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,treatmentTypeId: null == treatmentTypeId ? _self.treatmentTypeId : treatmentTypeId // ignore: cast_nullable_to_non_nullable
as int,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int,teeth: null == teeth ? _self.teeth : teeth // ignore: cast_nullable_to_non_nullable
as List<int>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlanItemStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanItem].
extension PlanItemPatterns on PlanItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanItem value)  $default,){
final _that = this;
switch (_that) {
case _PlanItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanItem value)?  $default,){
final _that = this;
switch (_that) {
case _PlanItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int treatmentTypeId,  int departmentId,  List<int> teeth,  String note, @JsonKey(unknownEnumValue: PlanItemStatus.unknown)  PlanItemStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanItem() when $default != null:
return $default(_that.id,_that.treatmentTypeId,_that.departmentId,_that.teeth,_that.note,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int treatmentTypeId,  int departmentId,  List<int> teeth,  String note, @JsonKey(unknownEnumValue: PlanItemStatus.unknown)  PlanItemStatus status)  $default,) {final _that = this;
switch (_that) {
case _PlanItem():
return $default(_that.id,_that.treatmentTypeId,_that.departmentId,_that.teeth,_that.note,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int treatmentTypeId,  int departmentId,  List<int> teeth,  String note, @JsonKey(unknownEnumValue: PlanItemStatus.unknown)  PlanItemStatus status)?  $default,) {final _that = this;
switch (_that) {
case _PlanItem() when $default != null:
return $default(_that.id,_that.treatmentTypeId,_that.departmentId,_that.teeth,_that.note,_that.status);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _PlanItem implements PlanItem {
  const _PlanItem({required this.id, required this.treatmentTypeId, required this.departmentId, required  List<int> teeth, required this.note, @JsonKey(unknownEnumValue: PlanItemStatus.unknown) required this.status}): _teeth = teeth;
  factory _PlanItem.fromJson(Map<String, dynamic> json) => _$PlanItemFromJson(json);

@override final  int id;
@override final  int treatmentTypeId;
@override final  int departmentId;
 final  List<int> _teeth;
@override List<int> get teeth {
  if (_teeth is EqualUnmodifiableListView) return _teeth;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_teeth);
}

@override final  String note;
@override@JsonKey(unknownEnumValue: PlanItemStatus.unknown) final  PlanItemStatus status;

/// Create a copy of PlanItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanItemCopyWith<_PlanItem> get copyWith => __$PlanItemCopyWithImpl<_PlanItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanItem&&(identical(other.id, id) || other.id == id)&&(identical(other.treatmentTypeId, treatmentTypeId) || other.treatmentTypeId == treatmentTypeId)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&const DeepCollectionEquality().equals(other.teeth, _teeth)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,treatmentTypeId,departmentId,const DeepCollectionEquality().hash(_teeth),note,status);
}

@override
String toString() {
    return 'PlanItem(id: $id, treatmentTypeId: $treatmentTypeId, departmentId: $departmentId, teeth: $teeth, note: $note, status: $status)';
}


}

/// @nodoc
abstract mixin class _$PlanItemCopyWith<$Res> implements $PlanItemCopyWith<$Res> {
  factory _$PlanItemCopyWith(_PlanItem value, $Res Function(_PlanItem) _then) = __$PlanItemCopyWithImpl;
@override @useResult
$Res call({
 int id, int treatmentTypeId, int departmentId, List<int> teeth, String note,@JsonKey(unknownEnumValue: PlanItemStatus.unknown) PlanItemStatus status
});




}
/// @nodoc
class __$PlanItemCopyWithImpl<$Res>
    implements _$PlanItemCopyWith<$Res> {
  __$PlanItemCopyWithImpl(this._self, this._then);

  final _PlanItem _self;
  final $Res Function(_PlanItem) _then;

/// Create a copy of PlanItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? treatmentTypeId = null,Object? departmentId = null,Object? teeth = null,Object? note = null,Object? status = null,}) {
  return _then(_PlanItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,treatmentTypeId: null == treatmentTypeId ? _self.treatmentTypeId : treatmentTypeId // ignore: cast_nullable_to_non_nullable
as int,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int,teeth: null == teeth ? _self._teeth : teeth // ignore: cast_nullable_to_non_nullable
as List<int>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlanItemStatus,
  ));
}


}


/// @nodoc
mixin _$PlanEntryRequest {

 int? get id; int get treatmentTypeId; List<int>? get teeth; String get note;
/// Create a copy of PlanEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanEntryRequestCopyWith<PlanEntryRequest> get copyWith => _$PlanEntryRequestCopyWithImpl<PlanEntryRequest>(this as PlanEntryRequest, _$identity);

  /// Serializes this PlanEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanEntryRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanEntryRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.treatmentTypeId, _this.treatmentTypeId) || other.treatmentTypeId == _this.treatmentTypeId)&&const DeepCollectionEquality().equals(other.teeth, _this.teeth)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanEntryRequest;
  return Object.hash(runtimeType,_this.id,_this.treatmentTypeId,const DeepCollectionEquality().hash(_this.teeth),_this.note);
}

@override
String toString() {
  final _this = this as PlanEntryRequest;
  return 'PlanEntryRequest(id: ${_this.id}, treatmentTypeId: ${_this.treatmentTypeId}, teeth: ${_this.teeth}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $PlanEntryRequestCopyWith<$Res>  {
  factory $PlanEntryRequestCopyWith(PlanEntryRequest value, $Res Function(PlanEntryRequest) _then) = _$PlanEntryRequestCopyWithImpl;
@useResult
$Res call({
 int? id, int treatmentTypeId, List<int>? teeth, String note
});




}
/// @nodoc
class _$PlanEntryRequestCopyWithImpl<$Res>
    implements $PlanEntryRequestCopyWith<$Res> {
  _$PlanEntryRequestCopyWithImpl(this._self, this._then);

  final PlanEntryRequest _self;
  final $Res Function(PlanEntryRequest) _then;

/// Create a copy of PlanEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? treatmentTypeId = null,Object? teeth = freezed,Object? note = null,}) {
  return _then(PlanEntryRequest(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,treatmentTypeId: null == treatmentTypeId ? _self.treatmentTypeId : treatmentTypeId // ignore: cast_nullable_to_non_nullable
as int,teeth: freezed == teeth ? _self.teeth : teeth // ignore: cast_nullable_to_non_nullable
as List<int>?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanEntryRequest].
extension PlanEntryRequestPatterns on PlanEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _PlanEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PlanEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int treatmentTypeId,  List<int>? teeth,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanEntryRequest() when $default != null:
return $default(_that.id,_that.treatmentTypeId,_that.teeth,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int treatmentTypeId,  List<int>? teeth,  String note)  $default,) {final _that = this;
switch (_that) {
case _PlanEntryRequest():
return $default(_that.id,_that.treatmentTypeId,_that.teeth,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int treatmentTypeId,  List<int>? teeth,  String note)?  $default,) {final _that = this;
switch (_that) {
case _PlanEntryRequest() when $default != null:
return $default(_that.id,_that.treatmentTypeId,_that.teeth,_that.note);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _PlanEntryRequest implements PlanEntryRequest {
  const _PlanEntryRequest({this.id, required this.treatmentTypeId,  List<int>? teeth, this.note = ''}): _teeth = teeth;
  factory _PlanEntryRequest.fromJson(Map<String, dynamic> json) => _$PlanEntryRequestFromJson(json);

@override final  int? id;
@override final  int treatmentTypeId;
 final  List<int>? _teeth;
@override List<int>? get teeth {
  final value = _teeth;
  if (value == null) return null;
  if (_teeth is EqualUnmodifiableListView) return _teeth;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  String note;

/// Create a copy of PlanEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanEntryRequestCopyWith<_PlanEntryRequest> get copyWith => __$PlanEntryRequestCopyWithImpl<_PlanEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanEntryRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.treatmentTypeId, treatmentTypeId) || other.treatmentTypeId == treatmentTypeId)&&const DeepCollectionEquality().equals(other.teeth, _teeth)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,treatmentTypeId,const DeepCollectionEquality().hash(_teeth),note);
}

@override
String toString() {
    return 'PlanEntryRequest(id: $id, treatmentTypeId: $treatmentTypeId, teeth: $teeth, note: $note)';
}


}

/// @nodoc
abstract mixin class _$PlanEntryRequestCopyWith<$Res> implements $PlanEntryRequestCopyWith<$Res> {
  factory _$PlanEntryRequestCopyWith(_PlanEntryRequest value, $Res Function(_PlanEntryRequest) _then) = __$PlanEntryRequestCopyWithImpl;
@override @useResult
$Res call({
 int? id, int treatmentTypeId, List<int>? teeth, String note
});




}
/// @nodoc
class __$PlanEntryRequestCopyWithImpl<$Res>
    implements _$PlanEntryRequestCopyWith<$Res> {
  __$PlanEntryRequestCopyWithImpl(this._self, this._then);

  final _PlanEntryRequest _self;
  final $Res Function(_PlanEntryRequest) _then;

/// Create a copy of PlanEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? treatmentTypeId = null,Object? teeth = freezed,Object? note = null,}) {
  return _then(_PlanEntryRequest(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,treatmentTypeId: null == treatmentTypeId ? _self.treatmentTypeId : treatmentTypeId // ignore: cast_nullable_to_non_nullable
as int,teeth: freezed == teeth ? _self._teeth : teeth // ignore: cast_nullable_to_non_nullable
as List<int>?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreateDiagnosisRequest {

 int get patientId; bool get revise;
/// Create a copy of CreateDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateDiagnosisRequestCopyWith<CreateDiagnosisRequest> get copyWith => _$CreateDiagnosisRequestCopyWithImpl<CreateDiagnosisRequest>(this as CreateDiagnosisRequest, _$identity);

  /// Serializes this CreateDiagnosisRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateDiagnosisRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateDiagnosisRequest&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.revise, _this.revise) || other.revise == _this.revise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateDiagnosisRequest;
  return Object.hash(runtimeType,_this.patientId,_this.revise);
}

@override
String toString() {
  final _this = this as CreateDiagnosisRequest;
  return 'CreateDiagnosisRequest(patientId: ${_this.patientId}, revise: ${_this.revise})';
}


}

/// @nodoc
abstract mixin class $CreateDiagnosisRequestCopyWith<$Res>  {
  factory $CreateDiagnosisRequestCopyWith(CreateDiagnosisRequest value, $Res Function(CreateDiagnosisRequest) _then) = _$CreateDiagnosisRequestCopyWithImpl;
@useResult
$Res call({
 int patientId, bool revise
});




}
/// @nodoc
class _$CreateDiagnosisRequestCopyWithImpl<$Res>
    implements $CreateDiagnosisRequestCopyWith<$Res> {
  _$CreateDiagnosisRequestCopyWithImpl(this._self, this._then);

  final CreateDiagnosisRequest _self;
  final $Res Function(CreateDiagnosisRequest) _then;

/// Create a copy of CreateDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = null,Object? revise = null,}) {
  return _then(CreateDiagnosisRequest(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,revise: null == revise ? _self.revise : revise // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateDiagnosisRequest].
extension CreateDiagnosisRequestPatterns on CreateDiagnosisRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateDiagnosisRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateDiagnosisRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateDiagnosisRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateDiagnosisRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int patientId,  bool revise)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateDiagnosisRequest() when $default != null:
return $default(_that.patientId,_that.revise);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int patientId,  bool revise)  $default,) {final _that = this;
switch (_that) {
case _CreateDiagnosisRequest():
return $default(_that.patientId,_that.revise);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int patientId,  bool revise)?  $default,) {final _that = this;
switch (_that) {
case _CreateDiagnosisRequest() when $default != null:
return $default(_that.patientId,_that.revise);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _CreateDiagnosisRequest implements CreateDiagnosisRequest {
  const _CreateDiagnosisRequest({required this.patientId, this.revise = false});
  factory _CreateDiagnosisRequest.fromJson(Map<String, dynamic> json) => _$CreateDiagnosisRequestFromJson(json);

@override final  int patientId;
@override@JsonKey() final  bool revise;

/// Create a copy of CreateDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateDiagnosisRequestCopyWith<_CreateDiagnosisRequest> get copyWith => __$CreateDiagnosisRequestCopyWithImpl<_CreateDiagnosisRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateDiagnosisRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateDiagnosisRequest&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.revise, revise) || other.revise == revise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientId,revise);
}

@override
String toString() {
    return 'CreateDiagnosisRequest(patientId: $patientId, revise: $revise)';
}


}

/// @nodoc
abstract mixin class _$CreateDiagnosisRequestCopyWith<$Res> implements $CreateDiagnosisRequestCopyWith<$Res> {
  factory _$CreateDiagnosisRequestCopyWith(_CreateDiagnosisRequest value, $Res Function(_CreateDiagnosisRequest) _then) = __$CreateDiagnosisRequestCopyWithImpl;
@override @useResult
$Res call({
 int patientId, bool revise
});




}
/// @nodoc
class __$CreateDiagnosisRequestCopyWithImpl<$Res>
    implements _$CreateDiagnosisRequestCopyWith<$Res> {
  __$CreateDiagnosisRequestCopyWithImpl(this._self, this._then);

  final _CreateDiagnosisRequest _self;
  final $Res Function(_CreateDiagnosisRequest) _then;

/// Create a copy of CreateDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = null,Object? revise = null,}) {
  return _then(_CreateDiagnosisRequest(
patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,revise: null == revise ? _self.revise : revise // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DraftUpdateRequest {

 String? get chiefComplaint; List<HistoryAnswer>? get medicalHistory; List<ToothFinding>? get toothFindings; List<SoftTissueFinding>? get softTissueFindings; String? get softTissueNotes; List<IndexScore>? get indexScores; String? get xrayFindings; List<int>? get xrayMediaIds; String? get diagnosisText; List<PlanEntryRequest>? get planItems;
/// Create a copy of DraftUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DraftUpdateRequestCopyWith<DraftUpdateRequest> get copyWith => _$DraftUpdateRequestCopyWithImpl<DraftUpdateRequest>(this as DraftUpdateRequest, _$identity);

  /// Serializes this DraftUpdateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DraftUpdateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DraftUpdateRequest&&(identical(other.chiefComplaint, _this.chiefComplaint) || other.chiefComplaint == _this.chiefComplaint)&&const DeepCollectionEquality().equals(other.medicalHistory, _this.medicalHistory)&&const DeepCollectionEquality().equals(other.toothFindings, _this.toothFindings)&&const DeepCollectionEquality().equals(other.softTissueFindings, _this.softTissueFindings)&&(identical(other.softTissueNotes, _this.softTissueNotes) || other.softTissueNotes == _this.softTissueNotes)&&const DeepCollectionEquality().equals(other.indexScores, _this.indexScores)&&(identical(other.xrayFindings, _this.xrayFindings) || other.xrayFindings == _this.xrayFindings)&&const DeepCollectionEquality().equals(other.xrayMediaIds, _this.xrayMediaIds)&&(identical(other.diagnosisText, _this.diagnosisText) || other.diagnosisText == _this.diagnosisText)&&const DeepCollectionEquality().equals(other.planItems, _this.planItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DraftUpdateRequest;
  return Object.hash(runtimeType,_this.chiefComplaint,const DeepCollectionEquality().hash(_this.medicalHistory),const DeepCollectionEquality().hash(_this.toothFindings),const DeepCollectionEquality().hash(_this.softTissueFindings),_this.softTissueNotes,const DeepCollectionEquality().hash(_this.indexScores),_this.xrayFindings,const DeepCollectionEquality().hash(_this.xrayMediaIds),_this.diagnosisText,const DeepCollectionEquality().hash(_this.planItems));
}

@override
String toString() {
  final _this = this as DraftUpdateRequest;
  return 'DraftUpdateRequest(chiefComplaint: ${_this.chiefComplaint}, medicalHistory: ${_this.medicalHistory}, toothFindings: ${_this.toothFindings}, softTissueFindings: ${_this.softTissueFindings}, softTissueNotes: ${_this.softTissueNotes}, indexScores: ${_this.indexScores}, xrayFindings: ${_this.xrayFindings}, xrayMediaIds: ${_this.xrayMediaIds}, diagnosisText: ${_this.diagnosisText}, planItems: ${_this.planItems})';
}


}

/// @nodoc
abstract mixin class $DraftUpdateRequestCopyWith<$Res>  {
  factory $DraftUpdateRequestCopyWith(DraftUpdateRequest value, $Res Function(DraftUpdateRequest) _then) = _$DraftUpdateRequestCopyWithImpl;
@useResult
$Res call({
 String? chiefComplaint, List<HistoryAnswer>? medicalHistory, List<ToothFinding>? toothFindings, List<SoftTissueFinding>? softTissueFindings, String? softTissueNotes, List<IndexScore>? indexScores, String? xrayFindings, List<int>? xrayMediaIds, String? diagnosisText, List<PlanEntryRequest>? planItems
});




}
/// @nodoc
class _$DraftUpdateRequestCopyWithImpl<$Res>
    implements $DraftUpdateRequestCopyWith<$Res> {
  _$DraftUpdateRequestCopyWithImpl(this._self, this._then);

  final DraftUpdateRequest _self;
  final $Res Function(DraftUpdateRequest) _then;

/// Create a copy of DraftUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chiefComplaint = freezed,Object? medicalHistory = freezed,Object? toothFindings = freezed,Object? softTissueFindings = freezed,Object? softTissueNotes = freezed,Object? indexScores = freezed,Object? xrayFindings = freezed,Object? xrayMediaIds = freezed,Object? diagnosisText = freezed,Object? planItems = freezed,}) {
  return _then(DraftUpdateRequest(
chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,medicalHistory: freezed == medicalHistory ? _self.medicalHistory : medicalHistory // ignore: cast_nullable_to_non_nullable
as List<HistoryAnswer>?,toothFindings: freezed == toothFindings ? _self.toothFindings : toothFindings // ignore: cast_nullable_to_non_nullable
as List<ToothFinding>?,softTissueFindings: freezed == softTissueFindings ? _self.softTissueFindings : softTissueFindings // ignore: cast_nullable_to_non_nullable
as List<SoftTissueFinding>?,softTissueNotes: freezed == softTissueNotes ? _self.softTissueNotes : softTissueNotes // ignore: cast_nullable_to_non_nullable
as String?,indexScores: freezed == indexScores ? _self.indexScores : indexScores // ignore: cast_nullable_to_non_nullable
as List<IndexScore>?,xrayFindings: freezed == xrayFindings ? _self.xrayFindings : xrayFindings // ignore: cast_nullable_to_non_nullable
as String?,xrayMediaIds: freezed == xrayMediaIds ? _self.xrayMediaIds : xrayMediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,diagnosisText: freezed == diagnosisText ? _self.diagnosisText : diagnosisText // ignore: cast_nullable_to_non_nullable
as String?,planItems: freezed == planItems ? _self.planItems : planItems // ignore: cast_nullable_to_non_nullable
as List<PlanEntryRequest>?,
  ));
}

}


/// Adds pattern-matching-related methods to [DraftUpdateRequest].
extension DraftUpdateRequestPatterns on DraftUpdateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DraftUpdateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DraftUpdateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DraftUpdateRequest value)  $default,){
final _that = this;
switch (_that) {
case _DraftUpdateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DraftUpdateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DraftUpdateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? chiefComplaint,  List<HistoryAnswer>? medicalHistory,  List<ToothFinding>? toothFindings,  List<SoftTissueFinding>? softTissueFindings,  String? softTissueNotes,  List<IndexScore>? indexScores,  String? xrayFindings,  List<int>? xrayMediaIds,  String? diagnosisText,  List<PlanEntryRequest>? planItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DraftUpdateRequest() when $default != null:
return $default(_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? chiefComplaint,  List<HistoryAnswer>? medicalHistory,  List<ToothFinding>? toothFindings,  List<SoftTissueFinding>? softTissueFindings,  String? softTissueNotes,  List<IndexScore>? indexScores,  String? xrayFindings,  List<int>? xrayMediaIds,  String? diagnosisText,  List<PlanEntryRequest>? planItems)  $default,) {final _that = this;
switch (_that) {
case _DraftUpdateRequest():
return $default(_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? chiefComplaint,  List<HistoryAnswer>? medicalHistory,  List<ToothFinding>? toothFindings,  List<SoftTissueFinding>? softTissueFindings,  String? softTissueNotes,  List<IndexScore>? indexScores,  String? xrayFindings,  List<int>? xrayMediaIds,  String? diagnosisText,  List<PlanEntryRequest>? planItems)?  $default,) {final _that = this;
switch (_that) {
case _DraftUpdateRequest() when $default != null:
return $default(_that.chiefComplaint,_that.medicalHistory,_that.toothFindings,_that.softTissueFindings,_that.softTissueNotes,_that.indexScores,_that.xrayFindings,_that.xrayMediaIds,_that.diagnosisText,_that.planItems);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _DraftUpdateRequest implements DraftUpdateRequest {
  const _DraftUpdateRequest({this.chiefComplaint,  List<HistoryAnswer>? medicalHistory,  List<ToothFinding>? toothFindings,  List<SoftTissueFinding>? softTissueFindings, this.softTissueNotes,  List<IndexScore>? indexScores, this.xrayFindings,  List<int>? xrayMediaIds, this.diagnosisText,  List<PlanEntryRequest>? planItems}): _medicalHistory = medicalHistory,_toothFindings = toothFindings,_softTissueFindings = softTissueFindings,_indexScores = indexScores,_xrayMediaIds = xrayMediaIds,_planItems = planItems;
  factory _DraftUpdateRequest.fromJson(Map<String, dynamic> json) => _$DraftUpdateRequestFromJson(json);

@override final  String? chiefComplaint;
 final  List<HistoryAnswer>? _medicalHistory;
@override List<HistoryAnswer>? get medicalHistory {
  final value = _medicalHistory;
  if (value == null) return null;
  if (_medicalHistory is EqualUnmodifiableListView) return _medicalHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ToothFinding>? _toothFindings;
@override List<ToothFinding>? get toothFindings {
  final value = _toothFindings;
  if (value == null) return null;
  if (_toothFindings is EqualUnmodifiableListView) return _toothFindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<SoftTissueFinding>? _softTissueFindings;
@override List<SoftTissueFinding>? get softTissueFindings {
  final value = _softTissueFindings;
  if (value == null) return null;
  if (_softTissueFindings is EqualUnmodifiableListView) return _softTissueFindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? softTissueNotes;
 final  List<IndexScore>? _indexScores;
@override List<IndexScore>? get indexScores {
  final value = _indexScores;
  if (value == null) return null;
  if (_indexScores is EqualUnmodifiableListView) return _indexScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? xrayFindings;
 final  List<int>? _xrayMediaIds;
@override List<int>? get xrayMediaIds {
  final value = _xrayMediaIds;
  if (value == null) return null;
  if (_xrayMediaIds is EqualUnmodifiableListView) return _xrayMediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? diagnosisText;
 final  List<PlanEntryRequest>? _planItems;
@override List<PlanEntryRequest>? get planItems {
  final value = _planItems;
  if (value == null) return null;
  if (_planItems is EqualUnmodifiableListView) return _planItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of DraftUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DraftUpdateRequestCopyWith<_DraftUpdateRequest> get copyWith => __$DraftUpdateRequestCopyWithImpl<_DraftUpdateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DraftUpdateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DraftUpdateRequest&&(identical(other.chiefComplaint, chiefComplaint) || other.chiefComplaint == chiefComplaint)&&const DeepCollectionEquality().equals(other.medicalHistory, _medicalHistory)&&const DeepCollectionEquality().equals(other.toothFindings, _toothFindings)&&const DeepCollectionEquality().equals(other.softTissueFindings, _softTissueFindings)&&(identical(other.softTissueNotes, softTissueNotes) || other.softTissueNotes == softTissueNotes)&&const DeepCollectionEquality().equals(other.indexScores, _indexScores)&&(identical(other.xrayFindings, xrayFindings) || other.xrayFindings == xrayFindings)&&const DeepCollectionEquality().equals(other.xrayMediaIds, _xrayMediaIds)&&(identical(other.diagnosisText, diagnosisText) || other.diagnosisText == diagnosisText)&&const DeepCollectionEquality().equals(other.planItems, _planItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chiefComplaint,const DeepCollectionEquality().hash(_medicalHistory),const DeepCollectionEquality().hash(_toothFindings),const DeepCollectionEquality().hash(_softTissueFindings),softTissueNotes,const DeepCollectionEquality().hash(_indexScores),xrayFindings,const DeepCollectionEquality().hash(_xrayMediaIds),diagnosisText,const DeepCollectionEquality().hash(_planItems));
}

@override
String toString() {
    return 'DraftUpdateRequest(chiefComplaint: $chiefComplaint, medicalHistory: $medicalHistory, toothFindings: $toothFindings, softTissueFindings: $softTissueFindings, softTissueNotes: $softTissueNotes, indexScores: $indexScores, xrayFindings: $xrayFindings, xrayMediaIds: $xrayMediaIds, diagnosisText: $diagnosisText, planItems: $planItems)';
}


}

/// @nodoc
abstract mixin class _$DraftUpdateRequestCopyWith<$Res> implements $DraftUpdateRequestCopyWith<$Res> {
  factory _$DraftUpdateRequestCopyWith(_DraftUpdateRequest value, $Res Function(_DraftUpdateRequest) _then) = __$DraftUpdateRequestCopyWithImpl;
@override @useResult
$Res call({
 String? chiefComplaint, List<HistoryAnswer>? medicalHistory, List<ToothFinding>? toothFindings, List<SoftTissueFinding>? softTissueFindings, String? softTissueNotes, List<IndexScore>? indexScores, String? xrayFindings, List<int>? xrayMediaIds, String? diagnosisText, List<PlanEntryRequest>? planItems
});




}
/// @nodoc
class __$DraftUpdateRequestCopyWithImpl<$Res>
    implements _$DraftUpdateRequestCopyWith<$Res> {
  __$DraftUpdateRequestCopyWithImpl(this._self, this._then);

  final _DraftUpdateRequest _self;
  final $Res Function(_DraftUpdateRequest) _then;

/// Create a copy of DraftUpdateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chiefComplaint = freezed,Object? medicalHistory = freezed,Object? toothFindings = freezed,Object? softTissueFindings = freezed,Object? softTissueNotes = freezed,Object? indexScores = freezed,Object? xrayFindings = freezed,Object? xrayMediaIds = freezed,Object? diagnosisText = freezed,Object? planItems = freezed,}) {
  return _then(_DraftUpdateRequest(
chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,medicalHistory: freezed == medicalHistory ? _self._medicalHistory : medicalHistory // ignore: cast_nullable_to_non_nullable
as List<HistoryAnswer>?,toothFindings: freezed == toothFindings ? _self._toothFindings : toothFindings // ignore: cast_nullable_to_non_nullable
as List<ToothFinding>?,softTissueFindings: freezed == softTissueFindings ? _self._softTissueFindings : softTissueFindings // ignore: cast_nullable_to_non_nullable
as List<SoftTissueFinding>?,softTissueNotes: freezed == softTissueNotes ? _self.softTissueNotes : softTissueNotes // ignore: cast_nullable_to_non_nullable
as String?,indexScores: freezed == indexScores ? _self._indexScores : indexScores // ignore: cast_nullable_to_non_nullable
as List<IndexScore>?,xrayFindings: freezed == xrayFindings ? _self.xrayFindings : xrayFindings // ignore: cast_nullable_to_non_nullable
as String?,xrayMediaIds: freezed == xrayMediaIds ? _self._xrayMediaIds : xrayMediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,diagnosisText: freezed == diagnosisText ? _self.diagnosisText : diagnosisText // ignore: cast_nullable_to_non_nullable
as String?,planItems: freezed == planItems ? _self._planItems : planItems // ignore: cast_nullable_to_non_nullable
as List<PlanEntryRequest>?,
  ));
}


}


/// @nodoc
mixin _$DiagnosisSupervisor {

 int get id; String get nameAr; String get nameEn;
/// Create a copy of DiagnosisSupervisor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiagnosisSupervisorCopyWith<DiagnosisSupervisor> get copyWith => _$DiagnosisSupervisorCopyWithImpl<DiagnosisSupervisor>(this as DiagnosisSupervisor, _$identity);

  /// Serializes this DiagnosisSupervisor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiagnosisSupervisor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiagnosisSupervisor&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiagnosisSupervisor;
  return Object.hash(runtimeType,_this.id,_this.nameAr,_this.nameEn);
}

@override
String toString() {
  final _this = this as DiagnosisSupervisor;
  return 'DiagnosisSupervisor(id: ${_this.id}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn})';
}


}

/// @nodoc
abstract mixin class $DiagnosisSupervisorCopyWith<$Res>  {
  factory $DiagnosisSupervisorCopyWith(DiagnosisSupervisor value, $Res Function(DiagnosisSupervisor) _then) = _$DiagnosisSupervisorCopyWithImpl;
@useResult
$Res call({
 int id, String nameAr, String nameEn
});




}
/// @nodoc
class _$DiagnosisSupervisorCopyWithImpl<$Res>
    implements $DiagnosisSupervisorCopyWith<$Res> {
  _$DiagnosisSupervisorCopyWithImpl(this._self, this._then);

  final DiagnosisSupervisor _self;
  final $Res Function(DiagnosisSupervisor) _then;

/// Create a copy of DiagnosisSupervisor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,}) {
  return _then(DiagnosisSupervisor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DiagnosisSupervisor].
extension DiagnosisSupervisorPatterns on DiagnosisSupervisor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiagnosisSupervisor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiagnosisSupervisor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiagnosisSupervisor value)  $default,){
final _that = this;
switch (_that) {
case _DiagnosisSupervisor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiagnosisSupervisor value)?  $default,){
final _that = this;
switch (_that) {
case _DiagnosisSupervisor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiagnosisSupervisor() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String nameAr,  String nameEn)  $default,) {final _that = this;
switch (_that) {
case _DiagnosisSupervisor():
return $default(_that.id,_that.nameAr,_that.nameEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String nameAr,  String nameEn)?  $default,) {final _that = this;
switch (_that) {
case _DiagnosisSupervisor() when $default != null:
return $default(_that.id,_that.nameAr,_that.nameEn);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _DiagnosisSupervisor implements DiagnosisSupervisor {
  const _DiagnosisSupervisor({required this.id, required this.nameAr, required this.nameEn});
  factory _DiagnosisSupervisor.fromJson(Map<String, dynamic> json) => _$DiagnosisSupervisorFromJson(json);

@override final  int id;
@override final  String nameAr;
@override final  String nameEn;

/// Create a copy of DiagnosisSupervisor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiagnosisSupervisorCopyWith<_DiagnosisSupervisor> get copyWith => __$DiagnosisSupervisorCopyWithImpl<_DiagnosisSupervisor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiagnosisSupervisorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiagnosisSupervisor&&(identical(other.id, id) || other.id == id)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nameAr,nameEn);
}

@override
String toString() {
    return 'DiagnosisSupervisor(id: $id, nameAr: $nameAr, nameEn: $nameEn)';
}


}

/// @nodoc
abstract mixin class _$DiagnosisSupervisorCopyWith<$Res> implements $DiagnosisSupervisorCopyWith<$Res> {
  factory _$DiagnosisSupervisorCopyWith(_DiagnosisSupervisor value, $Res Function(_DiagnosisSupervisor) _then) = __$DiagnosisSupervisorCopyWithImpl;
@override @useResult
$Res call({
 int id, String nameAr, String nameEn
});




}
/// @nodoc
class __$DiagnosisSupervisorCopyWithImpl<$Res>
    implements _$DiagnosisSupervisorCopyWith<$Res> {
  __$DiagnosisSupervisorCopyWithImpl(this._self, this._then);

  final _DiagnosisSupervisor _self;
  final $Res Function(_DiagnosisSupervisor) _then;

/// Create a copy of DiagnosisSupervisor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nameAr = null,Object? nameEn = null,}) {
  return _then(_DiagnosisSupervisor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DiagnosisToRefer {

 int get id; int get patientId; String get patientName; String get patientFileNo; int get clinicId; DateTime? get approvedAt; int get itemsToRefer;
/// Create a copy of DiagnosisToRefer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiagnosisToReferCopyWith<DiagnosisToRefer> get copyWith => _$DiagnosisToReferCopyWithImpl<DiagnosisToRefer>(this as DiagnosisToRefer, _$identity);

  /// Serializes this DiagnosisToRefer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiagnosisToRefer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiagnosisToRefer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.patientFileNo, _this.patientFileNo) || other.patientFileNo == _this.patientFileNo)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt)&&(identical(other.itemsToRefer, _this.itemsToRefer) || other.itemsToRefer == _this.itemsToRefer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiagnosisToRefer;
  return Object.hash(runtimeType,_this.id,_this.patientId,_this.patientName,_this.patientFileNo,_this.clinicId,_this.approvedAt,_this.itemsToRefer);
}

@override
String toString() {
  final _this = this as DiagnosisToRefer;
  return 'DiagnosisToRefer(id: ${_this.id}, patientId: ${_this.patientId}, patientName: ${_this.patientName}, patientFileNo: ${_this.patientFileNo}, clinicId: ${_this.clinicId}, approvedAt: ${_this.approvedAt}, itemsToRefer: ${_this.itemsToRefer})';
}


}

/// @nodoc
abstract mixin class $DiagnosisToReferCopyWith<$Res>  {
  factory $DiagnosisToReferCopyWith(DiagnosisToRefer value, $Res Function(DiagnosisToRefer) _then) = _$DiagnosisToReferCopyWithImpl;
@useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int clinicId, DateTime? approvedAt, int itemsToRefer
});




}
/// @nodoc
class _$DiagnosisToReferCopyWithImpl<$Res>
    implements $DiagnosisToReferCopyWith<$Res> {
  _$DiagnosisToReferCopyWithImpl(this._self, this._then);

  final DiagnosisToRefer _self;
  final $Res Function(DiagnosisToRefer) _then;

/// Create a copy of DiagnosisToRefer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? clinicId = null,Object? approvedAt = freezed,Object? itemsToRefer = null,}) {
  return _then(DiagnosisToRefer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemsToRefer: null == itemsToRefer ? _self.itemsToRefer : itemsToRefer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DiagnosisToRefer].
extension DiagnosisToReferPatterns on DiagnosisToRefer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiagnosisToRefer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiagnosisToRefer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiagnosisToRefer value)  $default,){
final _that = this;
switch (_that) {
case _DiagnosisToRefer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiagnosisToRefer value)?  $default,){
final _that = this;
switch (_that) {
case _DiagnosisToRefer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int clinicId,  DateTime? approvedAt,  int itemsToRefer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiagnosisToRefer() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.clinicId,_that.approvedAt,_that.itemsToRefer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int patientId,  String patientName,  String patientFileNo,  int clinicId,  DateTime? approvedAt,  int itemsToRefer)  $default,) {final _that = this;
switch (_that) {
case _DiagnosisToRefer():
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.clinicId,_that.approvedAt,_that.itemsToRefer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int patientId,  String patientName,  String patientFileNo,  int clinicId,  DateTime? approvedAt,  int itemsToRefer)?  $default,) {final _that = this;
switch (_that) {
case _DiagnosisToRefer() when $default != null:
return $default(_that.id,_that.patientId,_that.patientName,_that.patientFileNo,_that.clinicId,_that.approvedAt,_that.itemsToRefer);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _DiagnosisToRefer implements DiagnosisToRefer {
  const _DiagnosisToRefer({required this.id, required this.patientId, required this.patientName, required this.patientFileNo, required this.clinicId, required this.approvedAt, required this.itemsToRefer});
  factory _DiagnosisToRefer.fromJson(Map<String, dynamic> json) => _$DiagnosisToReferFromJson(json);

@override final  int id;
@override final  int patientId;
@override final  String patientName;
@override final  String patientFileNo;
@override final  int clinicId;
@override final  DateTime? approvedAt;
@override final  int itemsToRefer;

/// Create a copy of DiagnosisToRefer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiagnosisToReferCopyWith<_DiagnosisToRefer> get copyWith => __$DiagnosisToReferCopyWithImpl<_DiagnosisToRefer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiagnosisToReferToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiagnosisToRefer&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientFileNo, patientFileNo) || other.patientFileNo == patientFileNo)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.itemsToRefer, itemsToRefer) || other.itemsToRefer == itemsToRefer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,patientId,patientName,patientFileNo,clinicId,approvedAt,itemsToRefer);
}

@override
String toString() {
    return 'DiagnosisToRefer(id: $id, patientId: $patientId, patientName: $patientName, patientFileNo: $patientFileNo, clinicId: $clinicId, approvedAt: $approvedAt, itemsToRefer: $itemsToRefer)';
}


}

/// @nodoc
abstract mixin class _$DiagnosisToReferCopyWith<$Res> implements $DiagnosisToReferCopyWith<$Res> {
  factory _$DiagnosisToReferCopyWith(_DiagnosisToRefer value, $Res Function(_DiagnosisToRefer) _then) = __$DiagnosisToReferCopyWithImpl;
@override @useResult
$Res call({
 int id, int patientId, String patientName, String patientFileNo, int clinicId, DateTime? approvedAt, int itemsToRefer
});




}
/// @nodoc
class __$DiagnosisToReferCopyWithImpl<$Res>
    implements _$DiagnosisToReferCopyWith<$Res> {
  __$DiagnosisToReferCopyWithImpl(this._self, this._then);

  final _DiagnosisToRefer _self;
  final $Res Function(_DiagnosisToRefer) _then;

/// Create a copy of DiagnosisToRefer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? clinicId = null,Object? approvedAt = freezed,Object? itemsToRefer = null,}) {
  return _then(_DiagnosisToRefer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemsToRefer: null == itemsToRefer ? _self.itemsToRefer : itemsToRefer // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SubmitDiagnosisRequest {

 int get supervisorId;
/// Create a copy of SubmitDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitDiagnosisRequestCopyWith<SubmitDiagnosisRequest> get copyWith => _$SubmitDiagnosisRequestCopyWithImpl<SubmitDiagnosisRequest>(this as SubmitDiagnosisRequest, _$identity);

  /// Serializes this SubmitDiagnosisRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubmitDiagnosisRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitDiagnosisRequest&&(identical(other.supervisorId, _this.supervisorId) || other.supervisorId == _this.supervisorId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubmitDiagnosisRequest;
  return Object.hash(runtimeType,_this.supervisorId);
}

@override
String toString() {
  final _this = this as SubmitDiagnosisRequest;
  return 'SubmitDiagnosisRequest(supervisorId: ${_this.supervisorId})';
}


}

/// @nodoc
abstract mixin class $SubmitDiagnosisRequestCopyWith<$Res>  {
  factory $SubmitDiagnosisRequestCopyWith(SubmitDiagnosisRequest value, $Res Function(SubmitDiagnosisRequest) _then) = _$SubmitDiagnosisRequestCopyWithImpl;
@useResult
$Res call({
 int supervisorId
});




}
/// @nodoc
class _$SubmitDiagnosisRequestCopyWithImpl<$Res>
    implements $SubmitDiagnosisRequestCopyWith<$Res> {
  _$SubmitDiagnosisRequestCopyWithImpl(this._self, this._then);

  final SubmitDiagnosisRequest _self;
  final $Res Function(SubmitDiagnosisRequest) _then;

/// Create a copy of SubmitDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supervisorId = null,}) {
  return _then(SubmitDiagnosisRequest(
supervisorId: null == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitDiagnosisRequest].
extension SubmitDiagnosisRequestPatterns on SubmitDiagnosisRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitDiagnosisRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitDiagnosisRequest value)  $default,){
final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitDiagnosisRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int supervisorId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest() when $default != null:
return $default(_that.supervisorId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int supervisorId)  $default,) {final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest():
return $default(_that.supervisorId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int supervisorId)?  $default,) {final _that = this;
switch (_that) {
case _SubmitDiagnosisRequest() when $default != null:
return $default(_that.supervisorId);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _SubmitDiagnosisRequest implements SubmitDiagnosisRequest {
  const _SubmitDiagnosisRequest({required this.supervisorId});
  factory _SubmitDiagnosisRequest.fromJson(Map<String, dynamic> json) => _$SubmitDiagnosisRequestFromJson(json);

@override final  int supervisorId;

/// Create a copy of SubmitDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitDiagnosisRequestCopyWith<_SubmitDiagnosisRequest> get copyWith => __$SubmitDiagnosisRequestCopyWithImpl<_SubmitDiagnosisRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubmitDiagnosisRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitDiagnosisRequest&&(identical(other.supervisorId, supervisorId) || other.supervisorId == supervisorId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,supervisorId);
}

@override
String toString() {
    return 'SubmitDiagnosisRequest(supervisorId: $supervisorId)';
}


}

/// @nodoc
abstract mixin class _$SubmitDiagnosisRequestCopyWith<$Res> implements $SubmitDiagnosisRequestCopyWith<$Res> {
  factory _$SubmitDiagnosisRequestCopyWith(_SubmitDiagnosisRequest value, $Res Function(_SubmitDiagnosisRequest) _then) = __$SubmitDiagnosisRequestCopyWithImpl;
@override @useResult
$Res call({
 int supervisorId
});




}
/// @nodoc
class __$SubmitDiagnosisRequestCopyWithImpl<$Res>
    implements _$SubmitDiagnosisRequestCopyWith<$Res> {
  __$SubmitDiagnosisRequestCopyWithImpl(this._self, this._then);

  final _SubmitDiagnosisRequest _self;
  final $Res Function(_SubmitDiagnosisRequest) _then;

/// Create a copy of SubmitDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supervisorId = null,}) {
  return _then(_SubmitDiagnosisRequest(
supervisorId: null == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ReturnDiagnosisRequest {

 String get comment;
/// Create a copy of ReturnDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnDiagnosisRequestCopyWith<ReturnDiagnosisRequest> get copyWith => _$ReturnDiagnosisRequestCopyWithImpl<ReturnDiagnosisRequest>(this as ReturnDiagnosisRequest, _$identity);

  /// Serializes this ReturnDiagnosisRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReturnDiagnosisRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnDiagnosisRequest&&(identical(other.comment, _this.comment) || other.comment == _this.comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReturnDiagnosisRequest;
  return Object.hash(runtimeType,_this.comment);
}

@override
String toString() {
  final _this = this as ReturnDiagnosisRequest;
  return 'ReturnDiagnosisRequest(comment: ${_this.comment})';
}


}

/// @nodoc
abstract mixin class $ReturnDiagnosisRequestCopyWith<$Res>  {
  factory $ReturnDiagnosisRequestCopyWith(ReturnDiagnosisRequest value, $Res Function(ReturnDiagnosisRequest) _then) = _$ReturnDiagnosisRequestCopyWithImpl;
@useResult
$Res call({
 String comment
});




}
/// @nodoc
class _$ReturnDiagnosisRequestCopyWithImpl<$Res>
    implements $ReturnDiagnosisRequestCopyWith<$Res> {
  _$ReturnDiagnosisRequestCopyWithImpl(this._self, this._then);

  final ReturnDiagnosisRequest _self;
  final $Res Function(ReturnDiagnosisRequest) _then;

/// Create a copy of ReturnDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? comment = null,}) {
  return _then(ReturnDiagnosisRequest(
comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReturnDiagnosisRequest].
extension ReturnDiagnosisRequestPatterns on ReturnDiagnosisRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReturnDiagnosisRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReturnDiagnosisRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReturnDiagnosisRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String comment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest() when $default != null:
return $default(_that.comment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String comment)  $default,) {final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest():
return $default(_that.comment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String comment)?  $default,) {final _that = this;
switch (_that) {
case _ReturnDiagnosisRequest() when $default != null:
return $default(_that.comment);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _ReturnDiagnosisRequest implements ReturnDiagnosisRequest {
  const _ReturnDiagnosisRequest({required this.comment});
  factory _ReturnDiagnosisRequest.fromJson(Map<String, dynamic> json) => _$ReturnDiagnosisRequestFromJson(json);

@override final  String comment;

/// Create a copy of ReturnDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReturnDiagnosisRequestCopyWith<_ReturnDiagnosisRequest> get copyWith => __$ReturnDiagnosisRequestCopyWithImpl<_ReturnDiagnosisRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReturnDiagnosisRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReturnDiagnosisRequest&&(identical(other.comment, comment) || other.comment == comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,comment);
}

@override
String toString() {
    return 'ReturnDiagnosisRequest(comment: $comment)';
}


}

/// @nodoc
abstract mixin class _$ReturnDiagnosisRequestCopyWith<$Res> implements $ReturnDiagnosisRequestCopyWith<$Res> {
  factory _$ReturnDiagnosisRequestCopyWith(_ReturnDiagnosisRequest value, $Res Function(_ReturnDiagnosisRequest) _then) = __$ReturnDiagnosisRequestCopyWithImpl;
@override @useResult
$Res call({
 String comment
});




}
/// @nodoc
class __$ReturnDiagnosisRequestCopyWithImpl<$Res>
    implements _$ReturnDiagnosisRequestCopyWith<$Res> {
  __$ReturnDiagnosisRequestCopyWithImpl(this._self, this._then);

  final _ReturnDiagnosisRequest _self;
  final $Res Function(_ReturnDiagnosisRequest) _then;

/// Create a copy of ReturnDiagnosisRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? comment = null,}) {
  return _then(_ReturnDiagnosisRequest(
comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AddXraysRequest {

 List<int> get mediaIds;
/// Create a copy of AddXraysRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddXraysRequestCopyWith<AddXraysRequest> get copyWith => _$AddXraysRequestCopyWithImpl<AddXraysRequest>(this as AddXraysRequest, _$identity);

  /// Serializes this AddXraysRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddXraysRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddXraysRequest&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddXraysRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as AddXraysRequest;
  return 'AddXraysRequest(mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $AddXraysRequestCopyWith<$Res>  {
  factory $AddXraysRequestCopyWith(AddXraysRequest value, $Res Function(AddXraysRequest) _then) = _$AddXraysRequestCopyWithImpl;
@useResult
$Res call({
 List<int> mediaIds
});




}
/// @nodoc
class _$AddXraysRequestCopyWithImpl<$Res>
    implements $AddXraysRequestCopyWith<$Res> {
  _$AddXraysRequestCopyWithImpl(this._self, this._then);

  final AddXraysRequest _self;
  final $Res Function(AddXraysRequest) _then;

/// Create a copy of AddXraysRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mediaIds = null,}) {
  return _then(AddXraysRequest(
mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [AddXraysRequest].
extension AddXraysRequestPatterns on AddXraysRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddXraysRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddXraysRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddXraysRequest value)  $default,){
final _that = this;
switch (_that) {
case _AddXraysRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddXraysRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AddXraysRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int> mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddXraysRequest() when $default != null:
return $default(_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int> mediaIds)  $default,) {final _that = this;
switch (_that) {
case _AddXraysRequest():
return $default(_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int> mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _AddXraysRequest() when $default != null:
return $default(_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _AddXraysRequest implements AddXraysRequest {
  const _AddXraysRequest({required  List<int> mediaIds}): _mediaIds = mediaIds;
  factory _AddXraysRequest.fromJson(Map<String, dynamic> json) => _$AddXraysRequestFromJson(json);

 final  List<int> _mediaIds;
@override List<int> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}


/// Create a copy of AddXraysRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddXraysRequestCopyWith<_AddXraysRequest> get copyWith => __$AddXraysRequestCopyWithImpl<_AddXraysRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddXraysRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddXraysRequest&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'AddXraysRequest(mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$AddXraysRequestCopyWith<$Res> implements $AddXraysRequestCopyWith<$Res> {
  factory _$AddXraysRequestCopyWith(_AddXraysRequest value, $Res Function(_AddXraysRequest) _then) = __$AddXraysRequestCopyWithImpl;
@override @useResult
$Res call({
 List<int> mediaIds
});




}
/// @nodoc
class __$AddXraysRequestCopyWithImpl<$Res>
    implements _$AddXraysRequestCopyWith<$Res> {
  __$AddXraysRequestCopyWithImpl(this._self, this._then);

  final _AddXraysRequest _self;
  final $Res Function(_AddXraysRequest) _then;

/// Create a copy of AddXraysRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mediaIds = null,}) {
  return _then(_AddXraysRequest(
mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
