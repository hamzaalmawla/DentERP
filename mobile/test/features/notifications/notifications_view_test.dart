import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/notifications/view/notifications_badge.dart';
import 'package:spu_dental/features/notifications/view/notifications_tab.dart';
import 'package:spu_dental/features/notifications/view/notifications_view.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../shared/text/drawn_order.dart';
import 'notifications_harness.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<ProviderContainer> pump(
    WidgetTester tester,
    FakeNotificationsRepository repository, {
    FakeNavigator? navigator,
    Locale locale = const Locale('ar'),
    Widget child = const NotificationsView(),
  }) async {
    final container = notificationsContainer(repository, navigator: navigator);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('test_st14_list_shows_newest_first_in_arabic_rtl', (tester) async {
    await pump(
      tester,
      FakeNotificationsRepository([
        notification(2, title: 'خطوة مقبولة'),
        notification(1, read: true, title: 'تشخيص مقبول'),
      ]),
    );

    expect(find.text(ar.navNotifications), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(NotificationsView))), TextDirection.rtl);
    final newer = tester.getTopLeft(find.text('خطوة مقبولة'));
    final older = tester.getTopLeft(find.text('تشخيص مقبول'));
    expect(newer.dy, lessThan(older.dy));
    // One unread item: one unread mark.
    expect(find.byKey(const ValueKey('notifications.unread.2')), findsOneWidget);
    expect(find.byKey(const ValueKey('notifications.unread.1')), findsNothing);
  });

  testWidgets('test_nfr08_file_number_in_a_notification_is_drawn_in_order', (tester) async {
    await pump(
      tester,
      FakeNotificationsRepository([
        notification(1, body: 'نُقل المريض ذو الملف 2026-000013 إلى طالب آخر: سفر'),
      ]),
    );

    expectFileNumberDrawnInOrderOn(tester, find.textContaining('2026-000013'), '2026-000013');
  });

  testWidgets('test_us24_tap_opens_target_and_marks_read', (tester) async {
    final navigator = FakeNavigator()..known.add('${StudentRoutes.workCards}/cases/7');
    final repository = FakeNotificationsRepository([notification(1, target: 'case:7')]);
    final container = await pump(tester, repository, navigator: navigator);

    await tester.tap(find.text('Step approved'));
    await tester.pumpAndSettle();

    expect(navigator.visited, ['${StudentRoutes.workCards}/cases/7']);
    expect(repository.markedIds, [
      [1],
    ]);
    expect(container.read(unreadNotificationsCountProvider), 0);
    expect(find.byKey(const ValueKey('notifications.unread.1')), findsNothing);
  });

  testWidgets('test_st14_mark_all_read_button', (tester) async {
    final repository = FakeNotificationsRepository([notification(2), notification(1)]);
    await pump(tester, repository, locale: const Locale('en'));

    await tester.tap(find.byTooltip(en.notificationsMarkAllRead));
    await tester.pumpAndSettle();

    expect(repository.markedAll, 1);
    expect(find.byKey(const ValueKey('notifications.unread.2')), findsNothing);
    // Nothing unread: the button is off.
    final button = tester.widget<IconButton>(find.byKey(const ValueKey('notifications.markAll')));
    expect(button.onPressed, isNull);
  });

  testWidgets('test_st14_empty_list_message', (tester) async {
    await pump(tester, FakeNotificationsRepository([]));
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text(ar.notificationsEmpty), findsOneWidget);
  });

  testWidgets('test_st14_load_error_shows_message_and_retries', (tester) async {
    final repository = FakeNotificationsRepository([notification(1)])
      ..failure = const ApiError(code: 'network_error');
    await pump(tester, repository);
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text(ar.apiErrorNetworkError), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Step approved'), findsOneWidget);
  });

  testWidgets('test_st14_mark_read_failure_shows_snack_bar', (tester) async {
    final repository = FakeNotificationsRepository([notification(1)]);
    await pump(tester, repository, locale: const Locale('en'));

    repository.failure = const ApiError(code: 'network_error');
    await tester.tap(find.byTooltip(en.notificationsMarkAllRead));
    await tester.pumpAndSettle();
    expect(find.text(en.apiErrorNetworkError), findsOneWidget);
  });

  testWidgets('test_st14_scrolling_to_the_end_loads_the_next_page', (tester) async {
    final repository = FakeNotificationsRepository([
      for (var id = 25; id > 0; id--) notification(id, title: 'n$id'),
    ]);
    await pump(tester, repository);

    await tester.scrollUntilVisible(find.text('n1'), 300);
    await tester.pumpAndSettle();
    expect(repository.pagesLoaded, [1, 2]);
    expect(find.text('n1'), findsOneWidget);
  });

  testWidgets('test_us24_badge_shows_unread_count', (tester) async {
    final repository = FakeNotificationsRepository([
      for (var id = 120; id > 0; id--) notification(id),
    ]);
    final container = await pump(
      tester,
      repository,
      child: const Scaffold(body: NotificationsBadge(child: Icon(Icons.notifications_outlined))),
    );
    expect(find.text('99+'), findsOneWidget);

    await container.read(notificationsViewModelProvider.notifier).markAllRead();
    await tester.pumpAndSettle();
    expect(find.text('99+'), findsNothing);
    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.isLabelVisible, isFalse);
  });

  testWidgets('test_us24_badge_shows_small_counts_as_is', (tester) async {
    await pump(
      tester,
      FakeNotificationsRepository([notification(3), notification(2), notification(1)]),
      child: const Scaffold(body: NotificationsBadge(child: Icon(Icons.notifications_outlined))),
    );
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('test_us24_notifications_tab_builds_the_list', (tester) async {
    final tab = notificationsRoleTab(StudentRoutes.notifications);
    expect(tab.path, StudentRoutes.notifications);
    expect(tab.label(ar), ar.navNotifications);
    await pump(
      tester,
      FakeNotificationsRepository([notification(1)]),
      child: Builder(builder: (context) => tab.builder(context, _NoState())),
    );
    expect(find.byType(NotificationsView), findsOneWidget);
  });
}

class _NoState extends Fake implements GoRouterState {}
