import '../../../core/api/api_client.dart';
import '../../../shared/models/notifications.dart';

/// The notifications endpoints (port): the user's own notifications only.
abstract interface class NotificationsRepository {
  /// Notifications asked for per page (the API allows at most 100).
  static const int pageSize = 20;

  /// One page of `GET notifications/`, newest first, with the unread count of every page.
  Future<NotificationPage> page(int page);

  /// Marks [ids] as read; answers the new unread count.
  Future<MarkReadResponse> markRead(List<int> ids);

  /// Marks every notification of the user as read.
  Future<MarkReadResponse> markAllRead();
}

/// [NotificationsRepository] over the API. Every failure is thrown as an `ApiError`.
class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this._api);

  final ApiClient _api;

  @override
  Future<NotificationPage> page(int page) async => NotificationPage.fromJson(
    (await _api.get(
          'notifications/',
          query: <String, Object?>{'page': page, 'page_size': NotificationsRepository.pageSize},
        ))!
        as Map<String, dynamic>,
  );

  @override
  Future<MarkReadResponse> markRead(List<int> ids) =>
      _markRead(MarkReadRequest(ids: List.unmodifiable(ids)));

  @override
  Future<MarkReadResponse> markAllRead() => _markRead(const MarkReadRequest(all: true));

  Future<MarkReadResponse> _markRead(MarkReadRequest request) async => MarkReadResponse.fromJson(
    (await _api.post('notifications/read/', data: request.toJson()))! as Map<String, dynamic>,
  );
}
