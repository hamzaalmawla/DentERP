// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lookups.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Lookups {

 int get version; List<NamedItem> get departments; List<CaseType> get caseTypes; List<TreatmentType> get treatmentTypes; List<ToothCode> get toothCodes; List<MedicalHistoryItem> get medicalHistoryItems; List<SoftTissueSite> get softTissueSites; List<IndexDefinition> get indexDefinitions; List<NamedItem> get checklistItems; List<FaultCategory> get faultCategories; List<Session> get sessions; LookupSettings get settings;/// P1.15: every active grading scheme (ADR-DS9AA4EBQNDGB). Required in the JSON, so a
/// cache from before it fails to parse and is fetched again; empty by default in code.
@JsonKey(required: true, disallowNullValue: true) List<GradingScheme> get gradingSchemes;
/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookupsCopyWith<Lookups> get copyWith => _$LookupsCopyWithImpl<Lookups>(this as Lookups, _$identity);

  /// Serializes this Lookups to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Lookups;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Lookups&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.departments, _this.departments)&&const DeepCollectionEquality().equals(other.caseTypes, _this.caseTypes)&&const DeepCollectionEquality().equals(other.treatmentTypes, _this.treatmentTypes)&&const DeepCollectionEquality().equals(other.toothCodes, _this.toothCodes)&&const DeepCollectionEquality().equals(other.medicalHistoryItems, _this.medicalHistoryItems)&&const DeepCollectionEquality().equals(other.softTissueSites, _this.softTissueSites)&&const DeepCollectionEquality().equals(other.indexDefinitions, _this.indexDefinitions)&&const DeepCollectionEquality().equals(other.checklistItems, _this.checklistItems)&&const DeepCollectionEquality().equals(other.faultCategories, _this.faultCategories)&&const DeepCollectionEquality().equals(other.sessions, _this.sessions)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&const DeepCollectionEquality().equals(other.gradingSchemes, _this.gradingSchemes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Lookups;
  return Object.hash(runtimeType,_this.version,const DeepCollectionEquality().hash(_this.departments),const DeepCollectionEquality().hash(_this.caseTypes),const DeepCollectionEquality().hash(_this.treatmentTypes),const DeepCollectionEquality().hash(_this.toothCodes),const DeepCollectionEquality().hash(_this.medicalHistoryItems),const DeepCollectionEquality().hash(_this.softTissueSites),const DeepCollectionEquality().hash(_this.indexDefinitions),const DeepCollectionEquality().hash(_this.checklistItems),const DeepCollectionEquality().hash(_this.faultCategories),const DeepCollectionEquality().hash(_this.sessions),_this.settings,const DeepCollectionEquality().hash(_this.gradingSchemes));
}

@override
String toString() {
  final _this = this as Lookups;
  return 'Lookups(version: ${_this.version}, departments: ${_this.departments}, caseTypes: ${_this.caseTypes}, treatmentTypes: ${_this.treatmentTypes}, toothCodes: ${_this.toothCodes}, medicalHistoryItems: ${_this.medicalHistoryItems}, softTissueSites: ${_this.softTissueSites}, indexDefinitions: ${_this.indexDefinitions}, checklistItems: ${_this.checklistItems}, faultCategories: ${_this.faultCategories}, sessions: ${_this.sessions}, settings: ${_this.settings}, gradingSchemes: ${_this.gradingSchemes})';
}


}

/// @nodoc
abstract mixin class $LookupsCopyWith<$Res>  {
  factory $LookupsCopyWith(Lookups value, $Res Function(Lookups) _then) = _$LookupsCopyWithImpl;
@useResult
$Res call({
 int version, List<NamedItem> departments, List<CaseType> caseTypes, List<TreatmentType> treatmentTypes, List<ToothCode> toothCodes, List<MedicalHistoryItem> medicalHistoryItems, List<SoftTissueSite> softTissueSites, List<IndexDefinition> indexDefinitions, List<NamedItem> checklistItems, List<FaultCategory> faultCategories, List<Session> sessions, LookupSettings settings,@JsonKey(required: true, disallowNullValue: true) List<GradingScheme> gradingSchemes
});


$LookupSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$LookupsCopyWithImpl<$Res>
    implements $LookupsCopyWith<$Res> {
  _$LookupsCopyWithImpl(this._self, this._then);

  final Lookups _self;
  final $Res Function(Lookups) _then;

/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? departments = null,Object? caseTypes = null,Object? treatmentTypes = null,Object? toothCodes = null,Object? medicalHistoryItems = null,Object? softTissueSites = null,Object? indexDefinitions = null,Object? checklistItems = null,Object? faultCategories = null,Object? sessions = null,Object? settings = null,Object? gradingSchemes = null,}) {
  return _then(Lookups(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,departments: null == departments ? _self.departments : departments // ignore: cast_nullable_to_non_nullable
as List<NamedItem>,caseTypes: null == caseTypes ? _self.caseTypes : caseTypes // ignore: cast_nullable_to_non_nullable
as List<CaseType>,treatmentTypes: null == treatmentTypes ? _self.treatmentTypes : treatmentTypes // ignore: cast_nullable_to_non_nullable
as List<TreatmentType>,toothCodes: null == toothCodes ? _self.toothCodes : toothCodes // ignore: cast_nullable_to_non_nullable
as List<ToothCode>,medicalHistoryItems: null == medicalHistoryItems ? _self.medicalHistoryItems : medicalHistoryItems // ignore: cast_nullable_to_non_nullable
as List<MedicalHistoryItem>,softTissueSites: null == softTissueSites ? _self.softTissueSites : softTissueSites // ignore: cast_nullable_to_non_nullable
as List<SoftTissueSite>,indexDefinitions: null == indexDefinitions ? _self.indexDefinitions : indexDefinitions // ignore: cast_nullable_to_non_nullable
as List<IndexDefinition>,checklistItems: null == checklistItems ? _self.checklistItems : checklistItems // ignore: cast_nullable_to_non_nullable
as List<NamedItem>,faultCategories: null == faultCategories ? _self.faultCategories : faultCategories // ignore: cast_nullable_to_non_nullable
as List<FaultCategory>,sessions: null == sessions ? _self.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<Session>,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as LookupSettings,gradingSchemes: null == gradingSchemes ? _self.gradingSchemes : gradingSchemes // ignore: cast_nullable_to_non_nullable
as List<GradingScheme>,
  ));
}
/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookupSettingsCopyWith<$Res> get settings {
  
  return $LookupSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [Lookups].
extension LookupsPatterns on Lookups {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Lookups value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Lookups() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Lookups value)  $default,){
final _that = this;
switch (_that) {
case _Lookups():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Lookups value)?  $default,){
final _that = this;
switch (_that) {
case _Lookups() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<NamedItem> departments,  List<CaseType> caseTypes,  List<TreatmentType> treatmentTypes,  List<ToothCode> toothCodes,  List<MedicalHistoryItem> medicalHistoryItems,  List<SoftTissueSite> softTissueSites,  List<IndexDefinition> indexDefinitions,  List<NamedItem> checklistItems,  List<FaultCategory> faultCategories,  List<Session> sessions,  LookupSettings settings, @JsonKey(required: true, disallowNullValue: true)  List<GradingScheme> gradingSchemes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Lookups() when $default != null:
return $default(_that.version,_that.departments,_that.caseTypes,_that.treatmentTypes,_that.toothCodes,_that.medicalHistoryItems,_that.softTissueSites,_that.indexDefinitions,_that.checklistItems,_that.faultCategories,_that.sessions,_that.settings,_that.gradingSchemes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<NamedItem> departments,  List<CaseType> caseTypes,  List<TreatmentType> treatmentTypes,  List<ToothCode> toothCodes,  List<MedicalHistoryItem> medicalHistoryItems,  List<SoftTissueSite> softTissueSites,  List<IndexDefinition> indexDefinitions,  List<NamedItem> checklistItems,  List<FaultCategory> faultCategories,  List<Session> sessions,  LookupSettings settings, @JsonKey(required: true, disallowNullValue: true)  List<GradingScheme> gradingSchemes)  $default,) {final _that = this;
switch (_that) {
case _Lookups():
return $default(_that.version,_that.departments,_that.caseTypes,_that.treatmentTypes,_that.toothCodes,_that.medicalHistoryItems,_that.softTissueSites,_that.indexDefinitions,_that.checklistItems,_that.faultCategories,_that.sessions,_that.settings,_that.gradingSchemes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<NamedItem> departments,  List<CaseType> caseTypes,  List<TreatmentType> treatmentTypes,  List<ToothCode> toothCodes,  List<MedicalHistoryItem> medicalHistoryItems,  List<SoftTissueSite> softTissueSites,  List<IndexDefinition> indexDefinitions,  List<NamedItem> checklistItems,  List<FaultCategory> faultCategories,  List<Session> sessions,  LookupSettings settings, @JsonKey(required: true, disallowNullValue: true)  List<GradingScheme> gradingSchemes)?  $default,) {final _that = this;
switch (_that) {
case _Lookups() when $default != null:
return $default(_that.version,_that.departments,_that.caseTypes,_that.treatmentTypes,_that.toothCodes,_that.medicalHistoryItems,_that.softTissueSites,_that.indexDefinitions,_that.checklistItems,_that.faultCategories,_that.sessions,_that.settings,_that.gradingSchemes);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Lookups extends Lookups {
  const _Lookups({required this.version, required  List<NamedItem> departments, required  List<CaseType> caseTypes, required  List<TreatmentType> treatmentTypes, required  List<ToothCode> toothCodes, required  List<MedicalHistoryItem> medicalHistoryItems, required  List<SoftTissueSite> softTissueSites, required  List<IndexDefinition> indexDefinitions, required  List<NamedItem> checklistItems, required  List<FaultCategory> faultCategories, required  List<Session> sessions, required this.settings, @JsonKey(required: true, disallowNullValue: true)  List<GradingScheme> gradingSchemes = const <GradingScheme>[]}): _departments = departments,_caseTypes = caseTypes,_treatmentTypes = treatmentTypes,_toothCodes = toothCodes,_medicalHistoryItems = medicalHistoryItems,_softTissueSites = softTissueSites,_indexDefinitions = indexDefinitions,_checklistItems = checklistItems,_faultCategories = faultCategories,_sessions = sessions,_gradingSchemes = gradingSchemes,super._();
  factory _Lookups.fromJson(Map<String, dynamic> json) => _$LookupsFromJson(json);

@override final  int version;
 final  List<NamedItem> _departments;
@override List<NamedItem> get departments {
  if (_departments is EqualUnmodifiableListView) return _departments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_departments);
}

 final  List<CaseType> _caseTypes;
@override List<CaseType> get caseTypes {
  if (_caseTypes is EqualUnmodifiableListView) return _caseTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_caseTypes);
}

 final  List<TreatmentType> _treatmentTypes;
@override List<TreatmentType> get treatmentTypes {
  if (_treatmentTypes is EqualUnmodifiableListView) return _treatmentTypes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_treatmentTypes);
}

 final  List<ToothCode> _toothCodes;
@override List<ToothCode> get toothCodes {
  if (_toothCodes is EqualUnmodifiableListView) return _toothCodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toothCodes);
}

 final  List<MedicalHistoryItem> _medicalHistoryItems;
@override List<MedicalHistoryItem> get medicalHistoryItems {
  if (_medicalHistoryItems is EqualUnmodifiableListView) return _medicalHistoryItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medicalHistoryItems);
}

 final  List<SoftTissueSite> _softTissueSites;
@override List<SoftTissueSite> get softTissueSites {
  if (_softTissueSites is EqualUnmodifiableListView) return _softTissueSites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_softTissueSites);
}

 final  List<IndexDefinition> _indexDefinitions;
@override List<IndexDefinition> get indexDefinitions {
  if (_indexDefinitions is EqualUnmodifiableListView) return _indexDefinitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_indexDefinitions);
}

 final  List<NamedItem> _checklistItems;
@override List<NamedItem> get checklistItems {
  if (_checklistItems is EqualUnmodifiableListView) return _checklistItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checklistItems);
}

 final  List<FaultCategory> _faultCategories;
@override List<FaultCategory> get faultCategories {
  if (_faultCategories is EqualUnmodifiableListView) return _faultCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_faultCategories);
}

 final  List<Session> _sessions;
@override List<Session> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}

@override final  LookupSettings settings;
/// P1.15: every active grading scheme (ADR-DS9AA4EBQNDGB). Required in the JSON, so a
/// cache from before it fails to parse and is fetched again; empty by default in code.
 final  List<GradingScheme> _gradingSchemes;
/// P1.15: every active grading scheme (ADR-DS9AA4EBQNDGB). Required in the JSON, so a
/// cache from before it fails to parse and is fetched again; empty by default in code.
@override@JsonKey(required: true, disallowNullValue: true) List<GradingScheme> get gradingSchemes {
  if (_gradingSchemes is EqualUnmodifiableListView) return _gradingSchemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gradingSchemes);
}


/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookupsCopyWith<_Lookups> get copyWith => __$LookupsCopyWithImpl<_Lookups>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LookupsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Lookups&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.departments, _departments)&&const DeepCollectionEquality().equals(other.caseTypes, _caseTypes)&&const DeepCollectionEquality().equals(other.treatmentTypes, _treatmentTypes)&&const DeepCollectionEquality().equals(other.toothCodes, _toothCodes)&&const DeepCollectionEquality().equals(other.medicalHistoryItems, _medicalHistoryItems)&&const DeepCollectionEquality().equals(other.softTissueSites, _softTissueSites)&&const DeepCollectionEquality().equals(other.indexDefinitions, _indexDefinitions)&&const DeepCollectionEquality().equals(other.checklistItems, _checklistItems)&&const DeepCollectionEquality().equals(other.faultCategories, _faultCategories)&&const DeepCollectionEquality().equals(other.sessions, _sessions)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other.gradingSchemes, _gradingSchemes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_departments),const DeepCollectionEquality().hash(_caseTypes),const DeepCollectionEquality().hash(_treatmentTypes),const DeepCollectionEquality().hash(_toothCodes),const DeepCollectionEquality().hash(_medicalHistoryItems),const DeepCollectionEquality().hash(_softTissueSites),const DeepCollectionEquality().hash(_indexDefinitions),const DeepCollectionEquality().hash(_checklistItems),const DeepCollectionEquality().hash(_faultCategories),const DeepCollectionEquality().hash(_sessions),settings,const DeepCollectionEquality().hash(_gradingSchemes));
}

@override
String toString() {
    return 'Lookups(version: $version, departments: $departments, caseTypes: $caseTypes, treatmentTypes: $treatmentTypes, toothCodes: $toothCodes, medicalHistoryItems: $medicalHistoryItems, softTissueSites: $softTissueSites, indexDefinitions: $indexDefinitions, checklistItems: $checklistItems, faultCategories: $faultCategories, sessions: $sessions, settings: $settings, gradingSchemes: $gradingSchemes)';
}


}

/// @nodoc
abstract mixin class _$LookupsCopyWith<$Res> implements $LookupsCopyWith<$Res> {
  factory _$LookupsCopyWith(_Lookups value, $Res Function(_Lookups) _then) = __$LookupsCopyWithImpl;
@override @useResult
$Res call({
 int version, List<NamedItem> departments, List<CaseType> caseTypes, List<TreatmentType> treatmentTypes, List<ToothCode> toothCodes, List<MedicalHistoryItem> medicalHistoryItems, List<SoftTissueSite> softTissueSites, List<IndexDefinition> indexDefinitions, List<NamedItem> checklistItems, List<FaultCategory> faultCategories, List<Session> sessions, LookupSettings settings,@JsonKey(required: true, disallowNullValue: true) List<GradingScheme> gradingSchemes
});


@override $LookupSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class __$LookupsCopyWithImpl<$Res>
    implements _$LookupsCopyWith<$Res> {
  __$LookupsCopyWithImpl(this._self, this._then);

  final _Lookups _self;
  final $Res Function(_Lookups) _then;

/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? departments = null,Object? caseTypes = null,Object? treatmentTypes = null,Object? toothCodes = null,Object? medicalHistoryItems = null,Object? softTissueSites = null,Object? indexDefinitions = null,Object? checklistItems = null,Object? faultCategories = null,Object? sessions = null,Object? settings = null,Object? gradingSchemes = null,}) {
  return _then(_Lookups(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,departments: null == departments ? _self._departments : departments // ignore: cast_nullable_to_non_nullable
as List<NamedItem>,caseTypes: null == caseTypes ? _self._caseTypes : caseTypes // ignore: cast_nullable_to_non_nullable
as List<CaseType>,treatmentTypes: null == treatmentTypes ? _self._treatmentTypes : treatmentTypes // ignore: cast_nullable_to_non_nullable
as List<TreatmentType>,toothCodes: null == toothCodes ? _self._toothCodes : toothCodes // ignore: cast_nullable_to_non_nullable
as List<ToothCode>,medicalHistoryItems: null == medicalHistoryItems ? _self._medicalHistoryItems : medicalHistoryItems // ignore: cast_nullable_to_non_nullable
as List<MedicalHistoryItem>,softTissueSites: null == softTissueSites ? _self._softTissueSites : softTissueSites // ignore: cast_nullable_to_non_nullable
as List<SoftTissueSite>,indexDefinitions: null == indexDefinitions ? _self._indexDefinitions : indexDefinitions // ignore: cast_nullable_to_non_nullable
as List<IndexDefinition>,checklistItems: null == checklistItems ? _self._checklistItems : checklistItems // ignore: cast_nullable_to_non_nullable
as List<NamedItem>,faultCategories: null == faultCategories ? _self._faultCategories : faultCategories // ignore: cast_nullable_to_non_nullable
as List<FaultCategory>,sessions: null == sessions ? _self._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<Session>,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as LookupSettings,gradingSchemes: null == gradingSchemes ? _self._gradingSchemes : gradingSchemes // ignore: cast_nullable_to_non_nullable
as List<GradingScheme>,
  ));
}

/// Create a copy of Lookups
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookupSettingsCopyWith<$Res> get settings {
  
  return $LookupSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// @nodoc
mixin _$NamedItem {

 int get id; String get name;
/// Create a copy of NamedItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NamedItemCopyWith<NamedItem> get copyWith => _$NamedItemCopyWithImpl<NamedItem>(this as NamedItem, _$identity);

  /// Serializes this NamedItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NamedItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NamedItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NamedItem;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as NamedItem;
  return 'NamedItem(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $NamedItemCopyWith<$Res>  {
  factory $NamedItemCopyWith(NamedItem value, $Res Function(NamedItem) _then) = _$NamedItemCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$NamedItemCopyWithImpl<$Res>
    implements $NamedItemCopyWith<$Res> {
  _$NamedItemCopyWithImpl(this._self, this._then);

  final NamedItem _self;
  final $Res Function(NamedItem) _then;

/// Create a copy of NamedItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(NamedItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NamedItem].
extension NamedItemPatterns on NamedItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NamedItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NamedItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NamedItem value)  $default,){
final _that = this;
switch (_that) {
case _NamedItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NamedItem value)?  $default,){
final _that = this;
switch (_that) {
case _NamedItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NamedItem() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name)  $default,) {final _that = this;
switch (_that) {
case _NamedItem():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _NamedItem() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _NamedItem implements NamedItem {
  const _NamedItem({required this.id, required this.name});
  factory _NamedItem.fromJson(Map<String, dynamic> json) => _$NamedItemFromJson(json);

@override final  int id;
@override final  String name;

/// Create a copy of NamedItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NamedItemCopyWith<_NamedItem> get copyWith => __$NamedItemCopyWithImpl<_NamedItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NamedItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NamedItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'NamedItem(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$NamedItemCopyWith<$Res> implements $NamedItemCopyWith<$Res> {
  factory _$NamedItemCopyWith(_NamedItem value, $Res Function(_NamedItem) _then) = __$NamedItemCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$NamedItemCopyWithImpl<$Res>
    implements _$NamedItemCopyWith<$Res> {
  __$NamedItemCopyWithImpl(this._self, this._then);

  final _NamedItem _self;
  final $Res Function(_NamedItem) _then;

/// Create a copy of NamedItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_NamedItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SoftTissueSite {

 int get id; String get name;/// Where it is on the 3D mouth.
@JsonKey(unknownEnumValue: MouthArea.unknown) MouthArea get area;
/// Create a copy of SoftTissueSite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoftTissueSiteCopyWith<SoftTissueSite> get copyWith => _$SoftTissueSiteCopyWithImpl<SoftTissueSite>(this as SoftTissueSite, _$identity);

  /// Serializes this SoftTissueSite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SoftTissueSite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoftTissueSite&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.area, _this.area) || other.area == _this.area));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SoftTissueSite;
  return Object.hash(runtimeType,_this.id,_this.name,_this.area);
}

@override
String toString() {
  final _this = this as SoftTissueSite;
  return 'SoftTissueSite(id: ${_this.id}, name: ${_this.name}, area: ${_this.area})';
}


}

/// @nodoc
abstract mixin class $SoftTissueSiteCopyWith<$Res>  {
  factory $SoftTissueSiteCopyWith(SoftTissueSite value, $Res Function(SoftTissueSite) _then) = _$SoftTissueSiteCopyWithImpl;
@useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: MouthArea.unknown) MouthArea area
});




}
/// @nodoc
class _$SoftTissueSiteCopyWithImpl<$Res>
    implements $SoftTissueSiteCopyWith<$Res> {
  _$SoftTissueSiteCopyWithImpl(this._self, this._then);

  final SoftTissueSite _self;
  final $Res Function(SoftTissueSite) _then;

/// Create a copy of SoftTissueSite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? area = null,}) {
  return _then(SoftTissueSite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as MouthArea,
  ));
}

}


/// Adds pattern-matching-related methods to [SoftTissueSite].
extension SoftTissueSitePatterns on SoftTissueSite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoftTissueSite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoftTissueSite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoftTissueSite value)  $default,){
final _that = this;
switch (_that) {
case _SoftTissueSite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoftTissueSite value)?  $default,){
final _that = this;
switch (_that) {
case _SoftTissueSite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: MouthArea.unknown)  MouthArea area)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoftTissueSite() when $default != null:
return $default(_that.id,_that.name,_that.area);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: MouthArea.unknown)  MouthArea area)  $default,) {final _that = this;
switch (_that) {
case _SoftTissueSite():
return $default(_that.id,_that.name,_that.area);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name, @JsonKey(unknownEnumValue: MouthArea.unknown)  MouthArea area)?  $default,) {final _that = this;
switch (_that) {
case _SoftTissueSite() when $default != null:
return $default(_that.id,_that.name,_that.area);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _SoftTissueSite implements SoftTissueSite {
  const _SoftTissueSite({required this.id, required this.name, @JsonKey(unknownEnumValue: MouthArea.unknown) required this.area});
  factory _SoftTissueSite.fromJson(Map<String, dynamic> json) => _$SoftTissueSiteFromJson(json);

@override final  int id;
@override final  String name;
/// Where it is on the 3D mouth.
@override@JsonKey(unknownEnumValue: MouthArea.unknown) final  MouthArea area;

/// Create a copy of SoftTissueSite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoftTissueSiteCopyWith<_SoftTissueSite> get copyWith => __$SoftTissueSiteCopyWithImpl<_SoftTissueSite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoftTissueSiteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoftTissueSite&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.area, area) || other.area == area));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,area);
}

@override
String toString() {
    return 'SoftTissueSite(id: $id, name: $name, area: $area)';
}


}

/// @nodoc
abstract mixin class _$SoftTissueSiteCopyWith<$Res> implements $SoftTissueSiteCopyWith<$Res> {
  factory _$SoftTissueSiteCopyWith(_SoftTissueSite value, $Res Function(_SoftTissueSite) _then) = __$SoftTissueSiteCopyWithImpl;
@override @useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: MouthArea.unknown) MouthArea area
});




}
/// @nodoc
class __$SoftTissueSiteCopyWithImpl<$Res>
    implements _$SoftTissueSiteCopyWith<$Res> {
  __$SoftTissueSiteCopyWithImpl(this._self, this._then);

  final _SoftTissueSite _self;
  final $Res Function(_SoftTissueSite) _then;

/// Create a copy of SoftTissueSite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? area = null,}) {
  return _then(_SoftTissueSite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as MouthArea,
  ));
}


}


/// @nodoc
mixin _$CaseType {

 int get id; String get name;@JsonKey(unknownEnumValue: CaseKind.unknown) CaseKind get kind;
/// Create a copy of CaseType
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaseTypeCopyWith<CaseType> get copyWith => _$CaseTypeCopyWithImpl<CaseType>(this as CaseType, _$identity);

  /// Serializes this CaseType to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CaseType;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaseType&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CaseType;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind);
}

@override
String toString() {
  final _this = this as CaseType;
  return 'CaseType(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $CaseTypeCopyWith<$Res>  {
  factory $CaseTypeCopyWith(CaseType value, $Res Function(CaseType) _then) = _$CaseTypeCopyWithImpl;
@useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: CaseKind.unknown) CaseKind kind
});




}
/// @nodoc
class _$CaseTypeCopyWithImpl<$Res>
    implements $CaseTypeCopyWith<$Res> {
  _$CaseTypeCopyWithImpl(this._self, this._then);

  final CaseType _self;
  final $Res Function(CaseType) _then;

/// Create a copy of CaseType
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,}) {
  return _then(CaseType(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CaseKind,
  ));
}

}


/// Adds pattern-matching-related methods to [CaseType].
extension CaseTypePatterns on CaseType {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaseType value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaseType() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaseType value)  $default,){
final _that = this;
switch (_that) {
case _CaseType():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaseType value)?  $default,){
final _that = this;
switch (_that) {
case _CaseType() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: CaseKind.unknown)  CaseKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaseType() when $default != null:
return $default(_that.id,_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: CaseKind.unknown)  CaseKind kind)  $default,) {final _that = this;
switch (_that) {
case _CaseType():
return $default(_that.id,_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name, @JsonKey(unknownEnumValue: CaseKind.unknown)  CaseKind kind)?  $default,) {final _that = this;
switch (_that) {
case _CaseType() when $default != null:
return $default(_that.id,_that.name,_that.kind);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _CaseType implements CaseType {
  const _CaseType({required this.id, required this.name, @JsonKey(unknownEnumValue: CaseKind.unknown) required this.kind});
  factory _CaseType.fromJson(Map<String, dynamic> json) => _$CaseTypeFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey(unknownEnumValue: CaseKind.unknown) final  CaseKind kind;

/// Create a copy of CaseType
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaseTypeCopyWith<_CaseType> get copyWith => __$CaseTypeCopyWithImpl<_CaseType>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaseTypeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaseType&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind);
}

@override
String toString() {
    return 'CaseType(id: $id, name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$CaseTypeCopyWith<$Res> implements $CaseTypeCopyWith<$Res> {
  factory _$CaseTypeCopyWith(_CaseType value, $Res Function(_CaseType) _then) = __$CaseTypeCopyWithImpl;
@override @useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: CaseKind.unknown) CaseKind kind
});




}
/// @nodoc
class __$CaseTypeCopyWithImpl<$Res>
    implements _$CaseTypeCopyWith<$Res> {
  __$CaseTypeCopyWithImpl(this._self, this._then);

  final _CaseType _self;
  final $Res Function(_CaseType) _then;

/// Create a copy of CaseType
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,}) {
  return _then(_CaseType(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CaseKind,
  ));
}


}


/// @nodoc
mixin _$TreatmentType {

 int get id; String get name; int get departmentId; int get caseTypeId;
/// Create a copy of TreatmentType
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TreatmentTypeCopyWith<TreatmentType> get copyWith => _$TreatmentTypeCopyWithImpl<TreatmentType>(this as TreatmentType, _$identity);

  /// Serializes this TreatmentType to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TreatmentType;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TreatmentType&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.departmentId, _this.departmentId) || other.departmentId == _this.departmentId)&&(identical(other.caseTypeId, _this.caseTypeId) || other.caseTypeId == _this.caseTypeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TreatmentType;
  return Object.hash(runtimeType,_this.id,_this.name,_this.departmentId,_this.caseTypeId);
}

@override
String toString() {
  final _this = this as TreatmentType;
  return 'TreatmentType(id: ${_this.id}, name: ${_this.name}, departmentId: ${_this.departmentId}, caseTypeId: ${_this.caseTypeId})';
}


}

/// @nodoc
abstract mixin class $TreatmentTypeCopyWith<$Res>  {
  factory $TreatmentTypeCopyWith(TreatmentType value, $Res Function(TreatmentType) _then) = _$TreatmentTypeCopyWithImpl;
@useResult
$Res call({
 int id, String name, int departmentId, int caseTypeId
});




}
/// @nodoc
class _$TreatmentTypeCopyWithImpl<$Res>
    implements $TreatmentTypeCopyWith<$Res> {
  _$TreatmentTypeCopyWithImpl(this._self, this._then);

  final TreatmentType _self;
  final $Res Function(TreatmentType) _then;

/// Create a copy of TreatmentType
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? departmentId = null,Object? caseTypeId = null,}) {
  return _then(TreatmentType(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int,caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TreatmentType].
extension TreatmentTypePatterns on TreatmentType {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TreatmentType value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TreatmentType() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TreatmentType value)  $default,){
final _that = this;
switch (_that) {
case _TreatmentType():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TreatmentType value)?  $default,){
final _that = this;
switch (_that) {
case _TreatmentType() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int departmentId,  int caseTypeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TreatmentType() when $default != null:
return $default(_that.id,_that.name,_that.departmentId,_that.caseTypeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int departmentId,  int caseTypeId)  $default,) {final _that = this;
switch (_that) {
case _TreatmentType():
return $default(_that.id,_that.name,_that.departmentId,_that.caseTypeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int departmentId,  int caseTypeId)?  $default,) {final _that = this;
switch (_that) {
case _TreatmentType() when $default != null:
return $default(_that.id,_that.name,_that.departmentId,_that.caseTypeId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _TreatmentType implements TreatmentType {
  const _TreatmentType({required this.id, required this.name, required this.departmentId, required this.caseTypeId});
  factory _TreatmentType.fromJson(Map<String, dynamic> json) => _$TreatmentTypeFromJson(json);

@override final  int id;
@override final  String name;
@override final  int departmentId;
@override final  int caseTypeId;

/// Create a copy of TreatmentType
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TreatmentTypeCopyWith<_TreatmentType> get copyWith => __$TreatmentTypeCopyWithImpl<_TreatmentType>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TreatmentTypeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TreatmentType&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.caseTypeId, caseTypeId) || other.caseTypeId == caseTypeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,departmentId,caseTypeId);
}

@override
String toString() {
    return 'TreatmentType(id: $id, name: $name, departmentId: $departmentId, caseTypeId: $caseTypeId)';
}


}

/// @nodoc
abstract mixin class _$TreatmentTypeCopyWith<$Res> implements $TreatmentTypeCopyWith<$Res> {
  factory _$TreatmentTypeCopyWith(_TreatmentType value, $Res Function(_TreatmentType) _then) = __$TreatmentTypeCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int departmentId, int caseTypeId
});




}
/// @nodoc
class __$TreatmentTypeCopyWithImpl<$Res>
    implements _$TreatmentTypeCopyWith<$Res> {
  __$TreatmentTypeCopyWithImpl(this._self, this._then);

  final _TreatmentType _self;
  final $Res Function(_TreatmentType) _then;

/// Create a copy of TreatmentType
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? departmentId = null,Object? caseTypeId = null,}) {
  return _then(_TreatmentType(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,departmentId: null == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int,caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ToothCode {

 int get id; String get letter; String get meaning; String get color;
/// Create a copy of ToothCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToothCodeCopyWith<ToothCode> get copyWith => _$ToothCodeCopyWithImpl<ToothCode>(this as ToothCode, _$identity);

  /// Serializes this ToothCode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ToothCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToothCode&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.letter, _this.letter) || other.letter == _this.letter)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning)&&(identical(other.color, _this.color) || other.color == _this.color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ToothCode;
  return Object.hash(runtimeType,_this.id,_this.letter,_this.meaning,_this.color);
}

@override
String toString() {
  final _this = this as ToothCode;
  return 'ToothCode(id: ${_this.id}, letter: ${_this.letter}, meaning: ${_this.meaning}, color: ${_this.color})';
}


}

/// @nodoc
abstract mixin class $ToothCodeCopyWith<$Res>  {
  factory $ToothCodeCopyWith(ToothCode value, $Res Function(ToothCode) _then) = _$ToothCodeCopyWithImpl;
@useResult
$Res call({
 int id, String letter, String meaning, String color
});




}
/// @nodoc
class _$ToothCodeCopyWithImpl<$Res>
    implements $ToothCodeCopyWith<$Res> {
  _$ToothCodeCopyWithImpl(this._self, this._then);

  final ToothCode _self;
  final $Res Function(ToothCode) _then;

/// Create a copy of ToothCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? letter = null,Object? meaning = null,Object? color = null,}) {
  return _then(ToothCode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,letter: null == letter ? _self.letter : letter // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ToothCode].
extension ToothCodePatterns on ToothCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToothCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToothCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToothCode value)  $default,){
final _that = this;
switch (_that) {
case _ToothCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToothCode value)?  $default,){
final _that = this;
switch (_that) {
case _ToothCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String letter,  String meaning,  String color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToothCode() when $default != null:
return $default(_that.id,_that.letter,_that.meaning,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String letter,  String meaning,  String color)  $default,) {final _that = this;
switch (_that) {
case _ToothCode():
return $default(_that.id,_that.letter,_that.meaning,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String letter,  String meaning,  String color)?  $default,) {final _that = this;
switch (_that) {
case _ToothCode() when $default != null:
return $default(_that.id,_that.letter,_that.meaning,_that.color);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ToothCode implements ToothCode {
  const _ToothCode({required this.id, required this.letter, required this.meaning, required this.color});
  factory _ToothCode.fromJson(Map<String, dynamic> json) => _$ToothCodeFromJson(json);

@override final  int id;
@override final  String letter;
@override final  String meaning;
@override final  String color;

/// Create a copy of ToothCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToothCodeCopyWith<_ToothCode> get copyWith => __$ToothCodeCopyWithImpl<_ToothCode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToothCodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToothCode&&(identical(other.id, id) || other.id == id)&&(identical(other.letter, letter) || other.letter == letter)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,letter,meaning,color);
}

@override
String toString() {
    return 'ToothCode(id: $id, letter: $letter, meaning: $meaning, color: $color)';
}


}

/// @nodoc
abstract mixin class _$ToothCodeCopyWith<$Res> implements $ToothCodeCopyWith<$Res> {
  factory _$ToothCodeCopyWith(_ToothCode value, $Res Function(_ToothCode) _then) = __$ToothCodeCopyWithImpl;
@override @useResult
$Res call({
 int id, String letter, String meaning, String color
});




}
/// @nodoc
class __$ToothCodeCopyWithImpl<$Res>
    implements _$ToothCodeCopyWith<$Res> {
  __$ToothCodeCopyWithImpl(this._self, this._then);

  final _ToothCode _self;
  final $Res Function(_ToothCode) _then;

/// Create a copy of ToothCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? letter = null,Object? meaning = null,Object? color = null,}) {
  return _then(_ToothCode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,letter: null == letter ? _self.letter : letter // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MedicalHistoryItem {

 int get id; String get question;@JsonKey(unknownEnumValue: AnswerType.unknown) AnswerType get answerType; bool get isAlert;
/// Create a copy of MedicalHistoryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicalHistoryItemCopyWith<MedicalHistoryItem> get copyWith => _$MedicalHistoryItemCopyWithImpl<MedicalHistoryItem>(this as MedicalHistoryItem, _$identity);

  /// Serializes this MedicalHistoryItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MedicalHistoryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicalHistoryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.answerType, _this.answerType) || other.answerType == _this.answerType)&&(identical(other.isAlert, _this.isAlert) || other.isAlert == _this.isAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MedicalHistoryItem;
  return Object.hash(runtimeType,_this.id,_this.question,_this.answerType,_this.isAlert);
}

@override
String toString() {
  final _this = this as MedicalHistoryItem;
  return 'MedicalHistoryItem(id: ${_this.id}, question: ${_this.question}, answerType: ${_this.answerType}, isAlert: ${_this.isAlert})';
}


}

/// @nodoc
abstract mixin class $MedicalHistoryItemCopyWith<$Res>  {
  factory $MedicalHistoryItemCopyWith(MedicalHistoryItem value, $Res Function(MedicalHistoryItem) _then) = _$MedicalHistoryItemCopyWithImpl;
@useResult
$Res call({
 int id, String question,@JsonKey(unknownEnumValue: AnswerType.unknown) AnswerType answerType, bool isAlert
});




}
/// @nodoc
class _$MedicalHistoryItemCopyWithImpl<$Res>
    implements $MedicalHistoryItemCopyWith<$Res> {
  _$MedicalHistoryItemCopyWithImpl(this._self, this._then);

  final MedicalHistoryItem _self;
  final $Res Function(MedicalHistoryItem) _then;

/// Create a copy of MedicalHistoryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? question = null,Object? answerType = null,Object? isAlert = null,}) {
  return _then(MedicalHistoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,answerType: null == answerType ? _self.answerType : answerType // ignore: cast_nullable_to_non_nullable
as AnswerType,isAlert: null == isAlert ? _self.isAlert : isAlert // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicalHistoryItem].
extension MedicalHistoryItemPatterns on MedicalHistoryItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicalHistoryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicalHistoryItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicalHistoryItem value)  $default,){
final _that = this;
switch (_that) {
case _MedicalHistoryItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicalHistoryItem value)?  $default,){
final _that = this;
switch (_that) {
case _MedicalHistoryItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String question, @JsonKey(unknownEnumValue: AnswerType.unknown)  AnswerType answerType,  bool isAlert)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicalHistoryItem() when $default != null:
return $default(_that.id,_that.question,_that.answerType,_that.isAlert);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String question, @JsonKey(unknownEnumValue: AnswerType.unknown)  AnswerType answerType,  bool isAlert)  $default,) {final _that = this;
switch (_that) {
case _MedicalHistoryItem():
return $default(_that.id,_that.question,_that.answerType,_that.isAlert);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String question, @JsonKey(unknownEnumValue: AnswerType.unknown)  AnswerType answerType,  bool isAlert)?  $default,) {final _that = this;
switch (_that) {
case _MedicalHistoryItem() when $default != null:
return $default(_that.id,_that.question,_that.answerType,_that.isAlert);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _MedicalHistoryItem implements MedicalHistoryItem {
  const _MedicalHistoryItem({required this.id, required this.question, @JsonKey(unknownEnumValue: AnswerType.unknown) required this.answerType, required this.isAlert});
  factory _MedicalHistoryItem.fromJson(Map<String, dynamic> json) => _$MedicalHistoryItemFromJson(json);

@override final  int id;
@override final  String question;
@override@JsonKey(unknownEnumValue: AnswerType.unknown) final  AnswerType answerType;
@override final  bool isAlert;

/// Create a copy of MedicalHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicalHistoryItemCopyWith<_MedicalHistoryItem> get copyWith => __$MedicalHistoryItemCopyWithImpl<_MedicalHistoryItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicalHistoryItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicalHistoryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.question, question) || other.question == question)&&(identical(other.answerType, answerType) || other.answerType == answerType)&&(identical(other.isAlert, isAlert) || other.isAlert == isAlert));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,question,answerType,isAlert);
}

@override
String toString() {
    return 'MedicalHistoryItem(id: $id, question: $question, answerType: $answerType, isAlert: $isAlert)';
}


}

/// @nodoc
abstract mixin class _$MedicalHistoryItemCopyWith<$Res> implements $MedicalHistoryItemCopyWith<$Res> {
  factory _$MedicalHistoryItemCopyWith(_MedicalHistoryItem value, $Res Function(_MedicalHistoryItem) _then) = __$MedicalHistoryItemCopyWithImpl;
@override @useResult
$Res call({
 int id, String question,@JsonKey(unknownEnumValue: AnswerType.unknown) AnswerType answerType, bool isAlert
});




}
/// @nodoc
class __$MedicalHistoryItemCopyWithImpl<$Res>
    implements _$MedicalHistoryItemCopyWith<$Res> {
  __$MedicalHistoryItemCopyWithImpl(this._self, this._then);

  final _MedicalHistoryItem _self;
  final $Res Function(_MedicalHistoryItem) _then;

/// Create a copy of MedicalHistoryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? question = null,Object? answerType = null,Object? isAlert = null,}) {
  return _then(_MedicalHistoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,answerType: null == answerType ? _self.answerType : answerType // ignore: cast_nullable_to_non_nullable
as AnswerType,isAlert: null == isAlert ? _self.isAlert : isAlert // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$IndexDefinition {

 int get id;@JsonKey(unknownEnumValue: IndexKind.unknown) IndexKind get kind; int get tooth;@JsonKey(unknownEnumValue: Surface.unknown) Surface get surface; int get minScore; int get maxScore;
/// Create a copy of IndexDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexDefinitionCopyWith<IndexDefinition> get copyWith => _$IndexDefinitionCopyWithImpl<IndexDefinition>(this as IndexDefinition, _$identity);

  /// Serializes this IndexDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IndexDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexDefinition&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.tooth, _this.tooth) || other.tooth == _this.tooth)&&(identical(other.surface, _this.surface) || other.surface == _this.surface)&&(identical(other.minScore, _this.minScore) || other.minScore == _this.minScore)&&(identical(other.maxScore, _this.maxScore) || other.maxScore == _this.maxScore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IndexDefinition;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.tooth,_this.surface,_this.minScore,_this.maxScore);
}

@override
String toString() {
  final _this = this as IndexDefinition;
  return 'IndexDefinition(id: ${_this.id}, kind: ${_this.kind}, tooth: ${_this.tooth}, surface: ${_this.surface}, minScore: ${_this.minScore}, maxScore: ${_this.maxScore})';
}


}

/// @nodoc
abstract mixin class $IndexDefinitionCopyWith<$Res>  {
  factory $IndexDefinitionCopyWith(IndexDefinition value, $Res Function(IndexDefinition) _then) = _$IndexDefinitionCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: IndexKind.unknown) IndexKind kind, int tooth,@JsonKey(unknownEnumValue: Surface.unknown) Surface surface, int minScore, int maxScore
});




}
/// @nodoc
class _$IndexDefinitionCopyWithImpl<$Res>
    implements $IndexDefinitionCopyWith<$Res> {
  _$IndexDefinitionCopyWithImpl(this._self, this._then);

  final IndexDefinition _self;
  final $Res Function(IndexDefinition) _then;

/// Create a copy of IndexDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? tooth = null,Object? surface = null,Object? minScore = null,Object? maxScore = null,}) {
  return _then(IndexDefinition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as IndexKind,tooth: null == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int,surface: null == surface ? _self.surface : surface // ignore: cast_nullable_to_non_nullable
as Surface,minScore: null == minScore ? _self.minScore : minScore // ignore: cast_nullable_to_non_nullable
as int,maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [IndexDefinition].
extension IndexDefinitionPatterns on IndexDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexDefinition value)  $default,){
final _that = this;
switch (_that) {
case _IndexDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _IndexDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: IndexKind.unknown)  IndexKind kind,  int tooth, @JsonKey(unknownEnumValue: Surface.unknown)  Surface surface,  int minScore,  int maxScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexDefinition() when $default != null:
return $default(_that.id,_that.kind,_that.tooth,_that.surface,_that.minScore,_that.maxScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(unknownEnumValue: IndexKind.unknown)  IndexKind kind,  int tooth, @JsonKey(unknownEnumValue: Surface.unknown)  Surface surface,  int minScore,  int maxScore)  $default,) {final _that = this;
switch (_that) {
case _IndexDefinition():
return $default(_that.id,_that.kind,_that.tooth,_that.surface,_that.minScore,_that.maxScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(unknownEnumValue: IndexKind.unknown)  IndexKind kind,  int tooth, @JsonKey(unknownEnumValue: Surface.unknown)  Surface surface,  int minScore,  int maxScore)?  $default,) {final _that = this;
switch (_that) {
case _IndexDefinition() when $default != null:
return $default(_that.id,_that.kind,_that.tooth,_that.surface,_that.minScore,_that.maxScore);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _IndexDefinition implements IndexDefinition {
  const _IndexDefinition({required this.id, @JsonKey(unknownEnumValue: IndexKind.unknown) required this.kind, required this.tooth, @JsonKey(unknownEnumValue: Surface.unknown) required this.surface, required this.minScore, required this.maxScore});
  factory _IndexDefinition.fromJson(Map<String, dynamic> json) => _$IndexDefinitionFromJson(json);

@override final  int id;
@override@JsonKey(unknownEnumValue: IndexKind.unknown) final  IndexKind kind;
@override final  int tooth;
@override@JsonKey(unknownEnumValue: Surface.unknown) final  Surface surface;
@override final  int minScore;
@override final  int maxScore;

/// Create a copy of IndexDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexDefinitionCopyWith<_IndexDefinition> get copyWith => __$IndexDefinitionCopyWithImpl<_IndexDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IndexDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexDefinition&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.tooth, tooth) || other.tooth == tooth)&&(identical(other.surface, surface) || other.surface == surface)&&(identical(other.minScore, minScore) || other.minScore == minScore)&&(identical(other.maxScore, maxScore) || other.maxScore == maxScore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,tooth,surface,minScore,maxScore);
}

@override
String toString() {
    return 'IndexDefinition(id: $id, kind: $kind, tooth: $tooth, surface: $surface, minScore: $minScore, maxScore: $maxScore)';
}


}

/// @nodoc
abstract mixin class _$IndexDefinitionCopyWith<$Res> implements $IndexDefinitionCopyWith<$Res> {
  factory _$IndexDefinitionCopyWith(_IndexDefinition value, $Res Function(_IndexDefinition) _then) = __$IndexDefinitionCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(unknownEnumValue: IndexKind.unknown) IndexKind kind, int tooth,@JsonKey(unknownEnumValue: Surface.unknown) Surface surface, int minScore, int maxScore
});




}
/// @nodoc
class __$IndexDefinitionCopyWithImpl<$Res>
    implements _$IndexDefinitionCopyWith<$Res> {
  __$IndexDefinitionCopyWithImpl(this._self, this._then);

  final _IndexDefinition _self;
  final $Res Function(_IndexDefinition) _then;

/// Create a copy of IndexDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? tooth = null,Object? surface = null,Object? minScore = null,Object? maxScore = null,}) {
  return _then(_IndexDefinition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as IndexKind,tooth: null == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int,surface: null == surface ? _self.surface : surface // ignore: cast_nullable_to_non_nullable
as Surface,minScore: null == minScore ? _self.minScore : minScore // ignore: cast_nullable_to_non_nullable
as int,maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$FaultCategory {

 int get id; String get name; bool get blocksChair;
/// Create a copy of FaultCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaultCategoryCopyWith<FaultCategory> get copyWith => _$FaultCategoryCopyWithImpl<FaultCategory>(this as FaultCategory, _$identity);

  /// Serializes this FaultCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FaultCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaultCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.blocksChair, _this.blocksChair) || other.blocksChair == _this.blocksChair));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FaultCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.blocksChair);
}

@override
String toString() {
  final _this = this as FaultCategory;
  return 'FaultCategory(id: ${_this.id}, name: ${_this.name}, blocksChair: ${_this.blocksChair})';
}


}

/// @nodoc
abstract mixin class $FaultCategoryCopyWith<$Res>  {
  factory $FaultCategoryCopyWith(FaultCategory value, $Res Function(FaultCategory) _then) = _$FaultCategoryCopyWithImpl;
@useResult
$Res call({
 int id, String name, bool blocksChair
});




}
/// @nodoc
class _$FaultCategoryCopyWithImpl<$Res>
    implements $FaultCategoryCopyWith<$Res> {
  _$FaultCategoryCopyWithImpl(this._self, this._then);

  final FaultCategory _self;
  final $Res Function(FaultCategory) _then;

/// Create a copy of FaultCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? blocksChair = null,}) {
  return _then(FaultCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FaultCategory].
extension FaultCategoryPatterns on FaultCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaultCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaultCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaultCategory value)  $default,){
final _that = this;
switch (_that) {
case _FaultCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaultCategory value)?  $default,){
final _that = this;
switch (_that) {
case _FaultCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  bool blocksChair)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaultCategory() when $default != null:
return $default(_that.id,_that.name,_that.blocksChair);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  bool blocksChair)  $default,) {final _that = this;
switch (_that) {
case _FaultCategory():
return $default(_that.id,_that.name,_that.blocksChair);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  bool blocksChair)?  $default,) {final _that = this;
switch (_that) {
case _FaultCategory() when $default != null:
return $default(_that.id,_that.name,_that.blocksChair);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _FaultCategory implements FaultCategory {
  const _FaultCategory({required this.id, required this.name, required this.blocksChair});
  factory _FaultCategory.fromJson(Map<String, dynamic> json) => _$FaultCategoryFromJson(json);

@override final  int id;
@override final  String name;
@override final  bool blocksChair;

/// Create a copy of FaultCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaultCategoryCopyWith<_FaultCategory> get copyWith => __$FaultCategoryCopyWithImpl<_FaultCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FaultCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaultCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.blocksChair, blocksChair) || other.blocksChair == blocksChair));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,blocksChair);
}

@override
String toString() {
    return 'FaultCategory(id: $id, name: $name, blocksChair: $blocksChair)';
}


}

/// @nodoc
abstract mixin class _$FaultCategoryCopyWith<$Res> implements $FaultCategoryCopyWith<$Res> {
  factory _$FaultCategoryCopyWith(_FaultCategory value, $Res Function(_FaultCategory) _then) = __$FaultCategoryCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, bool blocksChair
});




}
/// @nodoc
class __$FaultCategoryCopyWithImpl<$Res>
    implements _$FaultCategoryCopyWith<$Res> {
  __$FaultCategoryCopyWithImpl(this._self, this._then);

  final _FaultCategory _self;
  final $Res Function(_FaultCategory) _then;

/// Create a copy of FaultCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? blocksChair = null,}) {
  return _then(_FaultCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,blocksChair: null == blocksChair ? _self.blocksChair : blocksChair // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Session {

 int get id; String get name; String get startTime; String get endTime; int? get clinicId;@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType? get clinicType;
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionCopyWith<Session> get copyWith => _$SessionCopyWithImpl<Session>(this as Session, _$identity);

  /// Serializes this Session to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Session;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Session&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.clinicType, _this.clinicType) || other.clinicType == _this.clinicType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Session;
  return Object.hash(runtimeType,_this.id,_this.name,_this.startTime,_this.endTime,_this.clinicId,_this.clinicType);
}

@override
String toString() {
  final _this = this as Session;
  return 'Session(id: ${_this.id}, name: ${_this.name}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, clinicId: ${_this.clinicId}, clinicType: ${_this.clinicType})';
}


}

/// @nodoc
abstract mixin class $SessionCopyWith<$Res>  {
  factory $SessionCopyWith(Session value, $Res Function(Session) _then) = _$SessionCopyWithImpl;
@useResult
$Res call({
 int id, String name, String startTime, String endTime, int? clinicId,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType? clinicType
});




}
/// @nodoc
class _$SessionCopyWithImpl<$Res>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._self, this._then);

  final Session _self;
  final $Res Function(Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? startTime = null,Object? endTime = null,Object? clinicId = freezed,Object? clinicType = freezed,}) {
  return _then(Session(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,clinicId: freezed == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int?,clinicType: freezed == clinicType ? _self.clinicType : clinicType // ignore: cast_nullable_to_non_nullable
as ClinicType?,
  ));
}

}


/// Adds pattern-matching-related methods to [Session].
extension SessionPatterns on Session {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Session value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Session value)  $default,){
final _that = this;
switch (_that) {
case _Session():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Session value)?  $default,){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String startTime,  String endTime,  int? clinicId, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType? clinicType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.id,_that.name,_that.startTime,_that.endTime,_that.clinicId,_that.clinicType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String startTime,  String endTime,  int? clinicId, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType? clinicType)  $default,) {final _that = this;
switch (_that) {
case _Session():
return $default(_that.id,_that.name,_that.startTime,_that.endTime,_that.clinicId,_that.clinicType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String startTime,  String endTime,  int? clinicId, @JsonKey(unknownEnumValue: ClinicType.unknown)  ClinicType? clinicType)?  $default,) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.id,_that.name,_that.startTime,_that.endTime,_that.clinicId,_that.clinicType);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Session implements Session {
  const _Session({required this.id, required this.name, required this.startTime, required this.endTime, required this.clinicId, @JsonKey(unknownEnumValue: ClinicType.unknown) required this.clinicType});
  factory _Session.fromJson(Map<String, dynamic> json) => _$SessionFromJson(json);

@override final  int id;
@override final  String name;
@override final  String startTime;
@override final  String endTime;
@override final  int? clinicId;
@override@JsonKey(unknownEnumValue: ClinicType.unknown) final  ClinicType? clinicType;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionCopyWith<_Session> get copyWith => __$SessionCopyWithImpl<_Session>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Session&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.clinicType, clinicType) || other.clinicType == clinicType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,startTime,endTime,clinicId,clinicType);
}

@override
String toString() {
    return 'Session(id: $id, name: $name, startTime: $startTime, endTime: $endTime, clinicId: $clinicId, clinicType: $clinicType)';
}


}

/// @nodoc
abstract mixin class _$SessionCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$SessionCopyWith(_Session value, $Res Function(_Session) _then) = __$SessionCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String startTime, String endTime, int? clinicId,@JsonKey(unknownEnumValue: ClinicType.unknown) ClinicType? clinicType
});




}
/// @nodoc
class __$SessionCopyWithImpl<$Res>
    implements _$SessionCopyWith<$Res> {
  __$SessionCopyWithImpl(this._self, this._then);

  final _Session _self;
  final $Res Function(_Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? startTime = null,Object? endTime = null,Object? clinicId = freezed,Object? clinicType = freezed,}) {
  return _then(_Session(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,clinicId: freezed == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int?,clinicType: freezed == clinicType ? _self.clinicType : clinicType // ignore: cast_nullable_to_non_nullable
as ClinicType?,
  ));
}


}


/// @nodoc
mixin _$LookupSettings {

 int? get photoMaxMb; String? get roundMorningStart; String? get roundMorningEnd; String? get roundAfternoonStart; String? get roundAfternoonEnd;
/// Create a copy of LookupSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookupSettingsCopyWith<LookupSettings> get copyWith => _$LookupSettingsCopyWithImpl<LookupSettings>(this as LookupSettings, _$identity);

  /// Serializes this LookupSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LookupSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookupSettings&&(identical(other.photoMaxMb, _this.photoMaxMb) || other.photoMaxMb == _this.photoMaxMb)&&(identical(other.roundMorningStart, _this.roundMorningStart) || other.roundMorningStart == _this.roundMorningStart)&&(identical(other.roundMorningEnd, _this.roundMorningEnd) || other.roundMorningEnd == _this.roundMorningEnd)&&(identical(other.roundAfternoonStart, _this.roundAfternoonStart) || other.roundAfternoonStart == _this.roundAfternoonStart)&&(identical(other.roundAfternoonEnd, _this.roundAfternoonEnd) || other.roundAfternoonEnd == _this.roundAfternoonEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LookupSettings;
  return Object.hash(runtimeType,_this.photoMaxMb,_this.roundMorningStart,_this.roundMorningEnd,_this.roundAfternoonStart,_this.roundAfternoonEnd);
}

@override
String toString() {
  final _this = this as LookupSettings;
  return 'LookupSettings(photoMaxMb: ${_this.photoMaxMb}, roundMorningStart: ${_this.roundMorningStart}, roundMorningEnd: ${_this.roundMorningEnd}, roundAfternoonStart: ${_this.roundAfternoonStart}, roundAfternoonEnd: ${_this.roundAfternoonEnd})';
}


}

/// @nodoc
abstract mixin class $LookupSettingsCopyWith<$Res>  {
  factory $LookupSettingsCopyWith(LookupSettings value, $Res Function(LookupSettings) _then) = _$LookupSettingsCopyWithImpl;
@useResult
$Res call({
 int? photoMaxMb, String? roundMorningStart, String? roundMorningEnd, String? roundAfternoonStart, String? roundAfternoonEnd
});




}
/// @nodoc
class _$LookupSettingsCopyWithImpl<$Res>
    implements $LookupSettingsCopyWith<$Res> {
  _$LookupSettingsCopyWithImpl(this._self, this._then);

  final LookupSettings _self;
  final $Res Function(LookupSettings) _then;

/// Create a copy of LookupSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photoMaxMb = freezed,Object? roundMorningStart = freezed,Object? roundMorningEnd = freezed,Object? roundAfternoonStart = freezed,Object? roundAfternoonEnd = freezed,}) {
  return _then(LookupSettings(
photoMaxMb: freezed == photoMaxMb ? _self.photoMaxMb : photoMaxMb // ignore: cast_nullable_to_non_nullable
as int?,roundMorningStart: freezed == roundMorningStart ? _self.roundMorningStart : roundMorningStart // ignore: cast_nullable_to_non_nullable
as String?,roundMorningEnd: freezed == roundMorningEnd ? _self.roundMorningEnd : roundMorningEnd // ignore: cast_nullable_to_non_nullable
as String?,roundAfternoonStart: freezed == roundAfternoonStart ? _self.roundAfternoonStart : roundAfternoonStart // ignore: cast_nullable_to_non_nullable
as String?,roundAfternoonEnd: freezed == roundAfternoonEnd ? _self.roundAfternoonEnd : roundAfternoonEnd // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LookupSettings].
extension LookupSettingsPatterns on LookupSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookupSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookupSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookupSettings value)  $default,){
final _that = this;
switch (_that) {
case _LookupSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookupSettings value)?  $default,){
final _that = this;
switch (_that) {
case _LookupSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? photoMaxMb,  String? roundMorningStart,  String? roundMorningEnd,  String? roundAfternoonStart,  String? roundAfternoonEnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookupSettings() when $default != null:
return $default(_that.photoMaxMb,_that.roundMorningStart,_that.roundMorningEnd,_that.roundAfternoonStart,_that.roundAfternoonEnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? photoMaxMb,  String? roundMorningStart,  String? roundMorningEnd,  String? roundAfternoonStart,  String? roundAfternoonEnd)  $default,) {final _that = this;
switch (_that) {
case _LookupSettings():
return $default(_that.photoMaxMb,_that.roundMorningStart,_that.roundMorningEnd,_that.roundAfternoonStart,_that.roundAfternoonEnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? photoMaxMb,  String? roundMorningStart,  String? roundMorningEnd,  String? roundAfternoonStart,  String? roundAfternoonEnd)?  $default,) {final _that = this;
switch (_that) {
case _LookupSettings() when $default != null:
return $default(_that.photoMaxMb,_that.roundMorningStart,_that.roundMorningEnd,_that.roundAfternoonStart,_that.roundAfternoonEnd);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _LookupSettings implements LookupSettings {
  const _LookupSettings({required this.photoMaxMb, required this.roundMorningStart, required this.roundMorningEnd, required this.roundAfternoonStart, required this.roundAfternoonEnd});
  factory _LookupSettings.fromJson(Map<String, dynamic> json) => _$LookupSettingsFromJson(json);

@override final  int? photoMaxMb;
@override final  String? roundMorningStart;
@override final  String? roundMorningEnd;
@override final  String? roundAfternoonStart;
@override final  String? roundAfternoonEnd;

/// Create a copy of LookupSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookupSettingsCopyWith<_LookupSettings> get copyWith => __$LookupSettingsCopyWithImpl<_LookupSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LookupSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookupSettings&&(identical(other.photoMaxMb, photoMaxMb) || other.photoMaxMb == photoMaxMb)&&(identical(other.roundMorningStart, roundMorningStart) || other.roundMorningStart == roundMorningStart)&&(identical(other.roundMorningEnd, roundMorningEnd) || other.roundMorningEnd == roundMorningEnd)&&(identical(other.roundAfternoonStart, roundAfternoonStart) || other.roundAfternoonStart == roundAfternoonStart)&&(identical(other.roundAfternoonEnd, roundAfternoonEnd) || other.roundAfternoonEnd == roundAfternoonEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,photoMaxMb,roundMorningStart,roundMorningEnd,roundAfternoonStart,roundAfternoonEnd);
}

@override
String toString() {
    return 'LookupSettings(photoMaxMb: $photoMaxMb, roundMorningStart: $roundMorningStart, roundMorningEnd: $roundMorningEnd, roundAfternoonStart: $roundAfternoonStart, roundAfternoonEnd: $roundAfternoonEnd)';
}


}

/// @nodoc
abstract mixin class _$LookupSettingsCopyWith<$Res> implements $LookupSettingsCopyWith<$Res> {
  factory _$LookupSettingsCopyWith(_LookupSettings value, $Res Function(_LookupSettings) _then) = __$LookupSettingsCopyWithImpl;
@override @useResult
$Res call({
 int? photoMaxMb, String? roundMorningStart, String? roundMorningEnd, String? roundAfternoonStart, String? roundAfternoonEnd
});




}
/// @nodoc
class __$LookupSettingsCopyWithImpl<$Res>
    implements _$LookupSettingsCopyWith<$Res> {
  __$LookupSettingsCopyWithImpl(this._self, this._then);

  final _LookupSettings _self;
  final $Res Function(_LookupSettings) _then;

/// Create a copy of LookupSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photoMaxMb = freezed,Object? roundMorningStart = freezed,Object? roundMorningEnd = freezed,Object? roundAfternoonStart = freezed,Object? roundAfternoonEnd = freezed,}) {
  return _then(_LookupSettings(
photoMaxMb: freezed == photoMaxMb ? _self.photoMaxMb : photoMaxMb // ignore: cast_nullable_to_non_nullable
as int?,roundMorningStart: freezed == roundMorningStart ? _self.roundMorningStart : roundMorningStart // ignore: cast_nullable_to_non_nullable
as String?,roundMorningEnd: freezed == roundMorningEnd ? _self.roundMorningEnd : roundMorningEnd // ignore: cast_nullable_to_non_nullable
as String?,roundAfternoonStart: freezed == roundAfternoonStart ? _self.roundAfternoonStart : roundAfternoonStart // ignore: cast_nullable_to_non_nullable
as String?,roundAfternoonEnd: freezed == roundAfternoonEnd ? _self.roundAfternoonEnd : roundAfternoonEnd // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
