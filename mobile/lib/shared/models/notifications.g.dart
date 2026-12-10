// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationPage _$NotificationPageFromJson(Map<String, dynamic> json) =>
    _NotificationPage(
      count: (json['count'] as num).toInt(),
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      unreadCount: (json['unread_count'] as num).toInt(),
      results: (json['results'] as List<dynamic>)
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NotificationPageToJson(_NotificationPage instance) =>
    <String, dynamic>{
      'count': instance.count,
      'next': instance.next,
      'previous': instance.previous,
      'unread_count': instance.unreadCount,
      'results': instance.results.map((e) => e.toJson()).toList(),
    };

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    _AppNotification(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      target: json['target'] == null
          ? null
          : NotificationTarget.fromJson(json['target'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] == null
          ? null
          : DateTime.parse(json['read_at'] as String),
    );

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'title': instance.title,
      'body': instance.body,
      'target': instance.target?.toJson(),
      'created_at': instance.createdAt.toIso8601String(),
      'read_at': instance.readAt?.toIso8601String(),
    };

_NotificationTarget _$NotificationTargetFromJson(Map<String, dynamic> json) =>
    _NotificationTarget(
      kind: json['kind'] as String,
      objectId: (json['object_id'] as num).toInt(),
    );

Map<String, dynamic> _$NotificationTargetToJson(_NotificationTarget instance) =>
    <String, dynamic>{'kind': instance.kind, 'object_id': instance.objectId};

_MarkReadRequest _$MarkReadRequestFromJson(Map<String, dynamic> json) =>
    _MarkReadRequest(
      ids: (json['ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      all: json['all'] as bool?,
    );

Map<String, dynamic> _$MarkReadRequestToJson(_MarkReadRequest instance) =>
    <String, dynamic>{'ids': ?instance.ids, 'all': ?instance.all};

_MarkReadResponse _$MarkReadResponseFromJson(Map<String, dynamic> json) =>
    _MarkReadResponse(
      marked: (json['marked'] as num).toInt(),
      unreadCount: (json['unread_count'] as num).toInt(),
    );

Map<String, dynamic> _$MarkReadResponseToJson(_MarkReadResponse instance) =>
    <String, dynamic>{
      'marked': instance.marked,
      'unread_count': instance.unreadCount,
    };
