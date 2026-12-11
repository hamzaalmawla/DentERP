import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/router/active_role.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'notifications_harness.dart';

void main() {
  test('test_st14_list_loads_newest_first_with_unread_count', () async {
    final repository = FakeNotificationsRepository([
      notification(3),
      notification(2, read: true),
      notification(1),
    ]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);

    expect(container.read(notificationsViewModelProvider).loading, isTrue);
    await settle();

    final state = container.read(notificationsViewModelProvider);
    expect(state.loading, isFalse);
    expect(state.items.map((n) => n.id), [3, 2, 1]);
    expect(state.unreadCount, 2);
    expect(state.hasMore, isFalse);
    expect(repository.pagesLoaded, [1]);
  });

  test('test_us24_unread_badge_count', () async {
    final repository = FakeNotificationsRepository([
      for (var id = 30; id > 0; id--) notification(id, read: id.isEven),
    ]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);

    expect(container.read(unreadNotificationsCountProvider), 0);
    await settle();
    // The server's count covers every page, not only the first one loaded.
    expect(container.read(notificationsViewModelProvider).items, hasLength(20));
    expect(container.read(unreadNotificationsCountProvider), 15);

    await container.read(notificationsViewModelProvider.notifier).markAllRead();
    expect(container.read(unreadNotificationsCountProvider), 0);
  });

  test('test_us24_badge_is_zero_and_nothing_loads_when_logged_out', () async {
    final repository = FakeNotificationsRepository([notification(1)]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();
    expect(container.read(unreadNotificationsCountProvider), 1);

    (container.read(authSessionProvider.notifier) as FakeSession).set(const AuthLoggedOut());
    await settle();
    expect(container.read(unreadNotificationsCountProvider), 0);
    expect(container.read(notificationsViewModelProvider).items, isEmpty);
    expect(repository.pagesLoaded, [1]);
  });

  test('test_st14_load_more_appends_the_next_page', () async {
    final repository = FakeNotificationsRepository([
      for (var id = 25; id > 0; id--) notification(id),
    ]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();
    expect(container.read(notificationsViewModelProvider).hasMore, isTrue);

    final viewModel = container.read(notificationsViewModelProvider.notifier);
    await viewModel.loadMore();
    final state = container.read(notificationsViewModelProvider);
    expect(state.items, hasLength(25));
    expect(state.items.first.id, 25);
    expect(state.items.last.id, 1);
    expect(state.hasMore, isFalse);

    await viewModel.loadMore(); // nothing left
    expect(repository.pagesLoaded, [1, 2]);
  });

  test('test_st14_load_failure_shows_error_then_retry_loads', () async {
    final repository = FakeNotificationsRepository([notification(1)])
      ..failure = const ApiError(code: 'network_error');
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();

    var state = container.read(notificationsViewModelProvider);
    expect(state.error, isA<ApiError>());
    expect(state.items, isEmpty);

    repository.failure = null;
    await container.read(notificationsViewModelProvider.notifier).refresh();
    state = container.read(notificationsViewModelProvider);
    expect(state.error, isNull);
    expect(state.items, hasLength(1));
  });

  test('test_st14_mark_read_single', () async {
    final repository = FakeNotificationsRepository([notification(2), notification(1)]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();

    final viewModel = container.read(notificationsViewModelProvider.notifier);
    await viewModel.markRead(container.read(notificationsViewModelProvider).items.last);

    final state = container.read(notificationsViewModelProvider);
    expect(repository.markedIds, [
      [1],
    ]);
    expect(state.items.firstWhere((n) => n.id == 1).readAt, isNotNull);
    expect(state.items.firstWhere((n) => n.id == 2).readAt, isNull);
    expect(state.unreadCount, 1);

    // Already read: no second request.
    await viewModel.markRead(state.items.last);
    expect(repository.markedIds, hasLength(1));
  });

  test('test_st14_mark_all_read', () async {
    final repository = FakeNotificationsRepository([
      notification(3),
      notification(2, read: true),
      notification(1),
    ]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();

    final viewModel = container.read(notificationsViewModelProvider.notifier);
    await viewModel.markAllRead();
    final state = container.read(notificationsViewModelProvider);
    expect(repository.markedAll, 1);
    expect(state.items.every((n) => n.readAt != null), isTrue);
    expect(state.unreadCount, 0);

    await viewModel.markAllRead(); // nothing unread: no request
    expect(repository.markedAll, 1);
  });

  test('test_st14_mark_read_failure_keeps_the_item_unread', () async {
    final repository = FakeNotificationsRepository([notification(1)]);
    final container = notificationsContainer(repository);
    addTearDown(container.dispose);
    await settle();

    repository.failure = const ApiError(code: 'network_error');
    final viewModel = container.read(notificationsViewModelProvider.notifier);
    await viewModel.markRead(container.read(notificationsViewModelProvider).items.single);
    var state = container.read(notificationsViewModelProvider);
    expect(state.items.single.readAt, isNull);
    expect(state.unreadCount, 1);
    expect(state.actionError?.code, 'network_error');

    await viewModel.markAllRead();
    state = container.read(notificationsViewModelProvider);
    expect(state.unreadCount, 1);

    viewModel.clearActionError();
    expect(container.read(notificationsViewModelProvider).actionError, isNull);
  });

  test('test_us24_open_goes_to_target_and_marks_read', () async {
    final navigator = FakeNavigator()..known.add('${StudentRoutes.workCards}/cases/8');
    final repository = FakeNotificationsRepository([notification(1, target: 'case:8')]);
    final container = notificationsContainer(repository, navigator: navigator);
    addTearDown(container.dispose);
    await settle();

    await container
        .read(notificationsViewModelProvider.notifier)
        .open(container.read(notificationsViewModelProvider).items.single);
    expect(navigator.visited, ['${StudentRoutes.workCards}/cases/8']);
    expect(repository.markedIds, [
      [1],
    ]);
    expect(container.read(unreadNotificationsCountProvider), 0);
  });

  test('test_us24_open_follows_the_active_role', () async {
    final navigator = FakeNavigator()..known.add('${SupervisorRoutes.referrals}/4');
    final repository = FakeNotificationsRepository([notification(1, target: 'referral:4')]);
    final container = notificationsContainer(
      repository,
      navigator: navigator,
      role: Role.supervisor,
    );
    addTearDown(container.dispose);
    await settle();
    expect(container.read(activeAppRoleProvider), Role.supervisor);

    await container
        .read(notificationsViewModelProvider.notifier)
        .open(container.read(notificationsViewModelProvider).items.single);
    expect(navigator.visited, ['${SupervisorRoutes.referrals}/4']);
  });
}
