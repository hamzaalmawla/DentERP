// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notifications.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPage {

 int get count; String? get next; String? get previous; int get unreadCount; List<AppNotification> get results;
/// Create a copy of NotificationPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPageCopyWith<NotificationPage> get copyWith => _$NotificationPageCopyWithImpl<NotificationPage>(this as NotificationPage, _$identity);

  /// Serializes this NotificationPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPage&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.next, _this.next) || other.next == _this.next)&&(identical(other.previous, _this.previous) || other.previous == _this.previous)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&const DeepCollectionEquality().equals(other.results, _this.results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPage;
  return Object.hash(runtimeType,_this.count,_this.next,_this.previous,_this.unreadCount,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as NotificationPage;
  return 'NotificationPage(count: ${_this.count}, next: ${_this.next}, previous: ${_this.previous}, unreadCount: ${_this.unreadCount}, results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $NotificationPageCopyWith<$Res>  {
  factory $NotificationPageCopyWith(NotificationPage value, $Res Function(NotificationPage) _then) = _$NotificationPageCopyWithImpl;
@useResult
$Res call({
 int count, String? next, String? previous, int unreadCount, List<AppNotification> results
});




}
/// @nodoc
class _$NotificationPageCopyWithImpl<$Res>
    implements $NotificationPageCopyWith<$Res> {
  _$NotificationPageCopyWithImpl(this._self, this._then);

  final NotificationPage _self;
  final $Res Function(NotificationPage) _then;

/// Create a copy of NotificationPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? next = freezed,Object? previous = freezed,Object? unreadCount = null,Object? results = null,}) {
  return _then(NotificationPage(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as String?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPage].
extension NotificationPagePatterns on NotificationPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPage value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPage value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  String? next,  String? previous,  int unreadCount,  List<AppNotification> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPage() when $default != null:
return $default(_that.count,_that.next,_that.previous,_that.unreadCount,_that.results);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  String? next,  String? previous,  int unreadCount,  List<AppNotification> results)  $default,) {final _that = this;
switch (_that) {
case _NotificationPage():
return $default(_that.count,_that.next,_that.previous,_that.unreadCount,_that.results);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  String? next,  String? previous,  int unreadCount,  List<AppNotification> results)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPage() when $default != null:
return $default(_that.count,_that.next,_that.previous,_that.unreadCount,_that.results);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _NotificationPage implements NotificationPage {
  const _NotificationPage({required this.count, required this.next, required this.previous, required this.unreadCount, required  List<AppNotification> results}): _results = results;
  factory _NotificationPage.fromJson(Map<String, dynamic> json) => _$NotificationPageFromJson(json);

@override final  int count;
@override final  String? next;
@override final  String? previous;
@override final  int unreadCount;
 final  List<AppNotification> _results;
@override List<AppNotification> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of NotificationPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPageCopyWith<_NotificationPage> get copyWith => __$NotificationPageCopyWithImpl<_NotificationPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPage&&(identical(other.count, count) || other.count == count)&&(identical(other.next, next) || other.next == next)&&(identical(other.previous, previous) || other.previous == previous)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other.results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count,next,previous,unreadCount,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'NotificationPage(count: $count, next: $next, previous: $previous, unreadCount: $unreadCount, results: $results)';
}


}

/// @nodoc
abstract mixin class _$NotificationPageCopyWith<$Res> implements $NotificationPageCopyWith<$Res> {
  factory _$NotificationPageCopyWith(_NotificationPage value, $Res Function(_NotificationPage) _then) = __$NotificationPageCopyWithImpl;
@override @useResult
$Res call({
 int count, String? next, String? previous, int unreadCount, List<AppNotification> results
});




}
/// @nodoc
class __$NotificationPageCopyWithImpl<$Res>
    implements _$NotificationPageCopyWith<$Res> {
  __$NotificationPageCopyWithImpl(this._self, this._then);

  final _NotificationPage _self;
  final $Res Function(_NotificationPage) _then;

/// Create a copy of NotificationPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? next = freezed,Object? previous = freezed,Object? unreadCount = null,Object? results = null,}) {
  return _then(_NotificationPage(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as String?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,
  ));
}


}


/// @nodoc
mixin _$AppNotification {

 int get id; String get type; String get title; String get body; NotificationTarget? get target; DateTime get createdAt; DateTime? get readAt;
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationCopyWith<AppNotification> get copyWith => _$AppNotificationCopyWithImpl<AppNotification>(this as AppNotification, _$identity);

  /// Serializes this AppNotification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppNotification;
  return Object.hash(runtimeType,_this.id,_this.type,_this.title,_this.body,_this.target,_this.createdAt,_this.readAt);
}

@override
String toString() {
  final _this = this as AppNotification;
  return 'AppNotification(id: ${_this.id}, type: ${_this.type}, title: ${_this.title}, body: ${_this.body}, target: ${_this.target}, createdAt: ${_this.createdAt}, readAt: ${_this.readAt})';
}


}

/// @nodoc
abstract mixin class $AppNotificationCopyWith<$Res>  {
  factory $AppNotificationCopyWith(AppNotification value, $Res Function(AppNotification) _then) = _$AppNotificationCopyWithImpl;
@useResult
$Res call({
 int id, String type, String title, String body, NotificationTarget? target, DateTime createdAt, DateTime? readAt
});


$NotificationTargetCopyWith<$Res>? get target;

}
/// @nodoc
class _$AppNotificationCopyWithImpl<$Res>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._self, this._then);

  final AppNotification _self;
  final $Res Function(AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? target = freezed,Object? createdAt = null,Object? readAt = freezed,}) {
  return _then(AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NotificationTarget?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $NotificationTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppNotification].
extension AppNotificationPatterns on AppNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotification value)  $default,){
final _that = this;
switch (_that) {
case _AppNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotification value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String type,  String title,  String body,  NotificationTarget? target,  DateTime createdAt,  DateTime? readAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.target,_that.createdAt,_that.readAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String type,  String title,  String body,  NotificationTarget? target,  DateTime createdAt,  DateTime? readAt)  $default,) {final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that.id,_that.type,_that.title,_that.body,_that.target,_that.createdAt,_that.readAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String type,  String title,  String body,  NotificationTarget? target,  DateTime createdAt,  DateTime? readAt)?  $default,) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.target,_that.createdAt,_that.readAt);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _AppNotification implements AppNotification {
  const _AppNotification({required this.id, required this.type, required this.title, required this.body, required this.target, required this.createdAt, required this.readAt});
  factory _AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);

@override final  int id;
@override final  String type;
@override final  String title;
@override final  String body;
@override final  NotificationTarget? target;
@override final  DateTime createdAt;
@override final  DateTime? readAt;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationCopyWith<_AppNotification> get copyWith => __$AppNotificationCopyWithImpl<_AppNotification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppNotificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.target, target) || other.target == target)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.readAt, readAt) || other.readAt == readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,title,body,target,createdAt,readAt);
}

@override
String toString() {
    return 'AppNotification(id: $id, type: $type, title: $title, body: $body, target: $target, createdAt: $createdAt, readAt: $readAt)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationCopyWith<$Res> implements $AppNotificationCopyWith<$Res> {
  factory _$AppNotificationCopyWith(_AppNotification value, $Res Function(_AppNotification) _then) = __$AppNotificationCopyWithImpl;
@override @useResult
$Res call({
 int id, String type, String title, String body, NotificationTarget? target, DateTime createdAt, DateTime? readAt
});


@override $NotificationTargetCopyWith<$Res>? get target;

}
/// @nodoc
class __$AppNotificationCopyWithImpl<$Res>
    implements _$AppNotificationCopyWith<$Res> {
  __$AppNotificationCopyWithImpl(this._self, this._then);

  final _AppNotification _self;
  final $Res Function(_AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? target = freezed,Object? createdAt = null,Object? readAt = freezed,}) {
  return _then(_AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as NotificationTarget?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotificationTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $NotificationTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// @nodoc
mixin _$NotificationTarget {

 String get kind; int get objectId;
/// Create a copy of NotificationTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationTargetCopyWith<NotificationTarget> get copyWith => _$NotificationTargetCopyWithImpl<NotificationTarget>(this as NotificationTarget, _$identity);

  /// Serializes this NotificationTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationTarget&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.objectId, _this.objectId) || other.objectId == _this.objectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationTarget;
  return Object.hash(runtimeType,_this.kind,_this.objectId);
}

@override
String toString() {
  final _this = this as NotificationTarget;
  return 'NotificationTarget(kind: ${_this.kind}, objectId: ${_this.objectId})';
}


}

/// @nodoc
abstract mixin class $NotificationTargetCopyWith<$Res>  {
  factory $NotificationTargetCopyWith(NotificationTarget value, $Res Function(NotificationTarget) _then) = _$NotificationTargetCopyWithImpl;
@useResult
$Res call({
 String kind, int objectId
});




}
/// @nodoc
class _$NotificationTargetCopyWithImpl<$Res>
    implements $NotificationTargetCopyWith<$Res> {
  _$NotificationTargetCopyWithImpl(this._self, this._then);

  final NotificationTarget _self;
  final $Res Function(NotificationTarget) _then;

/// Create a copy of NotificationTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? objectId = null,}) {
  return _then(NotificationTarget(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,objectId: null == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationTarget].
extension NotificationTargetPatterns on NotificationTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationTarget value)  $default,){
final _that = this;
switch (_that) {
case _NotificationTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationTarget value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  int objectId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationTarget() when $default != null:
return $default(_that.kind,_that.objectId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  int objectId)  $default,) {final _that = this;
switch (_that) {
case _NotificationTarget():
return $default(_that.kind,_that.objectId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  int objectId)?  $default,) {final _that = this;
switch (_that) {
case _NotificationTarget() when $default != null:
return $default(_that.kind,_that.objectId);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _NotificationTarget implements NotificationTarget {
  const _NotificationTarget({required this.kind, required this.objectId});
  factory _NotificationTarget.fromJson(Map<String, dynamic> json) => _$NotificationTargetFromJson(json);

@override final  String kind;
@override final  int objectId;

/// Create a copy of NotificationTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationTargetCopyWith<_NotificationTarget> get copyWith => __$NotificationTargetCopyWithImpl<_NotificationTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationTarget&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.objectId, objectId) || other.objectId == objectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,objectId);
}

@override
String toString() {
    return 'NotificationTarget(kind: $kind, objectId: $objectId)';
}


}

/// @nodoc
abstract mixin class _$NotificationTargetCopyWith<$Res> implements $NotificationTargetCopyWith<$Res> {
  factory _$NotificationTargetCopyWith(_NotificationTarget value, $Res Function(_NotificationTarget) _then) = __$NotificationTargetCopyWithImpl;
@override @useResult
$Res call({
 String kind, int objectId
});




}
/// @nodoc
class __$NotificationTargetCopyWithImpl<$Res>
    implements _$NotificationTargetCopyWith<$Res> {
  __$NotificationTargetCopyWithImpl(this._self, this._then);

  final _NotificationTarget _self;
  final $Res Function(_NotificationTarget) _then;

/// Create a copy of NotificationTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? objectId = null,}) {
  return _then(_NotificationTarget(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,objectId: null == objectId ? _self.objectId : objectId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MarkReadRequest {

 List<int>? get ids; bool? get all;
/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkReadRequestCopyWith<MarkReadRequest> get copyWith => _$MarkReadRequestCopyWithImpl<MarkReadRequest>(this as MarkReadRequest, _$identity);

  /// Serializes this MarkReadRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarkReadRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkReadRequest&&const DeepCollectionEquality().equals(other.ids, _this.ids)&&(identical(other.all, _this.all) || other.all == _this.all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarkReadRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.ids),_this.all);
}

@override
String toString() {
  final _this = this as MarkReadRequest;
  return 'MarkReadRequest(ids: ${_this.ids}, all: ${_this.all})';
}


}

/// @nodoc
abstract mixin class $MarkReadRequestCopyWith<$Res>  {
  factory $MarkReadRequestCopyWith(MarkReadRequest value, $Res Function(MarkReadRequest) _then) = _$MarkReadRequestCopyWithImpl;
@useResult
$Res call({
 List<int>? ids, bool? all
});




}
/// @nodoc
class _$MarkReadRequestCopyWithImpl<$Res>
    implements $MarkReadRequestCopyWith<$Res> {
  _$MarkReadRequestCopyWithImpl(this._self, this._then);

  final MarkReadRequest _self;
  final $Res Function(MarkReadRequest) _then;

/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ids = freezed,Object? all = freezed,}) {
  return _then(MarkReadRequest(
ids: freezed == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as List<int>?,all: freezed == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkReadRequest].
extension MarkReadRequestPatterns on MarkReadRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkReadRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkReadRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkReadRequest value)  $default,){
final _that = this;
switch (_that) {
case _MarkReadRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkReadRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MarkReadRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<int>? ids,  bool? all)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkReadRequest() when $default != null:
return $default(_that.ids,_that.all);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<int>? ids,  bool? all)  $default,) {final _that = this;
switch (_that) {
case _MarkReadRequest():
return $default(_that.ids,_that.all);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<int>? ids,  bool? all)?  $default,) {final _that = this;
switch (_that) {
case _MarkReadRequest() when $default != null:
return $default(_that.ids,_that.all);case _:
  return null;

}
}

}

/// @nodoc

@requestJson
class _MarkReadRequest implements MarkReadRequest {
  const _MarkReadRequest({ List<int>? ids, this.all}): _ids = ids;
  factory _MarkReadRequest.fromJson(Map<String, dynamic> json) => _$MarkReadRequestFromJson(json);

 final  List<int>? _ids;
@override List<int>? get ids {
  final value = _ids;
  if (value == null) return null;
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  bool? all;

/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkReadRequestCopyWith<_MarkReadRequest> get copyWith => __$MarkReadRequestCopyWithImpl<_MarkReadRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarkReadRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkReadRequest&&const DeepCollectionEquality().equals(other.ids, _ids)&&(identical(other.all, all) || other.all == all));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids),all);
}

@override
String toString() {
    return 'MarkReadRequest(ids: $ids, all: $all)';
}


}

/// @nodoc
abstract mixin class _$MarkReadRequestCopyWith<$Res> implements $MarkReadRequestCopyWith<$Res> {
  factory _$MarkReadRequestCopyWith(_MarkReadRequest value, $Res Function(_MarkReadRequest) _then) = __$MarkReadRequestCopyWithImpl;
@override @useResult
$Res call({
 List<int>? ids, bool? all
});




}
/// @nodoc
class __$MarkReadRequestCopyWithImpl<$Res>
    implements _$MarkReadRequestCopyWith<$Res> {
  __$MarkReadRequestCopyWithImpl(this._self, this._then);

  final _MarkReadRequest _self;
  final $Res Function(_MarkReadRequest) _then;

/// Create a copy of MarkReadRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ids = freezed,Object? all = freezed,}) {
  return _then(_MarkReadRequest(
ids: freezed == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<int>?,all: freezed == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$MarkReadResponse {

 int get marked; int get unreadCount;
/// Create a copy of MarkReadResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkReadResponseCopyWith<MarkReadResponse> get copyWith => _$MarkReadResponseCopyWithImpl<MarkReadResponse>(this as MarkReadResponse, _$identity);

  /// Serializes this MarkReadResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarkReadResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkReadResponse&&(identical(other.marked, _this.marked) || other.marked == _this.marked)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarkReadResponse;
  return Object.hash(runtimeType,_this.marked,_this.unreadCount);
}

@override
String toString() {
  final _this = this as MarkReadResponse;
  return 'MarkReadResponse(marked: ${_this.marked}, unreadCount: ${_this.unreadCount})';
}


}

/// @nodoc
abstract mixin class $MarkReadResponseCopyWith<$Res>  {
  factory $MarkReadResponseCopyWith(MarkReadResponse value, $Res Function(MarkReadResponse) _then) = _$MarkReadResponseCopyWithImpl;
@useResult
$Res call({
 int marked, int unreadCount
});




}
/// @nodoc
class _$MarkReadResponseCopyWithImpl<$Res>
    implements $MarkReadResponseCopyWith<$Res> {
  _$MarkReadResponseCopyWithImpl(this._self, this._then);

  final MarkReadResponse _self;
  final $Res Function(MarkReadResponse) _then;

/// Create a copy of MarkReadResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marked = null,Object? unreadCount = null,}) {
  return _then(MarkReadResponse(
marked: null == marked ? _self.marked : marked // ignore: cast_nullable_to_non_nullable
as int,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkReadResponse].
extension MarkReadResponsePatterns on MarkReadResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkReadResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkReadResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkReadResponse value)  $default,){
final _that = this;
switch (_that) {
case _MarkReadResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkReadResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MarkReadResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int marked,  int unreadCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkReadResponse() when $default != null:
return $default(_that.marked,_that.unreadCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int marked,  int unreadCount)  $default,) {final _that = this;
switch (_that) {
case _MarkReadResponse():
return $default(_that.marked,_that.unreadCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int marked,  int unreadCount)?  $default,) {final _that = this;
switch (_that) {
case _MarkReadResponse() when $default != null:
return $default(_that.marked,_that.unreadCount);case _:
  return null;

}
}

}

/// @nodoc

@apiJson
class _MarkReadResponse implements MarkReadResponse {
  const _MarkReadResponse({required this.marked, required this.unreadCount});
  factory _MarkReadResponse.fromJson(Map<String, dynamic> json) => _$MarkReadResponseFromJson(json);

@override final  int marked;
@override final  int unreadCount;

/// Create a copy of MarkReadResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkReadResponseCopyWith<_MarkReadResponse> get copyWith => __$MarkReadResponseCopyWithImpl<_MarkReadResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarkReadResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkReadResponse&&(identical(other.marked, marked) || other.marked == marked)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,marked,unreadCount);
}

@override
String toString() {
    return 'MarkReadResponse(marked: $marked, unreadCount: $unreadCount)';
}


}

/// @nodoc
abstract mixin class _$MarkReadResponseCopyWith<$Res> implements $MarkReadResponseCopyWith<$Res> {
  factory _$MarkReadResponseCopyWith(_MarkReadResponse value, $Res Function(_MarkReadResponse) _then) = __$MarkReadResponseCopyWithImpl;
@override @useResult
$Res call({
 int marked, int unreadCount
});




}
/// @nodoc
class __$MarkReadResponseCopyWithImpl<$Res>
    implements _$MarkReadResponseCopyWith<$Res> {
  __$MarkReadResponseCopyWithImpl(this._self, this._then);

  final _MarkReadResponse _self;
  final $Res Function(_MarkReadResponse) _then;

/// Create a copy of MarkReadResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marked = null,Object? unreadCount = null,}) {
  return _then(_MarkReadResponse(
marked: null == marked ? _self.marked : marked // ignore: cast_nullable_to_non_nullable
as int,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
