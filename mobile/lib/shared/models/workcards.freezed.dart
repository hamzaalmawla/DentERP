// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workcards.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkCardListItem {

 WorkCard get card; WorkCardProgress get progress;
/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCardListItemCopyWith<WorkCardListItem> get copyWith => _$WorkCardListItemCopyWithImpl<WorkCardListItem>(this as WorkCardListItem, _$identity);

  /// Serializes this WorkCardListItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkCardListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkCardListItem&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.progress, _this.progress) || other.progress == _this.progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkCardListItem;
  return Object.hash(runtimeType,_this.card,_this.progress);
}

@override
String toString() {
  final _this = this as WorkCardListItem;
  return 'WorkCardListItem(card: ${_this.card}, progress: ${_this.progress})';
}


}

/// @nodoc
abstract mixin class $WorkCardListItemCopyWith<$Res>  {
  factory $WorkCardListItemCopyWith(WorkCardListItem value, $Res Function(WorkCardListItem) _then) = _$WorkCardListItemCopyWithImpl;
@useResult
$Res call({
 WorkCard card, WorkCardProgress progress
});


$WorkCardCopyWith<$Res> get card;$WorkCardProgressCopyWith<$Res> get progress;

}
/// @nodoc
class _$WorkCardListItemCopyWithImpl<$Res>
    implements $WorkCardListItemCopyWith<$Res> {
  _$WorkCardListItemCopyWithImpl(this._self, this._then);

  final WorkCardListItem _self;
  final $Res Function(WorkCardListItem) _then;

/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? progress = null,}) {
  return _then(WorkCardListItem(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WorkCard,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as WorkCardProgress,
  ));
}
/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardCopyWith<$Res> get card {
  
  return $WorkCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardProgressCopyWith<$Res> get progress {
  
  return $WorkCardProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkCardListItem].
extension WorkCardListItemPatterns on WorkCardListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkCardListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkCardListItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkCardListItem value)  $default,){
final _that = this;
switch (_that) {
case _WorkCardListItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkCardListItem value)?  $default,){
final _that = this;
switch (_that) {
case _WorkCardListItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorkCard card,  WorkCardProgress progress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkCardListItem() when $default != null:
return $default(_that.card,_that.progress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorkCard card,  WorkCardProgress progress)  $default,) {final _that = this;
switch (_that) {
case _WorkCardListItem():
return $default(_that.card,_that.progress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorkCard card,  WorkCardProgress progress)?  $default,) {final _that = this;
switch (_that) {
case _WorkCardListItem() when $default != null:
return $default(_that.card,_that.progress);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _WorkCardListItem implements WorkCardListItem {
  const _WorkCardListItem({required this.card, required this.progress});
  factory _WorkCardListItem.fromJson(Map<String, dynamic> json) => _$WorkCardListItemFromJson(json);

@override final  WorkCard card;
@override final  WorkCardProgress progress;

/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCardListItemCopyWith<_WorkCardListItem> get copyWith => __$WorkCardListItemCopyWithImpl<_WorkCardListItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkCardListItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkCardListItem&&(identical(other.card, card) || other.card == card)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,card,progress);
}

@override
String toString() {
    return 'WorkCardListItem(card: $card, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$WorkCardListItemCopyWith<$Res> implements $WorkCardListItemCopyWith<$Res> {
  factory _$WorkCardListItemCopyWith(_WorkCardListItem value, $Res Function(_WorkCardListItem) _then) = __$WorkCardListItemCopyWithImpl;
@override @useResult
$Res call({
 WorkCard card, WorkCardProgress progress
});


@override $WorkCardCopyWith<$Res> get card;@override $WorkCardProgressCopyWith<$Res> get progress;

}
/// @nodoc
class __$WorkCardListItemCopyWithImpl<$Res>
    implements _$WorkCardListItemCopyWith<$Res> {
  __$WorkCardListItemCopyWithImpl(this._self, this._then);

  final _WorkCardListItem _self;
  final $Res Function(_WorkCardListItem) _then;

/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? progress = null,}) {
  return _then(_WorkCardListItem(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WorkCard,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as WorkCardProgress,
  ));
}

/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardCopyWith<$Res> get card {
  
  return $WorkCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of WorkCardListItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardProgressCopyWith<$Res> get progress {
  
  return $WorkCardProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}


/// @nodoc
mixin _$WorkCardDetail {

 WorkCard get card; WorkCardProgress get progress; List<CaseDetail> get cases;
/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCardDetailCopyWith<WorkCardDetail> get copyWith => _$WorkCardDetailCopyWithImpl<WorkCardDetail>(this as WorkCardDetail, _$identity);

  /// Serializes this WorkCardDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkCardDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkCardDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&const DeepCollectionEquality().equals(other.cases, _this.cases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkCardDetail;
  return Object.hash(runtimeType,_this.card,_this.progress,const DeepCollectionEquality().hash(_this.cases));
}

@override
String toString() {
  final _this = this as WorkCardDetail;
  return 'WorkCardDetail(card: ${_this.card}, progress: ${_this.progress}, cases: ${_this.cases})';
}


}

/// @nodoc
abstract mixin class $WorkCardDetailCopyWith<$Res>  {
  factory $WorkCardDetailCopyWith(WorkCardDetail value, $Res Function(WorkCardDetail) _then) = _$WorkCardDetailCopyWithImpl;
@useResult
$Res call({
 WorkCard card, WorkCardProgress progress, List<CaseDetail> cases
});


$WorkCardCopyWith<$Res> get card;$WorkCardProgressCopyWith<$Res> get progress;

}
/// @nodoc
class _$WorkCardDetailCopyWithImpl<$Res>
    implements $WorkCardDetailCopyWith<$Res> {
  _$WorkCardDetailCopyWithImpl(this._self, this._then);

  final WorkCardDetail _self;
  final $Res Function(WorkCardDetail) _then;

/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? progress = null,Object? cases = null,}) {
  return _then(WorkCardDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WorkCard,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as WorkCardProgress,cases: null == cases ? _self.cases : cases // ignore: cast_nullable_to_non_nullable
as List<CaseDetail>,
  ));
}
/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardCopyWith<$Res> get card {
  
  return $WorkCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardProgressCopyWith<$Res> get progress {
  
  return $WorkCardProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkCardDetail].
extension WorkCardDetailPatterns on WorkCardDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkCardDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkCardDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkCardDetail value)  $default,){
final _that = this;
switch (_that) {
case _WorkCardDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkCardDetail value)?  $default,){
final _that = this;
switch (_that) {
case _WorkCardDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WorkCard card,  WorkCardProgress progress,  List<CaseDetail> cases)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkCardDetail() when $default != null:
return $default(_that.card,_that.progress,_that.cases);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WorkCard card,  WorkCardProgress progress,  List<CaseDetail> cases)  $default,) {final _that = this;
switch (_that) {
case _WorkCardDetail():
return $default(_that.card,_that.progress,_that.cases);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WorkCard card,  WorkCardProgress progress,  List<CaseDetail> cases)?  $default,) {final _that = this;
switch (_that) {
case _WorkCardDetail() when $default != null:
return $default(_that.card,_that.progress,_that.cases);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _WorkCardDetail implements WorkCardDetail {
  const _WorkCardDetail({required this.card, required this.progress, required  List<CaseDetail> cases}): _cases = cases;
  factory _WorkCardDetail.fromJson(Map<String, dynamic> json) => _$WorkCardDetailFromJson(json);

@override final  WorkCard card;
@override final  WorkCardProgress progress;
 final  List<CaseDetail> _cases;
@override List<CaseDetail> get cases {
  if (_cases is EqualUnmodifiableListView) return _cases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cases);
}


/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCardDetailCopyWith<_WorkCardDetail> get copyWith => __$WorkCardDetailCopyWithImpl<_WorkCardDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkCardDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkCardDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.progress, progress) || other.progress == progress)&&const DeepCollectionEquality().equals(other.cases, _cases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,card,progress,const DeepCollectionEquality().hash(_cases));
}

@override
String toString() {
    return 'WorkCardDetail(card: $card, progress: $progress, cases: $cases)';
}


}

/// @nodoc
abstract mixin class _$WorkCardDetailCopyWith<$Res> implements $WorkCardDetailCopyWith<$Res> {
  factory _$WorkCardDetailCopyWith(_WorkCardDetail value, $Res Function(_WorkCardDetail) _then) = __$WorkCardDetailCopyWithImpl;
@override @useResult
$Res call({
 WorkCard card, WorkCardProgress progress, List<CaseDetail> cases
});


@override $WorkCardCopyWith<$Res> get card;@override $WorkCardProgressCopyWith<$Res> get progress;

}
/// @nodoc
class __$WorkCardDetailCopyWithImpl<$Res>
    implements _$WorkCardDetailCopyWith<$Res> {
  __$WorkCardDetailCopyWithImpl(this._self, this._then);

  final _WorkCardDetail _self;
  final $Res Function(_WorkCardDetail) _then;

/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? progress = null,Object? cases = null,}) {
  return _then(_WorkCardDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WorkCard,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as WorkCardProgress,cases: null == cases ? _self._cases : cases // ignore: cast_nullable_to_non_nullable
as List<CaseDetail>,
  ));
}

/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardCopyWith<$Res> get card {
  
  return $WorkCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}/// Create a copy of WorkCardDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WorkCardProgressCopyWith<$Res> get progress {
  
  return $WorkCardProgressCopyWith<$Res>(_self.progress, (value) {
    return _then(_self.copyWith(progress: value));
  });
}
}


/// @nodoc
mixin _$WorkCard {

 int get id; int get enrollmentId; int get studentId; int get courseId; int? get termId; String get cardNo; String get courseNameAr; String get courseNameEn; String get termName;
/// Create a copy of WorkCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCardCopyWith<WorkCard> get copyWith => _$WorkCardCopyWithImpl<WorkCard>(this as WorkCard, _$identity);

  /// Serializes this WorkCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.enrollmentId, _this.enrollmentId) || other.enrollmentId == _this.enrollmentId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.termId, _this.termId) || other.termId == _this.termId)&&(identical(other.cardNo, _this.cardNo) || other.cardNo == _this.cardNo)&&(identical(other.courseNameAr, _this.courseNameAr) || other.courseNameAr == _this.courseNameAr)&&(identical(other.courseNameEn, _this.courseNameEn) || other.courseNameEn == _this.courseNameEn)&&(identical(other.termName, _this.termName) || other.termName == _this.termName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkCard;
  return Object.hash(runtimeType,_this.id,_this.enrollmentId,_this.studentId,_this.courseId,_this.termId,_this.cardNo,_this.courseNameAr,_this.courseNameEn,_this.termName);
}

@override
String toString() {
  final _this = this as WorkCard;
  return 'WorkCard(id: ${_this.id}, enrollmentId: ${_this.enrollmentId}, studentId: ${_this.studentId}, courseId: ${_this.courseId}, termId: ${_this.termId}, cardNo: ${_this.cardNo}, courseNameAr: ${_this.courseNameAr}, courseNameEn: ${_this.courseNameEn}, termName: ${_this.termName})';
}


}

/// @nodoc
abstract mixin class $WorkCardCopyWith<$Res>  {
  factory $WorkCardCopyWith(WorkCard value, $Res Function(WorkCard) _then) = _$WorkCardCopyWithImpl;
@useResult
$Res call({
 int id, int enrollmentId, int studentId, int courseId, int? termId, String cardNo, String courseNameAr, String courseNameEn, String termName
});




}
/// @nodoc
class _$WorkCardCopyWithImpl<$Res>
    implements $WorkCardCopyWith<$Res> {
  _$WorkCardCopyWithImpl(this._self, this._then);

  final WorkCard _self;
  final $Res Function(WorkCard) _then;

/// Create a copy of WorkCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? enrollmentId = null,Object? studentId = null,Object? courseId = null,Object? termId = freezed,Object? cardNo = null,Object? courseNameAr = null,Object? courseNameEn = null,Object? termName = null,}) {
  return _then(WorkCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,enrollmentId: null == enrollmentId ? _self.enrollmentId : enrollmentId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,termId: freezed == termId ? _self.termId : termId // ignore: cast_nullable_to_non_nullable
as int?,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as String,courseNameAr: null == courseNameAr ? _self.courseNameAr : courseNameAr // ignore: cast_nullable_to_non_nullable
as String,courseNameEn: null == courseNameEn ? _self.courseNameEn : courseNameEn // ignore: cast_nullable_to_non_nullable
as String,termName: null == termName ? _self.termName : termName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkCard].
extension WorkCardPatterns on WorkCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkCard value)  $default,){
final _that = this;
switch (_that) {
case _WorkCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkCard value)?  $default,){
final _that = this;
switch (_that) {
case _WorkCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int enrollmentId,  int studentId,  int courseId,  int? termId,  String cardNo,  String courseNameAr,  String courseNameEn,  String termName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkCard() when $default != null:
return $default(_that.id,_that.enrollmentId,_that.studentId,_that.courseId,_that.termId,_that.cardNo,_that.courseNameAr,_that.courseNameEn,_that.termName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int enrollmentId,  int studentId,  int courseId,  int? termId,  String cardNo,  String courseNameAr,  String courseNameEn,  String termName)  $default,) {final _that = this;
switch (_that) {
case _WorkCard():
return $default(_that.id,_that.enrollmentId,_that.studentId,_that.courseId,_that.termId,_that.cardNo,_that.courseNameAr,_that.courseNameEn,_that.termName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int enrollmentId,  int studentId,  int courseId,  int? termId,  String cardNo,  String courseNameAr,  String courseNameEn,  String termName)?  $default,) {final _that = this;
switch (_that) {
case _WorkCard() when $default != null:
return $default(_that.id,_that.enrollmentId,_that.studentId,_that.courseId,_that.termId,_that.cardNo,_that.courseNameAr,_that.courseNameEn,_that.termName);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _WorkCard implements WorkCard {
  const _WorkCard({required this.id, required this.enrollmentId, required this.studentId, required this.courseId, required this.termId, required this.cardNo, required this.courseNameAr, required this.courseNameEn, required this.termName});
  factory _WorkCard.fromJson(Map<String, dynamic> json) => _$WorkCardFromJson(json);

@override final  int id;
@override final  int enrollmentId;
@override final  int studentId;
@override final  int courseId;
@override final  int? termId;
@override final  String cardNo;
@override final  String courseNameAr;
@override final  String courseNameEn;
@override final  String termName;

/// Create a copy of WorkCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCardCopyWith<_WorkCard> get copyWith => __$WorkCardCopyWithImpl<_WorkCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkCard&&(identical(other.id, id) || other.id == id)&&(identical(other.enrollmentId, enrollmentId) || other.enrollmentId == enrollmentId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.termId, termId) || other.termId == termId)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.courseNameAr, courseNameAr) || other.courseNameAr == courseNameAr)&&(identical(other.courseNameEn, courseNameEn) || other.courseNameEn == courseNameEn)&&(identical(other.termName, termName) || other.termName == termName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,enrollmentId,studentId,courseId,termId,cardNo,courseNameAr,courseNameEn,termName);
}

@override
String toString() {
    return 'WorkCard(id: $id, enrollmentId: $enrollmentId, studentId: $studentId, courseId: $courseId, termId: $termId, cardNo: $cardNo, courseNameAr: $courseNameAr, courseNameEn: $courseNameEn, termName: $termName)';
}


}

/// @nodoc
abstract mixin class _$WorkCardCopyWith<$Res> implements $WorkCardCopyWith<$Res> {
  factory _$WorkCardCopyWith(_WorkCard value, $Res Function(_WorkCard) _then) = __$WorkCardCopyWithImpl;
@override @useResult
$Res call({
 int id, int enrollmentId, int studentId, int courseId, int? termId, String cardNo, String courseNameAr, String courseNameEn, String termName
});




}
/// @nodoc
class __$WorkCardCopyWithImpl<$Res>
    implements _$WorkCardCopyWith<$Res> {
  __$WorkCardCopyWithImpl(this._self, this._then);

  final _WorkCard _self;
  final $Res Function(_WorkCard) _then;

/// Create a copy of WorkCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? enrollmentId = null,Object? studentId = null,Object? courseId = null,Object? termId = freezed,Object? cardNo = null,Object? courseNameAr = null,Object? courseNameEn = null,Object? termName = null,}) {
  return _then(_WorkCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,enrollmentId: null == enrollmentId ? _self.enrollmentId : enrollmentId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,courseId: null == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int,termId: freezed == termId ? _self.termId : termId // ignore: cast_nullable_to_non_nullable
as int?,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as String,courseNameAr: null == courseNameAr ? _self.courseNameAr : courseNameAr // ignore: cast_nullable_to_non_nullable
as String,courseNameEn: null == courseNameEn ? _self.courseNameEn : courseNameEn // ignore: cast_nullable_to_non_nullable
as String,termName: null == termName ? _self.termName : termName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WorkCardProgress {

 List<Progress> get items; int get completed;@JsonKey(name: 'required') int get requiredCount;
/// Create a copy of WorkCardProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCardProgressCopyWith<WorkCardProgress> get copyWith => _$WorkCardProgressCopyWithImpl<WorkCardProgress>(this as WorkCardProgress, _$identity);

  /// Serializes this WorkCardProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkCardProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkCardProgress&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.requiredCount, _this.requiredCount) || other.requiredCount == _this.requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkCardProgress;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.completed,_this.requiredCount);
}

@override
String toString() {
  final _this = this as WorkCardProgress;
  return 'WorkCardProgress(items: ${_this.items}, completed: ${_this.completed}, requiredCount: ${_this.requiredCount})';
}


}

/// @nodoc
abstract mixin class $WorkCardProgressCopyWith<$Res>  {
  factory $WorkCardProgressCopyWith(WorkCardProgress value, $Res Function(WorkCardProgress) _then) = _$WorkCardProgressCopyWithImpl;
@useResult
$Res call({
 List<Progress> items, int completed,@JsonKey(name: 'required') int requiredCount
});




}
/// @nodoc
class _$WorkCardProgressCopyWithImpl<$Res>
    implements $WorkCardProgressCopyWith<$Res> {
  _$WorkCardProgressCopyWithImpl(this._self, this._then);

  final WorkCardProgress _self;
  final $Res Function(WorkCardProgress) _then;

/// Create a copy of WorkCardProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? completed = null,Object? requiredCount = null,}) {
  return _then(WorkCardProgress(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Progress>,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkCardProgress].
extension WorkCardProgressPatterns on WorkCardProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkCardProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkCardProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkCardProgress value)  $default,){
final _that = this;
switch (_that) {
case _WorkCardProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkCardProgress value)?  $default,){
final _that = this;
switch (_that) {
case _WorkCardProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Progress> items,  int completed, @JsonKey(name: 'required')  int requiredCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkCardProgress() when $default != null:
return $default(_that.items,_that.completed,_that.requiredCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Progress> items,  int completed, @JsonKey(name: 'required')  int requiredCount)  $default,) {final _that = this;
switch (_that) {
case _WorkCardProgress():
return $default(_that.items,_that.completed,_that.requiredCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Progress> items,  int completed, @JsonKey(name: 'required')  int requiredCount)?  $default,) {final _that = this;
switch (_that) {
case _WorkCardProgress() when $default != null:
return $default(_that.items,_that.completed,_that.requiredCount);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _WorkCardProgress implements WorkCardProgress {
  const _WorkCardProgress({required  List<Progress> items, required this.completed, @JsonKey(name: 'required') required this.requiredCount}): _items = items;
  factory _WorkCardProgress.fromJson(Map<String, dynamic> json) => _$WorkCardProgressFromJson(json);

 final  List<Progress> _items;
@override List<Progress> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int completed;
@override@JsonKey(name: 'required') final  int requiredCount;

/// Create a copy of WorkCardProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCardProgressCopyWith<_WorkCardProgress> get copyWith => __$WorkCardProgressCopyWithImpl<_WorkCardProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkCardProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkCardProgress&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.requiredCount, requiredCount) || other.requiredCount == requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),completed,requiredCount);
}

@override
String toString() {
    return 'WorkCardProgress(items: $items, completed: $completed, requiredCount: $requiredCount)';
}


}

/// @nodoc
abstract mixin class _$WorkCardProgressCopyWith<$Res> implements $WorkCardProgressCopyWith<$Res> {
  factory _$WorkCardProgressCopyWith(_WorkCardProgress value, $Res Function(_WorkCardProgress) _then) = __$WorkCardProgressCopyWithImpl;
@override @useResult
$Res call({
 List<Progress> items, int completed,@JsonKey(name: 'required') int requiredCount
});




}
/// @nodoc
class __$WorkCardProgressCopyWithImpl<$Res>
    implements _$WorkCardProgressCopyWith<$Res> {
  __$WorkCardProgressCopyWithImpl(this._self, this._then);

  final _WorkCardProgress _self;
  final $Res Function(_WorkCardProgress) _then;

/// Create a copy of WorkCardProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? completed = null,Object? requiredCount = null,}) {
  return _then(_WorkCardProgress(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Progress>,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Progress {

 int get caseTypeId; int get completed;@JsonKey(name: 'required') int get requiredCount;
/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressCopyWith<Progress> get copyWith => _$ProgressCopyWithImpl<Progress>(this as Progress, _$identity);

  /// Serializes this Progress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Progress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Progress&&(identical(other.caseTypeId, _this.caseTypeId) || other.caseTypeId == _this.caseTypeId)&&(identical(other.completed, _this.completed) || other.completed == _this.completed)&&(identical(other.requiredCount, _this.requiredCount) || other.requiredCount == _this.requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Progress;
  return Object.hash(runtimeType,_this.caseTypeId,_this.completed,_this.requiredCount);
}

@override
String toString() {
  final _this = this as Progress;
  return 'Progress(caseTypeId: ${_this.caseTypeId}, completed: ${_this.completed}, requiredCount: ${_this.requiredCount})';
}


}

/// @nodoc
abstract mixin class $ProgressCopyWith<$Res>  {
  factory $ProgressCopyWith(Progress value, $Res Function(Progress) _then) = _$ProgressCopyWithImpl;
@useResult
$Res call({
 int caseTypeId, int completed,@JsonKey(name: 'required') int requiredCount
});




}
/// @nodoc
class _$ProgressCopyWithImpl<$Res>
    implements $ProgressCopyWith<$Res> {
  _$ProgressCopyWithImpl(this._self, this._then);

  final Progress _self;
  final $Res Function(Progress) _then;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? caseTypeId = null,Object? completed = null,Object? requiredCount = null,}) {
  return _then(Progress(
caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Progress].
extension ProgressPatterns on Progress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Progress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Progress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Progress value)  $default,){
final _that = this;
switch (_that) {
case _Progress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Progress value)?  $default,){
final _that = this;
switch (_that) {
case _Progress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int caseTypeId,  int completed, @JsonKey(name: 'required')  int requiredCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Progress() when $default != null:
return $default(_that.caseTypeId,_that.completed,_that.requiredCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int caseTypeId,  int completed, @JsonKey(name: 'required')  int requiredCount)  $default,) {final _that = this;
switch (_that) {
case _Progress():
return $default(_that.caseTypeId,_that.completed,_that.requiredCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int caseTypeId,  int completed, @JsonKey(name: 'required')  int requiredCount)?  $default,) {final _that = this;
switch (_that) {
case _Progress() when $default != null:
return $default(_that.caseTypeId,_that.completed,_that.requiredCount);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Progress implements Progress {
  const _Progress({required this.caseTypeId, required this.completed, @JsonKey(name: 'required') required this.requiredCount});
  factory _Progress.fromJson(Map<String, dynamic> json) => _$ProgressFromJson(json);

@override final  int caseTypeId;
@override final  int completed;
@override@JsonKey(name: 'required') final  int requiredCount;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressCopyWith<_Progress> get copyWith => __$ProgressCopyWithImpl<_Progress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Progress&&(identical(other.caseTypeId, caseTypeId) || other.caseTypeId == caseTypeId)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.requiredCount, requiredCount) || other.requiredCount == requiredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,caseTypeId,completed,requiredCount);
}

@override
String toString() {
    return 'Progress(caseTypeId: $caseTypeId, completed: $completed, requiredCount: $requiredCount)';
}


}

/// @nodoc
abstract mixin class _$ProgressCopyWith<$Res> implements $ProgressCopyWith<$Res> {
  factory _$ProgressCopyWith(_Progress value, $Res Function(_Progress) _then) = __$ProgressCopyWithImpl;
@override @useResult
$Res call({
 int caseTypeId, int completed,@JsonKey(name: 'required') int requiredCount
});




}
/// @nodoc
class __$ProgressCopyWithImpl<$Res>
    implements _$ProgressCopyWith<$Res> {
  __$ProgressCopyWithImpl(this._self, this._then);

  final _Progress _self;
  final $Res Function(_Progress) _then;

/// Create a copy of Progress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? caseTypeId = null,Object? completed = null,Object? requiredCount = null,}) {
  return _then(_Progress(
caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CaseDetail {

@JsonKey(name: 'case') Case get caseRecord; List<CaseStep> get steps; bool get readyToComplete;
/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaseDetailCopyWith<CaseDetail> get copyWith => _$CaseDetailCopyWithImpl<CaseDetail>(this as CaseDetail, _$identity);

  /// Serializes this CaseDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CaseDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaseDetail&&(identical(other.caseRecord, _this.caseRecord) || other.caseRecord == _this.caseRecord)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&(identical(other.readyToComplete, _this.readyToComplete) || other.readyToComplete == _this.readyToComplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CaseDetail;
  return Object.hash(runtimeType,_this.caseRecord,const DeepCollectionEquality().hash(_this.steps),_this.readyToComplete);
}

@override
String toString() {
  final _this = this as CaseDetail;
  return 'CaseDetail(caseRecord: ${_this.caseRecord}, steps: ${_this.steps}, readyToComplete: ${_this.readyToComplete})';
}


}

/// @nodoc
abstract mixin class $CaseDetailCopyWith<$Res>  {
  factory $CaseDetailCopyWith(CaseDetail value, $Res Function(CaseDetail) _then) = _$CaseDetailCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'case') Case caseRecord, List<CaseStep> steps, bool readyToComplete
});


$CaseCopyWith<$Res> get caseRecord;

}
/// @nodoc
class _$CaseDetailCopyWithImpl<$Res>
    implements $CaseDetailCopyWith<$Res> {
  _$CaseDetailCopyWithImpl(this._self, this._then);

  final CaseDetail _self;
  final $Res Function(CaseDetail) _then;

/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? caseRecord = null,Object? steps = null,Object? readyToComplete = null,}) {
  return _then(CaseDetail(
caseRecord: null == caseRecord ? _self.caseRecord : caseRecord // ignore: cast_nullable_to_non_nullable
as Case,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<CaseStep>,readyToComplete: null == readyToComplete ? _self.readyToComplete : readyToComplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CaseCopyWith<$Res> get caseRecord {
  
  return $CaseCopyWith<$Res>(_self.caseRecord, (value) {
    return _then(_self.copyWith(caseRecord: value));
  });
}
}


/// Adds pattern-matching-related methods to [CaseDetail].
extension CaseDetailPatterns on CaseDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaseDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaseDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaseDetail value)  $default,){
final _that = this;
switch (_that) {
case _CaseDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaseDetail value)?  $default,){
final _that = this;
switch (_that) {
case _CaseDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'case')  Case caseRecord,  List<CaseStep> steps,  bool readyToComplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaseDetail() when $default != null:
return $default(_that.caseRecord,_that.steps,_that.readyToComplete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'case')  Case caseRecord,  List<CaseStep> steps,  bool readyToComplete)  $default,) {final _that = this;
switch (_that) {
case _CaseDetail():
return $default(_that.caseRecord,_that.steps,_that.readyToComplete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'case')  Case caseRecord,  List<CaseStep> steps,  bool readyToComplete)?  $default,) {final _that = this;
switch (_that) {
case _CaseDetail() when $default != null:
return $default(_that.caseRecord,_that.steps,_that.readyToComplete);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _CaseDetail implements CaseDetail {
  const _CaseDetail({@JsonKey(name: 'case') required this.caseRecord, required  List<CaseStep> steps, required this.readyToComplete}): _steps = steps;
  factory _CaseDetail.fromJson(Map<String, dynamic> json) => _$CaseDetailFromJson(json);

@override@JsonKey(name: 'case') final  Case caseRecord;
 final  List<CaseStep> _steps;
@override List<CaseStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

@override final  bool readyToComplete;

/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaseDetailCopyWith<_CaseDetail> get copyWith => __$CaseDetailCopyWithImpl<_CaseDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaseDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaseDetail&&(identical(other.caseRecord, caseRecord) || other.caseRecord == caseRecord)&&const DeepCollectionEquality().equals(other.steps, _steps)&&(identical(other.readyToComplete, readyToComplete) || other.readyToComplete == readyToComplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,caseRecord,const DeepCollectionEquality().hash(_steps),readyToComplete);
}

@override
String toString() {
    return 'CaseDetail(caseRecord: $caseRecord, steps: $steps, readyToComplete: $readyToComplete)';
}


}

/// @nodoc
abstract mixin class _$CaseDetailCopyWith<$Res> implements $CaseDetailCopyWith<$Res> {
  factory _$CaseDetailCopyWith(_CaseDetail value, $Res Function(_CaseDetail) _then) = __$CaseDetailCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'case') Case caseRecord, List<CaseStep> steps, bool readyToComplete
});


@override $CaseCopyWith<$Res> get caseRecord;

}
/// @nodoc
class __$CaseDetailCopyWithImpl<$Res>
    implements _$CaseDetailCopyWith<$Res> {
  __$CaseDetailCopyWithImpl(this._self, this._then);

  final _CaseDetail _self;
  final $Res Function(_CaseDetail) _then;

/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? caseRecord = null,Object? steps = null,Object? readyToComplete = null,}) {
  return _then(_CaseDetail(
caseRecord: null == caseRecord ? _self.caseRecord : caseRecord // ignore: cast_nullable_to_non_nullable
as Case,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<CaseStep>,readyToComplete: null == readyToComplete ? _self.readyToComplete : readyToComplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of CaseDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CaseCopyWith<$Res> get caseRecord {
  
  return $CaseCopyWith<$Res>(_self.caseRecord, (value) {
    return _then(_self.copyWith(caseRecord: value));
  });
}
}


/// @nodoc
mixin _$Case {

 int get id; int get workCardId; int get studentId; int? get courseId; int get patientId; int get caseTypeId; int get clinicId; int? get tooth; int? get referralId; int get exerciseNo;@JsonKey(unknownEnumValue: CaseStatus.unknown) CaseStatus get status; int? get completedById; DateTime? get completedAt; DateTime? get createdAt;
/// Create a copy of Case
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaseCopyWith<Case> get copyWith => _$CaseCopyWithImpl<Case>(this as Case, _$identity);

  /// Serializes this Case to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Case;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Case&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.workCardId, _this.workCardId) || other.workCardId == _this.workCardId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.courseId, _this.courseId) || other.courseId == _this.courseId)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.caseTypeId, _this.caseTypeId) || other.caseTypeId == _this.caseTypeId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.tooth, _this.tooth) || other.tooth == _this.tooth)&&(identical(other.referralId, _this.referralId) || other.referralId == _this.referralId)&&(identical(other.exerciseNo, _this.exerciseNo) || other.exerciseNo == _this.exerciseNo)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.completedById, _this.completedById) || other.completedById == _this.completedById)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Case;
  return Object.hash(runtimeType,_this.id,_this.workCardId,_this.studentId,_this.courseId,_this.patientId,_this.caseTypeId,_this.clinicId,_this.tooth,_this.referralId,_this.exerciseNo,_this.status,_this.completedById,_this.completedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Case;
  return 'Case(id: ${_this.id}, workCardId: ${_this.workCardId}, studentId: ${_this.studentId}, courseId: ${_this.courseId}, patientId: ${_this.patientId}, caseTypeId: ${_this.caseTypeId}, clinicId: ${_this.clinicId}, tooth: ${_this.tooth}, referralId: ${_this.referralId}, exerciseNo: ${_this.exerciseNo}, status: ${_this.status}, completedById: ${_this.completedById}, completedAt: ${_this.completedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CaseCopyWith<$Res>  {
  factory $CaseCopyWith(Case value, $Res Function(Case) _then) = _$CaseCopyWithImpl;
@useResult
$Res call({
 int id, int workCardId, int studentId, int? courseId, int patientId, int caseTypeId, int clinicId, int? tooth, int? referralId, int exerciseNo,@JsonKey(unknownEnumValue: CaseStatus.unknown) CaseStatus status, int? completedById, DateTime? completedAt, DateTime? createdAt
});




}
/// @nodoc
class _$CaseCopyWithImpl<$Res>
    implements $CaseCopyWith<$Res> {
  _$CaseCopyWithImpl(this._self, this._then);

  final Case _self;
  final $Res Function(Case) _then;

/// Create a copy of Case
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? workCardId = null,Object? studentId = null,Object? courseId = freezed,Object? patientId = null,Object? caseTypeId = null,Object? clinicId = null,Object? tooth = freezed,Object? referralId = freezed,Object? exerciseNo = null,Object? status = null,Object? completedById = freezed,Object? completedAt = freezed,Object? createdAt = freezed,}) {
  return _then(Case(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workCardId: null == workCardId ? _self.workCardId : workCardId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,tooth: freezed == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int?,referralId: freezed == referralId ? _self.referralId : referralId // ignore: cast_nullable_to_non_nullable
as int?,exerciseNo: null == exerciseNo ? _self.exerciseNo : exerciseNo // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CaseStatus,completedById: freezed == completedById ? _self.completedById : completedById // ignore: cast_nullable_to_non_nullable
as int?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Case].
extension CasePatterns on Case {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Case value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Case() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Case value)  $default,){
final _that = this;
switch (_that) {
case _Case():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Case value)?  $default,){
final _that = this;
switch (_that) {
case _Case() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int workCardId,  int studentId,  int? courseId,  int patientId,  int caseTypeId,  int clinicId,  int? tooth,  int? referralId,  int exerciseNo, @JsonKey(unknownEnumValue: CaseStatus.unknown)  CaseStatus status,  int? completedById,  DateTime? completedAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Case() when $default != null:
return $default(_that.id,_that.workCardId,_that.studentId,_that.courseId,_that.patientId,_that.caseTypeId,_that.clinicId,_that.tooth,_that.referralId,_that.exerciseNo,_that.status,_that.completedById,_that.completedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int workCardId,  int studentId,  int? courseId,  int patientId,  int caseTypeId,  int clinicId,  int? tooth,  int? referralId,  int exerciseNo, @JsonKey(unknownEnumValue: CaseStatus.unknown)  CaseStatus status,  int? completedById,  DateTime? completedAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Case():
return $default(_that.id,_that.workCardId,_that.studentId,_that.courseId,_that.patientId,_that.caseTypeId,_that.clinicId,_that.tooth,_that.referralId,_that.exerciseNo,_that.status,_that.completedById,_that.completedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int workCardId,  int studentId,  int? courseId,  int patientId,  int caseTypeId,  int clinicId,  int? tooth,  int? referralId,  int exerciseNo, @JsonKey(unknownEnumValue: CaseStatus.unknown)  CaseStatus status,  int? completedById,  DateTime? completedAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Case() when $default != null:
return $default(_that.id,_that.workCardId,_that.studentId,_that.courseId,_that.patientId,_that.caseTypeId,_that.clinicId,_that.tooth,_that.referralId,_that.exerciseNo,_that.status,_that.completedById,_that.completedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _Case implements Case {
  const _Case({required this.id, required this.workCardId, required this.studentId, required this.courseId, required this.patientId, required this.caseTypeId, required this.clinicId, required this.tooth, required this.referralId, required this.exerciseNo, @JsonKey(unknownEnumValue: CaseStatus.unknown) required this.status, required this.completedById, required this.completedAt, required this.createdAt});
  factory _Case.fromJson(Map<String, dynamic> json) => _$CaseFromJson(json);

@override final  int id;
@override final  int workCardId;
@override final  int studentId;
@override final  int? courseId;
@override final  int patientId;
@override final  int caseTypeId;
@override final  int clinicId;
@override final  int? tooth;
@override final  int? referralId;
@override final  int exerciseNo;
@override@JsonKey(unknownEnumValue: CaseStatus.unknown) final  CaseStatus status;
@override final  int? completedById;
@override final  DateTime? completedAt;
@override final  DateTime? createdAt;

/// Create a copy of Case
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaseCopyWith<_Case> get copyWith => __$CaseCopyWithImpl<_Case>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Case&&(identical(other.id, id) || other.id == id)&&(identical(other.workCardId, workCardId) || other.workCardId == workCardId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.courseId, courseId) || other.courseId == courseId)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.caseTypeId, caseTypeId) || other.caseTypeId == caseTypeId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.tooth, tooth) || other.tooth == tooth)&&(identical(other.referralId, referralId) || other.referralId == referralId)&&(identical(other.exerciseNo, exerciseNo) || other.exerciseNo == exerciseNo)&&(identical(other.status, status) || other.status == status)&&(identical(other.completedById, completedById) || other.completedById == completedById)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,workCardId,studentId,courseId,patientId,caseTypeId,clinicId,tooth,referralId,exerciseNo,status,completedById,completedAt,createdAt);
}

@override
String toString() {
    return 'Case(id: $id, workCardId: $workCardId, studentId: $studentId, courseId: $courseId, patientId: $patientId, caseTypeId: $caseTypeId, clinicId: $clinicId, tooth: $tooth, referralId: $referralId, exerciseNo: $exerciseNo, status: $status, completedById: $completedById, completedAt: $completedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CaseCopyWith<$Res> implements $CaseCopyWith<$Res> {
  factory _$CaseCopyWith(_Case value, $Res Function(_Case) _then) = __$CaseCopyWithImpl;
@override @useResult
$Res call({
 int id, int workCardId, int studentId, int? courseId, int patientId, int caseTypeId, int clinicId, int? tooth, int? referralId, int exerciseNo,@JsonKey(unknownEnumValue: CaseStatus.unknown) CaseStatus status, int? completedById, DateTime? completedAt, DateTime? createdAt
});




}
/// @nodoc
class __$CaseCopyWithImpl<$Res>
    implements _$CaseCopyWith<$Res> {
  __$CaseCopyWithImpl(this._self, this._then);

  final _Case _self;
  final $Res Function(_Case) _then;

/// Create a copy of Case
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? workCardId = null,Object? studentId = null,Object? courseId = freezed,Object? patientId = null,Object? caseTypeId = null,Object? clinicId = null,Object? tooth = freezed,Object? referralId = freezed,Object? exerciseNo = null,Object? status = null,Object? completedById = freezed,Object? completedAt = freezed,Object? createdAt = freezed,}) {
  return _then(_Case(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workCardId: null == workCardId ? _self.workCardId : workCardId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,courseId: freezed == courseId ? _self.courseId : courseId // ignore: cast_nullable_to_non_nullable
as int?,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,caseTypeId: null == caseTypeId ? _self.caseTypeId : caseTypeId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,tooth: freezed == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int?,referralId: freezed == referralId ? _self.referralId : referralId // ignore: cast_nullable_to_non_nullable
as int?,exerciseNo: null == exerciseNo ? _self.exerciseNo : exerciseNo // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CaseStatus,completedById: freezed == completedById ? _self.completedById : completedById // ignore: cast_nullable_to_non_nullable
as int?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CaseStep {

 int get id; int get caseId; int get order; String get nameAr; String get nameEn;@JsonKey(unknownEnumValue: StepStatus.unknown) StepStatus get status; bool get photoRequired; bool get xrayRequired; int? get gradingSchemeId; int? get studentId; String get note; DateTime? get submittedAt; int? get supervisorId; String get supervisorNameAr; String get supervisorNameEn; String? get gradeValue; String? get gradeCode; String get comment; DateTime? get approvedAt; DateTime? get returnedAt; List<int> get mediaIds;
/// Create a copy of CaseStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaseStepCopyWith<CaseStep> get copyWith => _$CaseStepCopyWithImpl<CaseStep>(this as CaseStep, _$identity);

  /// Serializes this CaseStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CaseStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaseStep&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.caseId, _this.caseId) || other.caseId == _this.caseId)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.nameAr, _this.nameAr) || other.nameAr == _this.nameAr)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.photoRequired, _this.photoRequired) || other.photoRequired == _this.photoRequired)&&(identical(other.xrayRequired, _this.xrayRequired) || other.xrayRequired == _this.xrayRequired)&&(identical(other.gradingSchemeId, _this.gradingSchemeId) || other.gradingSchemeId == _this.gradingSchemeId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.supervisorId, _this.supervisorId) || other.supervisorId == _this.supervisorId)&&(identical(other.supervisorNameAr, _this.supervisorNameAr) || other.supervisorNameAr == _this.supervisorNameAr)&&(identical(other.supervisorNameEn, _this.supervisorNameEn) || other.supervisorNameEn == _this.supervisorNameEn)&&(identical(other.gradeValue, _this.gradeValue) || other.gradeValue == _this.gradeValue)&&(identical(other.gradeCode, _this.gradeCode) || other.gradeCode == _this.gradeCode)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt)&&(identical(other.returnedAt, _this.returnedAt) || other.returnedAt == _this.returnedAt)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CaseStep;
  return Object.hashAll([runtimeType,_this.id,_this.caseId,_this.order,_this.nameAr,_this.nameEn,_this.status,_this.photoRequired,_this.xrayRequired,_this.gradingSchemeId,_this.studentId,_this.note,_this.submittedAt,_this.supervisorId,_this.supervisorNameAr,_this.supervisorNameEn,_this.gradeValue,_this.gradeCode,_this.comment,_this.approvedAt,_this.returnedAt,const DeepCollectionEquality().hash(_this.mediaIds)]);
}

@override
String toString() {
  final _this = this as CaseStep;
  return 'CaseStep(id: ${_this.id}, caseId: ${_this.caseId}, order: ${_this.order}, nameAr: ${_this.nameAr}, nameEn: ${_this.nameEn}, status: ${_this.status}, photoRequired: ${_this.photoRequired}, xrayRequired: ${_this.xrayRequired}, gradingSchemeId: ${_this.gradingSchemeId}, studentId: ${_this.studentId}, note: ${_this.note}, submittedAt: ${_this.submittedAt}, supervisorId: ${_this.supervisorId}, supervisorNameAr: ${_this.supervisorNameAr}, supervisorNameEn: ${_this.supervisorNameEn}, gradeValue: ${_this.gradeValue}, gradeCode: ${_this.gradeCode}, comment: ${_this.comment}, approvedAt: ${_this.approvedAt}, returnedAt: ${_this.returnedAt}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $CaseStepCopyWith<$Res>  {
  factory $CaseStepCopyWith(CaseStep value, $Res Function(CaseStep) _then) = _$CaseStepCopyWithImpl;
@useResult
$Res call({
 int id, int caseId, int order, String nameAr, String nameEn,@JsonKey(unknownEnumValue: StepStatus.unknown) StepStatus status, bool photoRequired, bool xrayRequired, int? gradingSchemeId, int? studentId, String note, DateTime? submittedAt, int? supervisorId, String supervisorNameAr, String supervisorNameEn, String? gradeValue, String? gradeCode, String comment, DateTime? approvedAt, DateTime? returnedAt, List<int> mediaIds
});




}
/// @nodoc
class _$CaseStepCopyWithImpl<$Res>
    implements $CaseStepCopyWith<$Res> {
  _$CaseStepCopyWithImpl(this._self, this._then);

  final CaseStep _self;
  final $Res Function(CaseStep) _then;

/// Create a copy of CaseStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? caseId = null,Object? order = null,Object? nameAr = null,Object? nameEn = null,Object? status = null,Object? photoRequired = null,Object? xrayRequired = null,Object? gradingSchemeId = freezed,Object? studentId = freezed,Object? note = null,Object? submittedAt = freezed,Object? supervisorId = freezed,Object? supervisorNameAr = null,Object? supervisorNameEn = null,Object? gradeValue = freezed,Object? gradeCode = freezed,Object? comment = null,Object? approvedAt = freezed,Object? returnedAt = freezed,Object? mediaIds = null,}) {
  return _then(CaseStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,caseId: null == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StepStatus,photoRequired: null == photoRequired ? _self.photoRequired : photoRequired // ignore: cast_nullable_to_non_nullable
as bool,xrayRequired: null == xrayRequired ? _self.xrayRequired : xrayRequired // ignore: cast_nullable_to_non_nullable
as bool,gradingSchemeId: freezed == gradingSchemeId ? _self.gradingSchemeId : gradingSchemeId // ignore: cast_nullable_to_non_nullable
as int?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,supervisorId: freezed == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int?,supervisorNameAr: null == supervisorNameAr ? _self.supervisorNameAr : supervisorNameAr // ignore: cast_nullable_to_non_nullable
as String,supervisorNameEn: null == supervisorNameEn ? _self.supervisorNameEn : supervisorNameEn // ignore: cast_nullable_to_non_nullable
as String,gradeValue: freezed == gradeValue ? _self.gradeValue : gradeValue // ignore: cast_nullable_to_non_nullable
as String?,gradeCode: freezed == gradeCode ? _self.gradeCode : gradeCode // ignore: cast_nullable_to_non_nullable
as String?,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [CaseStep].
extension CaseStepPatterns on CaseStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaseStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaseStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaseStep value)  $default,){
final _that = this;
switch (_that) {
case _CaseStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaseStep value)?  $default,){
final _that = this;
switch (_that) {
case _CaseStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int caseId,  int order,  String nameAr,  String nameEn, @JsonKey(unknownEnumValue: StepStatus.unknown)  StepStatus status,  bool photoRequired,  bool xrayRequired,  int? gradingSchemeId,  int? studentId,  String note,  DateTime? submittedAt,  int? supervisorId,  String supervisorNameAr,  String supervisorNameEn,  String? gradeValue,  String? gradeCode,  String comment,  DateTime? approvedAt,  DateTime? returnedAt,  List<int> mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaseStep() when $default != null:
return $default(_that.id,_that.caseId,_that.order,_that.nameAr,_that.nameEn,_that.status,_that.photoRequired,_that.xrayRequired,_that.gradingSchemeId,_that.studentId,_that.note,_that.submittedAt,_that.supervisorId,_that.supervisorNameAr,_that.supervisorNameEn,_that.gradeValue,_that.gradeCode,_that.comment,_that.approvedAt,_that.returnedAt,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int caseId,  int order,  String nameAr,  String nameEn, @JsonKey(unknownEnumValue: StepStatus.unknown)  StepStatus status,  bool photoRequired,  bool xrayRequired,  int? gradingSchemeId,  int? studentId,  String note,  DateTime? submittedAt,  int? supervisorId,  String supervisorNameAr,  String supervisorNameEn,  String? gradeValue,  String? gradeCode,  String comment,  DateTime? approvedAt,  DateTime? returnedAt,  List<int> mediaIds)  $default,) {final _that = this;
switch (_that) {
case _CaseStep():
return $default(_that.id,_that.caseId,_that.order,_that.nameAr,_that.nameEn,_that.status,_that.photoRequired,_that.xrayRequired,_that.gradingSchemeId,_that.studentId,_that.note,_that.submittedAt,_that.supervisorId,_that.supervisorNameAr,_that.supervisorNameEn,_that.gradeValue,_that.gradeCode,_that.comment,_that.approvedAt,_that.returnedAt,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int caseId,  int order,  String nameAr,  String nameEn, @JsonKey(unknownEnumValue: StepStatus.unknown)  StepStatus status,  bool photoRequired,  bool xrayRequired,  int? gradingSchemeId,  int? studentId,  String note,  DateTime? submittedAt,  int? supervisorId,  String supervisorNameAr,  String supervisorNameEn,  String? gradeValue,  String? gradeCode,  String comment,  DateTime? approvedAt,  DateTime? returnedAt,  List<int> mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _CaseStep() when $default != null:
return $default(_that.id,_that.caseId,_that.order,_that.nameAr,_that.nameEn,_that.status,_that.photoRequired,_that.xrayRequired,_that.gradingSchemeId,_that.studentId,_that.note,_that.submittedAt,_that.supervisorId,_that.supervisorNameAr,_that.supervisorNameEn,_that.gradeValue,_that.gradeCode,_that.comment,_that.approvedAt,_that.returnedAt,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _CaseStep implements CaseStep {
  const _CaseStep({required this.id, required this.caseId, required this.order, required this.nameAr, required this.nameEn, @JsonKey(unknownEnumValue: StepStatus.unknown) required this.status, required this.photoRequired, required this.xrayRequired, required this.gradingSchemeId, required this.studentId, required this.note, required this.submittedAt, required this.supervisorId, required this.supervisorNameAr, required this.supervisorNameEn, required this.gradeValue, required this.gradeCode, required this.comment, required this.approvedAt, required this.returnedAt, required  List<int> mediaIds}): _mediaIds = mediaIds;
  factory _CaseStep.fromJson(Map<String, dynamic> json) => _$CaseStepFromJson(json);

@override final  int id;
@override final  int caseId;
@override final  int order;
@override final  String nameAr;
@override final  String nameEn;
@override@JsonKey(unknownEnumValue: StepStatus.unknown) final  StepStatus status;
@override final  bool photoRequired;
@override final  bool xrayRequired;
@override final  int? gradingSchemeId;
@override final  int? studentId;
@override final  String note;
@override final  DateTime? submittedAt;
@override final  int? supervisorId;
@override final  String supervisorNameAr;
@override final  String supervisorNameEn;
@override final  String? gradeValue;
@override final  String? gradeCode;
@override final  String comment;
@override final  DateTime? approvedAt;
@override final  DateTime? returnedAt;
 final  List<int> _mediaIds;
@override List<int> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}


/// Create a copy of CaseStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaseStepCopyWith<_CaseStep> get copyWith => __$CaseStepCopyWithImpl<_CaseStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaseStepToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaseStep&&(identical(other.id, id) || other.id == id)&&(identical(other.caseId, caseId) || other.caseId == caseId)&&(identical(other.order, order) || other.order == order)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn)&&(identical(other.status, status) || other.status == status)&&(identical(other.photoRequired, photoRequired) || other.photoRequired == photoRequired)&&(identical(other.xrayRequired, xrayRequired) || other.xrayRequired == xrayRequired)&&(identical(other.gradingSchemeId, gradingSchemeId) || other.gradingSchemeId == gradingSchemeId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.note, note) || other.note == note)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.supervisorId, supervisorId) || other.supervisorId == supervisorId)&&(identical(other.supervisorNameAr, supervisorNameAr) || other.supervisorNameAr == supervisorNameAr)&&(identical(other.supervisorNameEn, supervisorNameEn) || other.supervisorNameEn == supervisorNameEn)&&(identical(other.gradeValue, gradeValue) || other.gradeValue == gradeValue)&&(identical(other.gradeCode, gradeCode) || other.gradeCode == gradeCode)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.returnedAt, returnedAt) || other.returnedAt == returnedAt)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,caseId,order,nameAr,nameEn,status,photoRequired,xrayRequired,gradingSchemeId,studentId,note,submittedAt,supervisorId,supervisorNameAr,supervisorNameEn,gradeValue,gradeCode,comment,approvedAt,returnedAt,const DeepCollectionEquality().hash(_mediaIds)]);
}

@override
String toString() {
    return 'CaseStep(id: $id, caseId: $caseId, order: $order, nameAr: $nameAr, nameEn: $nameEn, status: $status, photoRequired: $photoRequired, xrayRequired: $xrayRequired, gradingSchemeId: $gradingSchemeId, studentId: $studentId, note: $note, submittedAt: $submittedAt, supervisorId: $supervisorId, supervisorNameAr: $supervisorNameAr, supervisorNameEn: $supervisorNameEn, gradeValue: $gradeValue, gradeCode: $gradeCode, comment: $comment, approvedAt: $approvedAt, returnedAt: $returnedAt, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$CaseStepCopyWith<$Res> implements $CaseStepCopyWith<$Res> {
  factory _$CaseStepCopyWith(_CaseStep value, $Res Function(_CaseStep) _then) = __$CaseStepCopyWithImpl;
@override @useResult
$Res call({
 int id, int caseId, int order, String nameAr, String nameEn,@JsonKey(unknownEnumValue: StepStatus.unknown) StepStatus status, bool photoRequired, bool xrayRequired, int? gradingSchemeId, int? studentId, String note, DateTime? submittedAt, int? supervisorId, String supervisorNameAr, String supervisorNameEn, String? gradeValue, String? gradeCode, String comment, DateTime? approvedAt, DateTime? returnedAt, List<int> mediaIds
});




}
/// @nodoc
class __$CaseStepCopyWithImpl<$Res>
    implements _$CaseStepCopyWith<$Res> {
  __$CaseStepCopyWithImpl(this._self, this._then);

  final _CaseStep _self;
  final $Res Function(_CaseStep) _then;

/// Create a copy of CaseStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? caseId = null,Object? order = null,Object? nameAr = null,Object? nameEn = null,Object? status = null,Object? photoRequired = null,Object? xrayRequired = null,Object? gradingSchemeId = freezed,Object? studentId = freezed,Object? note = null,Object? submittedAt = freezed,Object? supervisorId = freezed,Object? supervisorNameAr = null,Object? supervisorNameEn = null,Object? gradeValue = freezed,Object? gradeCode = freezed,Object? comment = null,Object? approvedAt = freezed,Object? returnedAt = freezed,Object? mediaIds = null,}) {
  return _then(_CaseStep(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,caseId: null == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,nameEn: null == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StepStatus,photoRequired: null == photoRequired ? _self.photoRequired : photoRequired // ignore: cast_nullable_to_non_nullable
as bool,xrayRequired: null == xrayRequired ? _self.xrayRequired : xrayRequired // ignore: cast_nullable_to_non_nullable
as bool,gradingSchemeId: freezed == gradingSchemeId ? _self.gradingSchemeId : gradingSchemeId // ignore: cast_nullable_to_non_nullable
as int?,studentId: freezed == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,supervisorId: freezed == supervisorId ? _self.supervisorId : supervisorId // ignore: cast_nullable_to_non_nullable
as int?,supervisorNameAr: null == supervisorNameAr ? _self.supervisorNameAr : supervisorNameAr // ignore: cast_nullable_to_non_nullable
as String,supervisorNameEn: null == supervisorNameEn ? _self.supervisorNameEn : supervisorNameEn // ignore: cast_nullable_to_non_nullable
as String,gradeValue: freezed == gradeValue ? _self.gradeValue : gradeValue // ignore: cast_nullable_to_non_nullable
as String?,gradeCode: freezed == gradeCode ? _self.gradeCode : gradeCode // ignore: cast_nullable_to_non_nullable
as String?,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$StepSubmitRequest {

 String get note; List<int>? get mediaIds;
/// Create a copy of StepSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepSubmitRequestCopyWith<StepSubmitRequest> get copyWith => _$StepSubmitRequestCopyWithImpl<StepSubmitRequest>(this as StepSubmitRequest, _$identity);

  /// Serializes this StepSubmitRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StepSubmitRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepSubmitRequest&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StepSubmitRequest;
  return Object.hash(runtimeType,_this.note,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as StepSubmitRequest;
  return 'StepSubmitRequest(note: ${_this.note}, mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $StepSubmitRequestCopyWith<$Res>  {
  factory $StepSubmitRequestCopyWith(StepSubmitRequest value, $Res Function(StepSubmitRequest) _then) = _$StepSubmitRequestCopyWithImpl;
@useResult
$Res call({
 String note, List<int>? mediaIds
});




}
/// @nodoc
class _$StepSubmitRequestCopyWithImpl<$Res>
    implements $StepSubmitRequestCopyWith<$Res> {
  _$StepSubmitRequestCopyWithImpl(this._self, this._then);

  final StepSubmitRequest _self;
  final $Res Function(StepSubmitRequest) _then;

/// Create a copy of StepSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? note = null,Object? mediaIds = freezed,}) {
  return _then(StepSubmitRequest(
note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}

}


/// Adds pattern-matching-related methods to [StepSubmitRequest].
extension StepSubmitRequestPatterns on StepSubmitRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepSubmitRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepSubmitRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepSubmitRequest value)  $default,){
final _that = this;
switch (_that) {
case _StepSubmitRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepSubmitRequest value)?  $default,){
final _that = this;
switch (_that) {
case _StepSubmitRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String note,  List<int>? mediaIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StepSubmitRequest() when $default != null:
return $default(_that.note,_that.mediaIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String note,  List<int>? mediaIds)  $default,) {final _that = this;
switch (_that) {
case _StepSubmitRequest():
return $default(_that.note,_that.mediaIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String note,  List<int>? mediaIds)?  $default,) {final _that = this;
switch (_that) {
case _StepSubmitRequest() when $default != null:
return $default(_that.note,_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _StepSubmitRequest implements StepSubmitRequest {
  const _StepSubmitRequest({this.note = '',  List<int>? mediaIds}): _mediaIds = mediaIds;
  factory _StepSubmitRequest.fromJson(Map<String, dynamic> json) => _$StepSubmitRequestFromJson(json);

@override@JsonKey() final  String note;
 final  List<int>? _mediaIds;
@override List<int>? get mediaIds {
  final value = _mediaIds;
  if (value == null) return null;
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of StepSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepSubmitRequestCopyWith<_StepSubmitRequest> get copyWith => __$StepSubmitRequestCopyWithImpl<_StepSubmitRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StepSubmitRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepSubmitRequest&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,note,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'StepSubmitRequest(note: $note, mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$StepSubmitRequestCopyWith<$Res> implements $StepSubmitRequestCopyWith<$Res> {
  factory _$StepSubmitRequestCopyWith(_StepSubmitRequest value, $Res Function(_StepSubmitRequest) _then) = __$StepSubmitRequestCopyWithImpl;
@override @useResult
$Res call({
 String note, List<int>? mediaIds
});




}
/// @nodoc
class __$StepSubmitRequestCopyWithImpl<$Res>
    implements _$StepSubmitRequestCopyWith<$Res> {
  __$StepSubmitRequestCopyWithImpl(this._self, this._then);

  final _StepSubmitRequest _self;
  final $Res Function(_StepSubmitRequest) _then;

/// Create a copy of StepSubmitRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? note = null,Object? mediaIds = freezed,}) {
  return _then(_StepSubmitRequest(
note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,mediaIds: freezed == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>?,
  ));
}


}


/// @nodoc
mixin _$StepApproveRequest {

 String? get gradeValue; String get gradeCode; String get comment;
/// Create a copy of StepApproveRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepApproveRequestCopyWith<StepApproveRequest> get copyWith => _$StepApproveRequestCopyWithImpl<StepApproveRequest>(this as StepApproveRequest, _$identity);

  /// Serializes this StepApproveRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StepApproveRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepApproveRequest&&(identical(other.gradeValue, _this.gradeValue) || other.gradeValue == _this.gradeValue)&&(identical(other.gradeCode, _this.gradeCode) || other.gradeCode == _this.gradeCode)&&(identical(other.comment, _this.comment) || other.comment == _this.comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StepApproveRequest;
  return Object.hash(runtimeType,_this.gradeValue,_this.gradeCode,_this.comment);
}

@override
String toString() {
  final _this = this as StepApproveRequest;
  return 'StepApproveRequest(gradeValue: ${_this.gradeValue}, gradeCode: ${_this.gradeCode}, comment: ${_this.comment})';
}


}

/// @nodoc
abstract mixin class $StepApproveRequestCopyWith<$Res>  {
  factory $StepApproveRequestCopyWith(StepApproveRequest value, $Res Function(StepApproveRequest) _then) = _$StepApproveRequestCopyWithImpl;
@useResult
$Res call({
 String? gradeValue, String gradeCode, String comment
});




}
/// @nodoc
class _$StepApproveRequestCopyWithImpl<$Res>
    implements $StepApproveRequestCopyWith<$Res> {
  _$StepApproveRequestCopyWithImpl(this._self, this._then);

  final StepApproveRequest _self;
  final $Res Function(StepApproveRequest) _then;

/// Create a copy of StepApproveRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? gradeValue = freezed,Object? gradeCode = null,Object? comment = null,}) {
  return _then(StepApproveRequest(
gradeValue: freezed == gradeValue ? _self.gradeValue : gradeValue // ignore: cast_nullable_to_non_nullable
as String?,gradeCode: null == gradeCode ? _self.gradeCode : gradeCode // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StepApproveRequest].
extension StepApproveRequestPatterns on StepApproveRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepApproveRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepApproveRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepApproveRequest value)  $default,){
final _that = this;
switch (_that) {
case _StepApproveRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepApproveRequest value)?  $default,){
final _that = this;
switch (_that) {
case _StepApproveRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? gradeValue,  String gradeCode,  String comment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StepApproveRequest() when $default != null:
return $default(_that.gradeValue,_that.gradeCode,_that.comment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? gradeValue,  String gradeCode,  String comment)  $default,) {final _that = this;
switch (_that) {
case _StepApproveRequest():
return $default(_that.gradeValue,_that.gradeCode,_that.comment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? gradeValue,  String gradeCode,  String comment)?  $default,) {final _that = this;
switch (_that) {
case _StepApproveRequest() when $default != null:
return $default(_that.gradeValue,_that.gradeCode,_that.comment);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _StepApproveRequest implements StepApproveRequest {
  const _StepApproveRequest({this.gradeValue, this.gradeCode = '', this.comment = ''});
  factory _StepApproveRequest.fromJson(Map<String, dynamic> json) => _$StepApproveRequestFromJson(json);

@override final  String? gradeValue;
@override@JsonKey() final  String gradeCode;
@override@JsonKey() final  String comment;

/// Create a copy of StepApproveRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepApproveRequestCopyWith<_StepApproveRequest> get copyWith => __$StepApproveRequestCopyWithImpl<_StepApproveRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StepApproveRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepApproveRequest&&(identical(other.gradeValue, gradeValue) || other.gradeValue == gradeValue)&&(identical(other.gradeCode, gradeCode) || other.gradeCode == gradeCode)&&(identical(other.comment, comment) || other.comment == comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,gradeValue,gradeCode,comment);
}

@override
String toString() {
    return 'StepApproveRequest(gradeValue: $gradeValue, gradeCode: $gradeCode, comment: $comment)';
}


}

/// @nodoc
abstract mixin class _$StepApproveRequestCopyWith<$Res> implements $StepApproveRequestCopyWith<$Res> {
  factory _$StepApproveRequestCopyWith(_StepApproveRequest value, $Res Function(_StepApproveRequest) _then) = __$StepApproveRequestCopyWithImpl;
@override @useResult
$Res call({
 String? gradeValue, String gradeCode, String comment
});




}
/// @nodoc
class __$StepApproveRequestCopyWithImpl<$Res>
    implements _$StepApproveRequestCopyWith<$Res> {
  __$StepApproveRequestCopyWithImpl(this._self, this._then);

  final _StepApproveRequest _self;
  final $Res Function(_StepApproveRequest) _then;

/// Create a copy of StepApproveRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? gradeValue = freezed,Object? gradeCode = null,Object? comment = null,}) {
  return _then(_StepApproveRequest(
gradeValue: freezed == gradeValue ? _self.gradeValue : gradeValue // ignore: cast_nullable_to_non_nullable
as String?,gradeCode: null == gradeCode ? _self.gradeCode : gradeCode // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StepReturnRequest {

 String get comment;
/// Create a copy of StepReturnRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepReturnRequestCopyWith<StepReturnRequest> get copyWith => _$StepReturnRequestCopyWithImpl<StepReturnRequest>(this as StepReturnRequest, _$identity);

  /// Serializes this StepReturnRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StepReturnRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepReturnRequest&&(identical(other.comment, _this.comment) || other.comment == _this.comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StepReturnRequest;
  return Object.hash(runtimeType,_this.comment);
}

@override
String toString() {
  final _this = this as StepReturnRequest;
  return 'StepReturnRequest(comment: ${_this.comment})';
}


}

/// @nodoc
abstract mixin class $StepReturnRequestCopyWith<$Res>  {
  factory $StepReturnRequestCopyWith(StepReturnRequest value, $Res Function(StepReturnRequest) _then) = _$StepReturnRequestCopyWithImpl;
@useResult
$Res call({
 String comment
});




}
/// @nodoc
class _$StepReturnRequestCopyWithImpl<$Res>
    implements $StepReturnRequestCopyWith<$Res> {
  _$StepReturnRequestCopyWithImpl(this._self, this._then);

  final StepReturnRequest _self;
  final $Res Function(StepReturnRequest) _then;

/// Create a copy of StepReturnRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? comment = null,}) {
  return _then(StepReturnRequest(
comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StepReturnRequest].
extension StepReturnRequestPatterns on StepReturnRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepReturnRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepReturnRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepReturnRequest value)  $default,){
final _that = this;
switch (_that) {
case _StepReturnRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepReturnRequest value)?  $default,){
final _that = this;
switch (_that) {
case _StepReturnRequest() when $default != null:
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
case _StepReturnRequest() when $default != null:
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
case _StepReturnRequest():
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
case _StepReturnRequest() when $default != null:
return $default(_that.comment);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _StepReturnRequest implements StepReturnRequest {
  const _StepReturnRequest({required this.comment});
  factory _StepReturnRequest.fromJson(Map<String, dynamic> json) => _$StepReturnRequestFromJson(json);

@override final  String comment;

/// Create a copy of StepReturnRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepReturnRequestCopyWith<_StepReturnRequest> get copyWith => __$StepReturnRequestCopyWithImpl<_StepReturnRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StepReturnRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepReturnRequest&&(identical(other.comment, comment) || other.comment == comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,comment);
}

@override
String toString() {
    return 'StepReturnRequest(comment: $comment)';
}


}

/// @nodoc
abstract mixin class _$StepReturnRequestCopyWith<$Res> implements $StepReturnRequestCopyWith<$Res> {
  factory _$StepReturnRequestCopyWith(_StepReturnRequest value, $Res Function(_StepReturnRequest) _then) = __$StepReturnRequestCopyWithImpl;
@override @useResult
$Res call({
 String comment
});




}
/// @nodoc
class __$StepReturnRequestCopyWithImpl<$Res>
    implements _$StepReturnRequestCopyWith<$Res> {
  __$StepReturnRequestCopyWithImpl(this._self, this._then);

  final _StepReturnRequest _self;
  final $Res Function(_StepReturnRequest) _then;

/// Create a copy of StepReturnRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? comment = null,}) {
  return _then(_StepReturnRequest(
comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StepXraysRequest {

 List<int> get mediaIds;
/// Create a copy of StepXraysRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepXraysRequestCopyWith<StepXraysRequest> get copyWith => _$StepXraysRequestCopyWithImpl<StepXraysRequest>(this as StepXraysRequest, _$identity);

  /// Serializes this StepXraysRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StepXraysRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepXraysRequest&&const DeepCollectionEquality().equals(other.mediaIds, _this.mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StepXraysRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.mediaIds));
}

@override
String toString() {
  final _this = this as StepXraysRequest;
  return 'StepXraysRequest(mediaIds: ${_this.mediaIds})';
}


}

/// @nodoc
abstract mixin class $StepXraysRequestCopyWith<$Res>  {
  factory $StepXraysRequestCopyWith(StepXraysRequest value, $Res Function(StepXraysRequest) _then) = _$StepXraysRequestCopyWithImpl;
@useResult
$Res call({
 List<int> mediaIds
});




}
/// @nodoc
class _$StepXraysRequestCopyWithImpl<$Res>
    implements $StepXraysRequestCopyWith<$Res> {
  _$StepXraysRequestCopyWithImpl(this._self, this._then);

  final StepXraysRequest _self;
  final $Res Function(StepXraysRequest) _then;

/// Create a copy of StepXraysRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mediaIds = null,}) {
  return _then(StepXraysRequest(
mediaIds: null == mediaIds ? _self.mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [StepXraysRequest].
extension StepXraysRequestPatterns on StepXraysRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepXraysRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepXraysRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepXraysRequest value)  $default,){
final _that = this;
switch (_that) {
case _StepXraysRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepXraysRequest value)?  $default,){
final _that = this;
switch (_that) {
case _StepXraysRequest() when $default != null:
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
case _StepXraysRequest() when $default != null:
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
case _StepXraysRequest():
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
case _StepXraysRequest() when $default != null:
return $default(_that.mediaIds);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _StepXraysRequest implements StepXraysRequest {
  const _StepXraysRequest({required  List<int> mediaIds}): _mediaIds = mediaIds;
  factory _StepXraysRequest.fromJson(Map<String, dynamic> json) => _$StepXraysRequestFromJson(json);

 final  List<int> _mediaIds;
@override List<int> get mediaIds {
  if (_mediaIds is EqualUnmodifiableListView) return _mediaIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaIds);
}


/// Create a copy of StepXraysRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepXraysRequestCopyWith<_StepXraysRequest> get copyWith => __$StepXraysRequestCopyWithImpl<_StepXraysRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StepXraysRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepXraysRequest&&const DeepCollectionEquality().equals(other.mediaIds, _mediaIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_mediaIds));
}

@override
String toString() {
    return 'StepXraysRequest(mediaIds: $mediaIds)';
}


}

/// @nodoc
abstract mixin class _$StepXraysRequestCopyWith<$Res> implements $StepXraysRequestCopyWith<$Res> {
  factory _$StepXraysRequestCopyWith(_StepXraysRequest value, $Res Function(_StepXraysRequest) _then) = __$StepXraysRequestCopyWithImpl;
@override @useResult
$Res call({
 List<int> mediaIds
});




}
/// @nodoc
class __$StepXraysRequestCopyWithImpl<$Res>
    implements _$StepXraysRequestCopyWith<$Res> {
  __$StepXraysRequestCopyWithImpl(this._self, this._then);

  final _StepXraysRequest _self;
  final $Res Function(_StepXraysRequest) _then;

/// Create a copy of StepXraysRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mediaIds = null,}) {
  return _then(_StepXraysRequest(
mediaIds: null == mediaIds ? _self._mediaIds : mediaIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$ApprovalItem {

@JsonKey(unknownEnumValue: ApprovalItemType.unknown) ApprovalItemType get type; int get id; int get patientId; int get studentId; int get clinicId; DateTime? get submittedAt; int? get caseId; int? get stepOrder; String get stepNameAr; String get stepNameEn; String get patientName; String get patientFileNo; String get studentNameAr; String get studentNameEn;
/// Create a copy of ApprovalItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApprovalItemCopyWith<ApprovalItem> get copyWith => _$ApprovalItemCopyWithImpl<ApprovalItem>(this as ApprovalItem, _$identity);

  /// Serializes this ApprovalItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApprovalItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApprovalItem&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.caseId, _this.caseId) || other.caseId == _this.caseId)&&(identical(other.stepOrder, _this.stepOrder) || other.stepOrder == _this.stepOrder)&&(identical(other.stepNameAr, _this.stepNameAr) || other.stepNameAr == _this.stepNameAr)&&(identical(other.stepNameEn, _this.stepNameEn) || other.stepNameEn == _this.stepNameEn)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.patientFileNo, _this.patientFileNo) || other.patientFileNo == _this.patientFileNo)&&(identical(other.studentNameAr, _this.studentNameAr) || other.studentNameAr == _this.studentNameAr)&&(identical(other.studentNameEn, _this.studentNameEn) || other.studentNameEn == _this.studentNameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApprovalItem;
  return Object.hash(runtimeType,_this.type,_this.id,_this.patientId,_this.studentId,_this.clinicId,_this.submittedAt,_this.caseId,_this.stepOrder,_this.stepNameAr,_this.stepNameEn,_this.patientName,_this.patientFileNo,_this.studentNameAr,_this.studentNameEn);
}

@override
String toString() {
  final _this = this as ApprovalItem;
  return 'ApprovalItem(type: ${_this.type}, id: ${_this.id}, patientId: ${_this.patientId}, studentId: ${_this.studentId}, clinicId: ${_this.clinicId}, submittedAt: ${_this.submittedAt}, caseId: ${_this.caseId}, stepOrder: ${_this.stepOrder}, stepNameAr: ${_this.stepNameAr}, stepNameEn: ${_this.stepNameEn}, patientName: ${_this.patientName}, patientFileNo: ${_this.patientFileNo}, studentNameAr: ${_this.studentNameAr}, studentNameEn: ${_this.studentNameEn})';
}


}

/// @nodoc
abstract mixin class $ApprovalItemCopyWith<$Res>  {
  factory $ApprovalItemCopyWith(ApprovalItem value, $Res Function(ApprovalItem) _then) = _$ApprovalItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ApprovalItemType.unknown) ApprovalItemType type, int id, int patientId, int studentId, int clinicId, DateTime? submittedAt, int? caseId, int? stepOrder, String stepNameAr, String stepNameEn, String patientName, String patientFileNo, String studentNameAr, String studentNameEn
});




}
/// @nodoc
class _$ApprovalItemCopyWithImpl<$Res>
    implements $ApprovalItemCopyWith<$Res> {
  _$ApprovalItemCopyWithImpl(this._self, this._then);

  final ApprovalItem _self;
  final $Res Function(ApprovalItem) _then;

/// Create a copy of ApprovalItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? id = null,Object? patientId = null,Object? studentId = null,Object? clinicId = null,Object? submittedAt = freezed,Object? caseId = freezed,Object? stepOrder = freezed,Object? stepNameAr = null,Object? stepNameEn = null,Object? patientName = null,Object? patientFileNo = null,Object? studentNameAr = null,Object? studentNameEn = null,}) {
  return _then(ApprovalItem(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ApprovalItemType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,caseId: freezed == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int?,stepOrder: freezed == stepOrder ? _self.stepOrder : stepOrder // ignore: cast_nullable_to_non_nullable
as int?,stepNameAr: null == stepNameAr ? _self.stepNameAr : stepNameAr // ignore: cast_nullable_to_non_nullable
as String,stepNameEn: null == stepNameEn ? _self.stepNameEn : stepNameEn // ignore: cast_nullable_to_non_nullable
as String,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ApprovalItem].
extension ApprovalItemPatterns on ApprovalItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApprovalItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApprovalItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApprovalItem value)  $default,){
final _that = this;
switch (_that) {
case _ApprovalItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApprovalItem value)?  $default,){
final _that = this;
switch (_that) {
case _ApprovalItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ApprovalItemType.unknown)  ApprovalItemType type,  int id,  int patientId,  int studentId,  int clinicId,  DateTime? submittedAt,  int? caseId,  int? stepOrder,  String stepNameAr,  String stepNameEn,  String patientName,  String patientFileNo,  String studentNameAr,  String studentNameEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApprovalItem() when $default != null:
return $default(_that.type,_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.submittedAt,_that.caseId,_that.stepOrder,_that.stepNameAr,_that.stepNameEn,_that.patientName,_that.patientFileNo,_that.studentNameAr,_that.studentNameEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ApprovalItemType.unknown)  ApprovalItemType type,  int id,  int patientId,  int studentId,  int clinicId,  DateTime? submittedAt,  int? caseId,  int? stepOrder,  String stepNameAr,  String stepNameEn,  String patientName,  String patientFileNo,  String studentNameAr,  String studentNameEn)  $default,) {final _that = this;
switch (_that) {
case _ApprovalItem():
return $default(_that.type,_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.submittedAt,_that.caseId,_that.stepOrder,_that.stepNameAr,_that.stepNameEn,_that.patientName,_that.patientFileNo,_that.studentNameAr,_that.studentNameEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ApprovalItemType.unknown)  ApprovalItemType type,  int id,  int patientId,  int studentId,  int clinicId,  DateTime? submittedAt,  int? caseId,  int? stepOrder,  String stepNameAr,  String stepNameEn,  String patientName,  String patientFileNo,  String studentNameAr,  String studentNameEn)?  $default,) {final _that = this;
switch (_that) {
case _ApprovalItem() when $default != null:
return $default(_that.type,_that.id,_that.patientId,_that.studentId,_that.clinicId,_that.submittedAt,_that.caseId,_that.stepOrder,_that.stepNameAr,_that.stepNameEn,_that.patientName,_that.patientFileNo,_that.studentNameAr,_that.studentNameEn);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _ApprovalItem implements ApprovalItem {
  const _ApprovalItem({@JsonKey(unknownEnumValue: ApprovalItemType.unknown) required this.type, required this.id, required this.patientId, required this.studentId, required this.clinicId, required this.submittedAt, required this.caseId, required this.stepOrder, required this.stepNameAr, required this.stepNameEn, required this.patientName, required this.patientFileNo, required this.studentNameAr, required this.studentNameEn});
  factory _ApprovalItem.fromJson(Map<String, dynamic> json) => _$ApprovalItemFromJson(json);

@override@JsonKey(unknownEnumValue: ApprovalItemType.unknown) final  ApprovalItemType type;
@override final  int id;
@override final  int patientId;
@override final  int studentId;
@override final  int clinicId;
@override final  DateTime? submittedAt;
@override final  int? caseId;
@override final  int? stepOrder;
@override final  String stepNameAr;
@override final  String stepNameEn;
@override final  String patientName;
@override final  String patientFileNo;
@override final  String studentNameAr;
@override final  String studentNameEn;

/// Create a copy of ApprovalItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApprovalItemCopyWith<_ApprovalItem> get copyWith => __$ApprovalItemCopyWithImpl<_ApprovalItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApprovalItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApprovalItem&&(identical(other.type, type) || other.type == type)&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.caseId, caseId) || other.caseId == caseId)&&(identical(other.stepOrder, stepOrder) || other.stepOrder == stepOrder)&&(identical(other.stepNameAr, stepNameAr) || other.stepNameAr == stepNameAr)&&(identical(other.stepNameEn, stepNameEn) || other.stepNameEn == stepNameEn)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientFileNo, patientFileNo) || other.patientFileNo == patientFileNo)&&(identical(other.studentNameAr, studentNameAr) || other.studentNameAr == studentNameAr)&&(identical(other.studentNameEn, studentNameEn) || other.studentNameEn == studentNameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,id,patientId,studentId,clinicId,submittedAt,caseId,stepOrder,stepNameAr,stepNameEn,patientName,patientFileNo,studentNameAr,studentNameEn);
}

@override
String toString() {
    return 'ApprovalItem(type: $type, id: $id, patientId: $patientId, studentId: $studentId, clinicId: $clinicId, submittedAt: $submittedAt, caseId: $caseId, stepOrder: $stepOrder, stepNameAr: $stepNameAr, stepNameEn: $stepNameEn, patientName: $patientName, patientFileNo: $patientFileNo, studentNameAr: $studentNameAr, studentNameEn: $studentNameEn)';
}


}

/// @nodoc
abstract mixin class _$ApprovalItemCopyWith<$Res> implements $ApprovalItemCopyWith<$Res> {
  factory _$ApprovalItemCopyWith(_ApprovalItem value, $Res Function(_ApprovalItem) _then) = __$ApprovalItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ApprovalItemType.unknown) ApprovalItemType type, int id, int patientId, int studentId, int clinicId, DateTime? submittedAt, int? caseId, int? stepOrder, String stepNameAr, String stepNameEn, String patientName, String patientFileNo, String studentNameAr, String studentNameEn
});




}
/// @nodoc
class __$ApprovalItemCopyWithImpl<$Res>
    implements _$ApprovalItemCopyWith<$Res> {
  __$ApprovalItemCopyWithImpl(this._self, this._then);

  final _ApprovalItem _self;
  final $Res Function(_ApprovalItem) _then;

/// Create a copy of ApprovalItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? id = null,Object? patientId = null,Object? studentId = null,Object? clinicId = null,Object? submittedAt = freezed,Object? caseId = freezed,Object? stepOrder = freezed,Object? stepNameAr = null,Object? stepNameEn = null,Object? patientName = null,Object? patientFileNo = null,Object? studentNameAr = null,Object? studentNameEn = null,}) {
  return _then(_ApprovalItem(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ApprovalItemType,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,caseId: freezed == caseId ? _self.caseId : caseId // ignore: cast_nullable_to_non_nullable
as int?,stepOrder: freezed == stepOrder ? _self.stepOrder : stepOrder // ignore: cast_nullable_to_non_nullable
as int?,stepNameAr: null == stepNameAr ? _self.stepNameAr : stepNameAr // ignore: cast_nullable_to_non_nullable
as String,stepNameEn: null == stepNameEn ? _self.stepNameEn : stepNameEn // ignore: cast_nullable_to_non_nullable
as String,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CaseToComplete {

 int get id; int get clinicId; int get patientId; String get patientName; String get patientFileNo; int get studentId; String get studentNameAr; String get studentNameEn; int? get tooth; int get lastStepId; DateTime? get approvedAt;
/// Create a copy of CaseToComplete
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CaseToCompleteCopyWith<CaseToComplete> get copyWith => _$CaseToCompleteCopyWithImpl<CaseToComplete>(this as CaseToComplete, _$identity);

  /// Serializes this CaseToComplete to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CaseToComplete;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CaseToComplete&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clinicId, _this.clinicId) || other.clinicId == _this.clinicId)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.patientFileNo, _this.patientFileNo) || other.patientFileNo == _this.patientFileNo)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.studentNameAr, _this.studentNameAr) || other.studentNameAr == _this.studentNameAr)&&(identical(other.studentNameEn, _this.studentNameEn) || other.studentNameEn == _this.studentNameEn)&&(identical(other.tooth, _this.tooth) || other.tooth == _this.tooth)&&(identical(other.lastStepId, _this.lastStepId) || other.lastStepId == _this.lastStepId)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CaseToComplete;
  return Object.hash(runtimeType,_this.id,_this.clinicId,_this.patientId,_this.patientName,_this.patientFileNo,_this.studentId,_this.studentNameAr,_this.studentNameEn,_this.tooth,_this.lastStepId,_this.approvedAt);
}

@override
String toString() {
  final _this = this as CaseToComplete;
  return 'CaseToComplete(id: ${_this.id}, clinicId: ${_this.clinicId}, patientId: ${_this.patientId}, patientName: ${_this.patientName}, patientFileNo: ${_this.patientFileNo}, studentId: ${_this.studentId}, studentNameAr: ${_this.studentNameAr}, studentNameEn: ${_this.studentNameEn}, tooth: ${_this.tooth}, lastStepId: ${_this.lastStepId}, approvedAt: ${_this.approvedAt})';
}


}

/// @nodoc
abstract mixin class $CaseToCompleteCopyWith<$Res>  {
  factory $CaseToCompleteCopyWith(CaseToComplete value, $Res Function(CaseToComplete) _then) = _$CaseToCompleteCopyWithImpl;
@useResult
$Res call({
 int id, int clinicId, int patientId, String patientName, String patientFileNo, int studentId, String studentNameAr, String studentNameEn, int? tooth, int lastStepId, DateTime? approvedAt
});




}
/// @nodoc
class _$CaseToCompleteCopyWithImpl<$Res>
    implements $CaseToCompleteCopyWith<$Res> {
  _$CaseToCompleteCopyWithImpl(this._self, this._then);

  final CaseToComplete _self;
  final $Res Function(CaseToComplete) _then;

/// Create a copy of CaseToComplete
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clinicId = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? studentId = null,Object? studentNameAr = null,Object? studentNameEn = null,Object? tooth = freezed,Object? lastStepId = null,Object? approvedAt = freezed,}) {
  return _then(CaseToComplete(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,tooth: freezed == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int?,lastStepId: null == lastStepId ? _self.lastStepId : lastStepId // ignore: cast_nullable_to_non_nullable
as int,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CaseToComplete].
extension CaseToCompletePatterns on CaseToComplete {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CaseToComplete value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CaseToComplete() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CaseToComplete value)  $default,){
final _that = this;
switch (_that) {
case _CaseToComplete():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CaseToComplete value)?  $default,){
final _that = this;
switch (_that) {
case _CaseToComplete() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int clinicId,  int patientId,  String patientName,  String patientFileNo,  int studentId,  String studentNameAr,  String studentNameEn,  int? tooth,  int lastStepId,  DateTime? approvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CaseToComplete() when $default != null:
return $default(_that.id,_that.clinicId,_that.patientId,_that.patientName,_that.patientFileNo,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.tooth,_that.lastStepId,_that.approvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int clinicId,  int patientId,  String patientName,  String patientFileNo,  int studentId,  String studentNameAr,  String studentNameEn,  int? tooth,  int lastStepId,  DateTime? approvedAt)  $default,) {final _that = this;
switch (_that) {
case _CaseToComplete():
return $default(_that.id,_that.clinicId,_that.patientId,_that.patientName,_that.patientFileNo,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.tooth,_that.lastStepId,_that.approvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int clinicId,  int patientId,  String patientName,  String patientFileNo,  int studentId,  String studentNameAr,  String studentNameEn,  int? tooth,  int lastStepId,  DateTime? approvedAt)?  $default,) {final _that = this;
switch (_that) {
case _CaseToComplete() when $default != null:
return $default(_that.id,_that.clinicId,_that.patientId,_that.patientName,_that.patientFileNo,_that.studentId,_that.studentNameAr,_that.studentNameEn,_that.tooth,_that.lastStepId,_that.approvedAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _CaseToComplete implements CaseToComplete {
  const _CaseToComplete({required this.id, required this.clinicId, required this.patientId, required this.patientName, required this.patientFileNo, required this.studentId, required this.studentNameAr, required this.studentNameEn, required this.tooth, required this.lastStepId, required this.approvedAt});
  factory _CaseToComplete.fromJson(Map<String, dynamic> json) => _$CaseToCompleteFromJson(json);

@override final  int id;
@override final  int clinicId;
@override final  int patientId;
@override final  String patientName;
@override final  String patientFileNo;
@override final  int studentId;
@override final  String studentNameAr;
@override final  String studentNameEn;
@override final  int? tooth;
@override final  int lastStepId;
@override final  DateTime? approvedAt;

/// Create a copy of CaseToComplete
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CaseToCompleteCopyWith<_CaseToComplete> get copyWith => __$CaseToCompleteCopyWithImpl<_CaseToComplete>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CaseToCompleteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CaseToComplete&&(identical(other.id, id) || other.id == id)&&(identical(other.clinicId, clinicId) || other.clinicId == clinicId)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.patientFileNo, patientFileNo) || other.patientFileNo == patientFileNo)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.studentNameAr, studentNameAr) || other.studentNameAr == studentNameAr)&&(identical(other.studentNameEn, studentNameEn) || other.studentNameEn == studentNameEn)&&(identical(other.tooth, tooth) || other.tooth == tooth)&&(identical(other.lastStepId, lastStepId) || other.lastStepId == lastStepId)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clinicId,patientId,patientName,patientFileNo,studentId,studentNameAr,studentNameEn,tooth,lastStepId,approvedAt);
}

@override
String toString() {
    return 'CaseToComplete(id: $id, clinicId: $clinicId, patientId: $patientId, patientName: $patientName, patientFileNo: $patientFileNo, studentId: $studentId, studentNameAr: $studentNameAr, studentNameEn: $studentNameEn, tooth: $tooth, lastStepId: $lastStepId, approvedAt: $approvedAt)';
}


}

/// @nodoc
abstract mixin class _$CaseToCompleteCopyWith<$Res> implements $CaseToCompleteCopyWith<$Res> {
  factory _$CaseToCompleteCopyWith(_CaseToComplete value, $Res Function(_CaseToComplete) _then) = __$CaseToCompleteCopyWithImpl;
@override @useResult
$Res call({
 int id, int clinicId, int patientId, String patientName, String patientFileNo, int studentId, String studentNameAr, String studentNameEn, int? tooth, int lastStepId, DateTime? approvedAt
});




}
/// @nodoc
class __$CaseToCompleteCopyWithImpl<$Res>
    implements _$CaseToCompleteCopyWith<$Res> {
  __$CaseToCompleteCopyWithImpl(this._self, this._then);

  final _CaseToComplete _self;
  final $Res Function(_CaseToComplete) _then;

/// Create a copy of CaseToComplete
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clinicId = null,Object? patientId = null,Object? patientName = null,Object? patientFileNo = null,Object? studentId = null,Object? studentNameAr = null,Object? studentNameEn = null,Object? tooth = freezed,Object? lastStepId = null,Object? approvedAt = freezed,}) {
  return _then(_CaseToComplete(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clinicId: null == clinicId ? _self.clinicId : clinicId // ignore: cast_nullable_to_non_nullable
as int,patientId: null == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int,patientName: null == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String,patientFileNo: null == patientFileNo ? _self.patientFileNo : patientFileNo // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as int,studentNameAr: null == studentNameAr ? _self.studentNameAr : studentNameAr // ignore: cast_nullable_to_non_nullable
as String,studentNameEn: null == studentNameEn ? _self.studentNameEn : studentNameEn // ignore: cast_nullable_to_non_nullable
as String,tooth: freezed == tooth ? _self.tooth : tooth // ignore: cast_nullable_to_non_nullable
as int?,lastStepId: null == lastStepId ? _self.lastStepId : lastStepId // ignore: cast_nullable_to_non_nullable
as int,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
