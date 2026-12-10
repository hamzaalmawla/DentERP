// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_config.dart';

part 'notifications.freezed.dart';
part 'notifications.g.dart';

/// `NotificationPage`: GET /notifications/.
@freezed
abstract class NotificationPage with _$NotificationPage {
  @apiJson
  const factory NotificationPage({
    required int count,
    required String? next,
    required String? previous,
    required int unreadCount,
    required List<AppNotification> results,
  }) = _NotificationPage;

  factory NotificationPage.fromJson(Map<String, dynamic> json) =>
      _$NotificationPageFromJson(json);
}

/// `Notification`.
@freezed
abstract class AppNotification with _$AppNotification {
  @apiJson
  const factory AppNotification({
    required int id,
    required String type,
    required String title,
    required String body,
    required NotificationTarget? target,
    required DateTime createdAt,
    required DateTime? readAt,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);
}

/// `NotificationTarget`.
@freezed
abstract class NotificationTarget with _$NotificationTarget {
  @apiJson
  const factory NotificationTarget({
    required String kind,
    required int objectId,
  }) = _NotificationTarget;

  factory NotificationTarget.fromJson(Map<String, dynamic> json) =>
      _$NotificationTargetFromJson(json);
}

/// `MarkReadRequestRequest`: POST /notifications/read/ body: ids, or all.
@freezed
abstract class MarkReadRequest with _$MarkReadRequest {
  @requestJson
  const factory MarkReadRequest({List<int>? ids, bool? all}) = _MarkReadRequest;

  factory MarkReadRequest.fromJson(Map<String, dynamic> json) =>
      _$MarkReadRequestFromJson(json);
}

/// `MarkReadResponse`: POST /notifications/read/.
@freezed
abstract class MarkReadResponse with _$MarkReadResponse {
  @apiJson
  const factory MarkReadResponse({
    required int marked,
    required int unreadCount,
  }) = _MarkReadResponse;

  factory MarkReadResponse.fromJson(Map<String, dynamic> json) =>
      _$MarkReadResponseFromJson(json);
}
