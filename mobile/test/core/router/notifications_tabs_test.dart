import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/router/app_router.dart';
import 'package:spu_dental/core/router/placeholder_tab.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/notifications/model/notification_push.dart';
import 'package:spu_dental/features/notifications/view/notifications_badge.dart';
import 'package:spu_dental/features/notifications/view/notifications_view.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';
import 'package:spu_dental/features/student/cases/view/case_view.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../features/notifications/notifications_harness.dart';
import '../../features/student/cases/cases_fixtures.dart' as cases;

/// The Notifications tab of every role (SYS-03, US-24) and the push messages handled while
/// the app runs (P2.4d).
void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late FakeNotificationsRepository repository;
  late FakePushMessages push;
  late FakeLocalNotifier local;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester, Role role) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeNotificationsRepository([
      notification(1),
      notification(2),
      notification(3),
      notification(4, read: true),
    ]);
    push = FakePushMessages();
    local = FakeLocalNotifier();
    addTearDown(push.close);
    addTearDown(local.close);
    container = ProviderContainer(
      overrides: [
        // The real router stays, so an opened push moves the app.
        authSessionProvider.overrideWith(
          () => FakeSession(AuthLoggedIn([role])),
        ),
        notificationsRepositoryProvider.overrideWithValue(repository),
        pushMessagesProvider.overrideWithValue(push),
        localNotifierProvider.overrideWithValue(local),
        ...cases.casesOverrides(
          cases.FakeCasesRepository(),
          cases.FakeStepPhotos(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpuDentalApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location() => container.read(appRouterProvider).state.uri.toString();

  Finder tabBadge() => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byType(NotificationsBadge),
  );

  for (final (role, tab) in [
    (Role.student, StudentRoutes.notifications),
    (Role.supervisor, SupervisorRoutes.notifications),
    (Role.technician, MaintenanceRoutes.notifications),
  ]) {
    testWidgets('test_sys03_${role.name}_notifications_tab_opens_the_list', (
      tester,
    ) async {
      await start(tester, role);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ar.navNotifications),
        ),
      );
      await tester.pumpAndSettle();

      expect(location(), tab);
      expect(find.byType(NotificationsView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
    });

    testWidgets(
      'test_us24_${role.name}_notifications_tab_shows_the_unread_count',
      (tester) async {
        await start(tester, role);

        expect(tabBadge(), findsOneWidget);
        expect(
          find.descendant(of: tabBadge(), matching: find.text('3')),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('the badge goes away once everything is read', (tester) async {
    await start(tester, Role.supervisor);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(ar.navNotifications),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notifications.markAll')));
    await tester.pumpAndSettle();

    final badge = tester.widget<Badge>(
      find.descendant(of: tabBadge(), matching: find.byType(Badge)),
    );
    expect(badge.isLabelVisible, isFalse);
  });

  group('push messages while the app runs', () {
    testWidgets('test_sys03_app_listens_to_push_messages', (tester) async {
      await start(tester, Role.student);

      // The push handler started with the app (it starts the tray first).
      expect(local.started, isTrue);
    });

    testWidgets('test_sys03_a_push_is_shown_and_refreshes_the_badge', (
      tester,
    ) async {
      await start(tester, Role.student);
      repository.items = [notification(5), ...repository.items];

      push.receive(
        const PushMessage(
          notificationId: 5,
          title: 't',
          body: 'b',
          target: 'case:1',
        ),
      );
      await tester.pumpAndSettle();

      expect(local.shown.map((m) => m.notificationId), [5]);
      expect(
        find.descendant(of: tabBadge(), matching: find.text('4')),
        findsOneWidget,
      );
    });

    testWidgets('test_sys03_opening_a_push_goes_to_its_target', (tester) async {
      await start(tester, Role.student);

      push.openFromTray(
        const PushMessage(
          notificationId: 1,
          title: 't',
          body: 'b',
          target: 'patient:30',
        ),
      );
      await tester.pumpAndSettle();

      expect(location(), '/student/patients/30');
    });

    testWidgets('test_us24_opening_a_case_push_shows_the_case_to_a_student', (
      tester,
    ) async {
      await start(tester, Role.student);

      push.openFromTray(
        const PushMessage(
          notificationId: 1,
          title: 't',
          body: 'b',
          target: 'case:9',
        ),
      );
      await tester.pumpAndSettle();

      expect(location(), '/student/work-cards/cases/9');
      expect(tester.widget<CaseView>(find.byType(CaseView)).caseId, 9);
    });

    testWidgets(
      'a push without a screen in the interface opens the Notifications tab',
      (tester) async {
        await start(tester, Role.technician);

        // A technician has no screen for a case.
        push.openFromTray(
          const PushMessage(
            notificationId: 1,
            title: 't',
            body: 'b',
            target: 'case:3',
          ),
        );
        await tester.pumpAndSettle();

        expect(location(), MaintenanceRoutes.notifications);
        expect(find.byType(NotificationsView), findsOneWidget);
      },
    );
  });
}
