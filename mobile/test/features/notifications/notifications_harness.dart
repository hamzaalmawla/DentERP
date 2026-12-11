import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/router/active_role.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/notifications/model/notification_push.dart';
import 'package:spu_dental/features/notifications/model/notification_target.dart';
import 'package:spu_dental/features/notifications/model/notifications_repository.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/notifications.dart';

/// A session that starts in [initial] and can be moved with [set].
class FakeSession extends AuthSessionController {
  FakeSession(this.initial);

  final AuthSession initial;

  @override
  AuthSession build() => initial;

  void set(AuthSession session) => state = session;

  @override
  Future<void> logout() async => state = const AuthLoggedOut();
}

/// One notification as the API sends it.
AppNotification notification(
  int id, {
  bool read = false,
  String? target = 'case:1',
  String title = 'Step approved',
  String body = 'Your supervisor approved the step.',
}) {
  final ref = target?.split(':');
  return AppNotification(
    id: id,
    type: 'step_approved',
    title: title,
    body: body,
    target: ref == null ? null : NotificationTarget(kind: ref[0], objectId: int.parse(ref[1])),
    createdAt: DateTime.utc(2026, 12, 12, 9, id),
    readAt: read ? DateTime.utc(2026, 12, 12, 10) : null,
  );
}

/// An in-memory notifications API: [items] newest first, [pageSize] per page.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository(List<AppNotification> items, {this.pageSize = 20})
    : items = List.of(items);

  List<AppNotification> items;
  final int pageSize;

  /// Thrown by the next calls while set.
  ApiError? failure;
  final List<int> pagesLoaded = [];
  final List<List<int>> markedIds = [];
  int markedAll = 0;

  int get unread => items.where((n) => n.readAt == null).length;

  @override
  Future<NotificationPage> page(int page) async {
    if (failure case final error?) throw error;
    pagesLoaded.add(page);
    final start = (page - 1) * pageSize;
    final slice = items.skip(start).take(pageSize).toList();
    final more = start + pageSize < items.length;
    return NotificationPage(
      count: items.length,
      next: more ? 'notifications/?page=${page + 1}' : null,
      previous: page > 1 ? 'notifications/?page=${page - 1}' : null,
      unreadCount: unread,
      results: slice,
    );
  }

  @override
  Future<MarkReadResponse> markRead(List<int> ids) async {
    if (failure case final error?) throw error;
    markedIds.add(ids);
    final before = unread;
    items = [
      for (final n in items)
        ids.contains(n.id) && n.readAt == null
            ? n.copyWith(readAt: DateTime.utc(2026, 12, 12, 11))
            : n,
    ];
    return MarkReadResponse(marked: before - unread, unreadCount: unread);
  }

  @override
  Future<MarkReadResponse> markAllRead() async {
    if (failure case final error?) throw error;
    markedAll++;
    final marked = unread;
    items = [for (final n in items) n.readAt == null ? n.copyWith(readAt: DateTime.utc(2026)) : n];
    return MarkReadResponse(marked: marked, unreadCount: 0);
  }
}

/// A push service the test drives.
class FakePushMessages implements PushMessages {
  FakePushMessages({this.launch});

  final PushMessage? launch;
  final StreamController<PushMessage> _received = StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _opened = StreamController<PushMessage>.broadcast();
  int permissionRequests = 0;

  void receive(PushMessage message) => _received.add(message);
  void openFromTray(PushMessage message) => _opened.add(message);

  Future<void> close() async {
    await _received.close();
    await _opened.close();
  }

  @override
  Stream<PushMessage> get received => _received.stream;

  @override
  Stream<PushMessage> get opened => _opened.stream;

  @override
  Future<PushMessage?> initial() async => launch;

  @override
  Future<void> requestPermission() async => permissionRequests++;
}

/// The phone's notification tray, as the test sees it.
class FakeLocalNotifier implements LocalNotifier {
  FakeLocalNotifier({this.launch});

  final String? launch;
  final List<PushMessage> shown = [];
  final StreamController<String?> _taps = StreamController<String?>.broadcast();
  bool started = false;

  void tap(String? payload) => _taps.add(payload);

  Future<void> close() => _taps.close();

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> show(PushMessage message) async => shown.add(message);

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async => launch;
}

/// The overrides of a notifications test: the fake API, session, navigator and push.
List<Override> notificationsOverrides({
  required FakeNotificationsRepository repository,
  required FakeNavigator navigator,
  AuthSession session = const AuthLoggedIn([Role.student]),
  PushMessages? push,
  LocalNotifier? local,
}) => [
  authSessionProvider.overrideWith(() => FakeSession(session)),
  notificationsRepositoryProvider.overrideWithValue(repository),
  notificationNavigatorProvider.overrideWithValue(navigator),
  pushMessagesProvider.overrideWithValue(push ?? FakePushMessages()),
  localNotifierProvider.overrideWithValue(local ?? FakeLocalNotifier()),
];

/// A container for [role] whose notifications come from [repository].
ProviderContainer notificationsContainer(
  FakeNotificationsRepository repository, {
  FakeNavigator? navigator,
  Role role = Role.student,
  PushMessages? push,
  LocalNotifier? local,
}) {
  final container = ProviderContainer(
    overrides: notificationsOverrides(
      repository: repository,
      navigator: navigator ?? FakeNavigator(),
      session: AuthLoggedIn([role]),
      push: push,
      local: local,
    ),
  );
  container.read(activeAppRoleProvider.notifier).select(role);
  // Like the badge on the Notifications tab, which watches the list for the app's life.
  container.listen(notificationsViewModelProvider, (_, _) {});
  return container;
}

/// Lets queued work finish.
Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// A router that knows the notifications tabs and the locations in [known].
class FakeNavigator implements NotificationNavigator {
  final Set<String> known = {
    StudentRoutes.notifications,
    SupervisorRoutes.notifications,
    MaintenanceRoutes.notifications,
  };
  final List<String> visited = [];

  @override
  bool canOpen(String location) => known.contains(location);

  @override
  void go(String location) => visited.add(location);
}
