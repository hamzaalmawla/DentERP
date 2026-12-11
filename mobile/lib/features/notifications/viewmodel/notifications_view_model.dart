import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../shared/models/notifications.dart';
import '../../auth/session/model/auth_session.dart';
import '../../auth/session/viewmodel/auth_session_controller.dart';
import '../model/notification_target.dart';
import '../model/notifications_repository.dart';
import 'notifications_providers.dart';

const Object _keep = Object();

/// What the notifications list shows.
class NotificationsState {
  const NotificationsState({
    this.items = const <AppNotification>[],
    this.unreadCount = 0,
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.nextPage,
    this.actionError,
  });

  /// The loaded notifications, newest first.
  final List<AppNotification> items;

  /// Unread notifications on every page (from the server), for the badge.
  final int unreadCount;

  /// The first page is loading.
  final bool loading;

  /// The next page is loading.
  final bool loadingMore;

  /// Why the first page could not be loaded.
  final Object? error;

  /// The page to load next; null when every page is loaded.
  final int? nextPage;

  /// A mark-as-read that failed, shown once.
  final ApiError? actionError;

  bool get hasMore => nextPage != null;

  NotificationsState copyWith({
    List<AppNotification>? items,
    int? unreadCount,
    bool? loading,
    bool? loadingMore,
    Object? error = _keep,
    Object? nextPage = _keep,
    Object? actionError = _keep,
  }) => NotificationsState(
    items: items ?? this.items,
    unreadCount: unreadCount ?? this.unreadCount,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    error: identical(error, _keep) ? this.error : error,
    nextPage: identical(nextPage, _keep) ? this.nextPage : nextPage as int?,
    actionError: identical(actionError, _keep) ? this.actionError : actionError as ApiError?,
  );
}

/// The Notifications tab of every app role (ST-14, SV-14, US-24): the user's notifications
/// newest first, mark one or all as read, and open a notification's target. Nothing is
/// loaded while logged out.
class NotificationsViewModel extends Notifier<NotificationsState> {
  NotificationsRepository get _repository => ref.read(notificationsRepositoryProvider);

  bool get _loggedIn => ref.read(authSessionProvider) is AuthLoggedIn;

  @override
  NotificationsState build() {
    if (ref.watch(authSessionProvider) is! AuthLoggedIn) return const NotificationsState();
    Future.microtask(refresh);
    return const NotificationsState(loading: true);
  }

  /// Loads the first page again (pull to refresh, retry, a new push).
  Future<void> refresh() async {
    if (!_loggedIn) return;
    state = state.copyWith(loading: state.items.isEmpty, error: null);
    try {
      final page = await _repository.page(1);
      if (!ref.mounted) return;
      state = state.copyWith(
        items: page.results,
        unreadCount: page.unreadCount,
        loading: false,
        error: null,
        nextPage: page.next == null ? null : 2,
      );
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: error);
    }
  }

  /// Loads the next page, if there is one.
  Future<void> loadMore() async {
    final next = state.nextPage;
    if (next == null || state.loading || state.loadingMore || !_loggedIn) return;
    state = state.copyWith(loadingMore: true);
    try {
      final page = await _repository.page(next);
      if (!ref.mounted) return;
      // Newer notifications push older ones to later pages: skip any already shown.
      final shown = {for (final item in state.items) item.id};
      state = state.copyWith(
        items: [...state.items, ...page.results.where((item) => !shown.contains(item.id))],
        unreadCount: page.unreadCount,
        loadingMore: false,
        nextPage: page.next == null ? null : next + 1,
      );
    } on ApiError catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingMore: false, actionError: error);
    }
  }

  /// Marks one notification as read; an already read one sends nothing.
  Future<void> markRead(AppNotification notification) async {
    if (notification.readAt != null) return;
    await _mark(() => _repository.markRead([notification.id]), {notification.id});
  }

  /// Marks every notification as read.
  Future<void> markAllRead() async {
    if (state.unreadCount == 0) return;
    await _mark(_repository.markAllRead, null);
  }

  /// Opens the notification's target and marks it as read.
  Future<void> open(AppNotification notification) async {
    ref.read(notificationOpenerProvider).open(TargetRef.fromApi(notification.target)?.encoded);
    await markRead(notification);
  }

  /// The failure message was shown.
  void clearActionError() => state = state.copyWith(actionError: null);

  /// [ids] null: every notification.
  Future<void> _mark(Future<MarkReadResponse> Function() request, Set<int>? ids) async {
    try {
      final answer = await request();
      if (!ref.mounted) return;
      final now = DateTime.now().toUtc();
      state = state.copyWith(
        items: [
          for (final item in state.items)
            item.readAt == null && (ids == null || ids.contains(item.id))
                ? item.copyWith(readAt: now)
                : item,
        ],
        unreadCount: answer.unreadCount,
      );
    } on ApiError catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(actionError: error);
    }
  }
}

final notificationsViewModelProvider = NotifierProvider<NotificationsViewModel, NotificationsState>(
  NotificationsViewModel.new,
);

/// The number of unread notifications, for the badge on the Notifications tab (US-24).
final unreadNotificationsCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsViewModelProvider.select((state) => state.unreadCount)),
);
