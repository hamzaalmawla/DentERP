import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/router/app_router.dart';
import 'package:spu_dental/core/router/placeholder_tab.dart';
import 'package:spu_dental/core/router/role_shell.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/notifications/view/notifications_badge.dart';
import 'package:spu_dental/features/notifications/view/notifications_view.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';
import 'package:spu_dental/features/student/home/view/student_home_view.dart';
import 'package:spu_dental/features/student/patients/view/my_patients_view.dart';
import 'package:spu_dental/features/student/patients/view/patient_record_view.dart';
import 'package:spu_dental/features/student/patients/viewmodel/patients_providers.dart';
import 'package:spu_dental/features/student/schedule/view/schedule_view.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/student/workcards/view/work_card_detail_view.dart';
import 'package:spu_dental/features/student/workcards/view/work_cards_list_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../features/notifications/notifications_harness.dart'
    as notifications;
import '../../features/student/home/student_home_fixtures.dart' as home;
import '../../features/student/patients/patients_fixtures.dart' as patients;
import '../../features/student/schedule/schedule_fixtures.dart' as schedule;
import '../../features/student/workcards/workcards_fixtures.dart' as workcards;

/// The Student interface as the router builds it (P2.4d): every tab opens its real screen
/// and the Home opens My schedule and notifications.
void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late home.FakeStudentHomeRepository homeRepository;
  late notifications.FakeNotificationsRepository notificationsRepository;
  late patients.FakePatientsRepository patientsRepository;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    homeRepository = home.FakeStudentHomeRepository(
      schedule: [home.entry()],
      notifications: [
        home.notification(targetKind: 'patient', targetId: 30),
        home.notification(id: 2),
      ],
    );
    notificationsRepository = notifications.FakeNotificationsRepository([
      notifications.notification(1, target: 'patient:30'),
      notifications.notification(2),
      notifications.notification(3, read: true),
    ]);
    patientsRepository = patients.FakePatientsRepository(
      pages: {
        1: patients.page([patients.row(5, 'سامر الخطيب')]),
      },
    );
    container = ProviderContainer(
      overrides: [
        // The real router stays: tapping a notification moves the app.
        authSessionProvider.overrideWith(
          () => notifications.FakeSession(const AuthLoggedIn([Role.student])),
        ),
        notificationsRepositoryProvider.overrideWithValue(
          notificationsRepository,
        ),
        pushMessagesProvider.overrideWithValue(
          notifications.FakePushMessages(),
        ),
        localNotifierProvider.overrideWithValue(
          notifications.FakeLocalNotifier(),
        ),
        ...home.studentHomeOverrides(homeRepository),
        ...schedule.scheduleOverrides(
          schedule.FakeScheduleRepository([schedule.entry()]),
        ),
        ...workcards.workcardsOverrides(workcards.FakeWorkCardsRepository()),
        patientsRepositoryProvider.overrideWithValue(patientsRepository),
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

  Future<void> go(WidgetTester tester, String location) async {
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectInTheShell() {
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  }

  group('Home tab', () {
    testWidgets('test_st02_home_tab_shows_the_student_home_in_arabic_rtl', (
      tester,
    ) async {
      await start(tester);

      expect(location(), StudentRoutes.home);
      expect(find.byType(StudentHomeView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
      expect(
        Directionality.of(tester.element(find.byType(StudentHomeView))),
        TextDirection.rtl,
      );
    });

    testWidgets('test_st12_my_schedule_opens_under_the_home_and_back_returns', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'studentHome.schedule');

      expect(location(), StudentRoutes.schedule);
      expect(location(), '/student/home/schedule');
      expect(find.byType(ScheduleView), findsOneWidget);
      expectInTheShell();

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(location(), StudentRoutes.home);
      expect(find.byType(StudentHomeView), findsOneWidget);
    });

    testWidgets('test_st02_all_notifications_opens_the_notifications_tab', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'studentHome.allNotifications');

      expect(location(), StudentRoutes.notifications);
      expect(find.byType(NotificationsView), findsOneWidget);
    });

    testWidgets(
      'test_st02_a_notification_opens_its_target_and_is_marked_read',
      (tester) async {
        await start(tester);
        await tapKey(tester, 'studentHome.notification.1');

        expect(location(), '/student/patients/30');
        expect(
          tester
              .widget<PatientRecordView>(find.byType(PatientRecordView))
              .patientId,
          30,
        );
        expectInTheShell();
        expect(notificationsRepository.markedIds, [
          [1],
        ]);
      },
    );

    testWidgets(
      'a notification whose screen is not built yet opens the Notifications tab',
      (tester) async {
        await start(tester);
        // case:21: the Case screen (P2.5b) is not built yet.
        await tapKey(tester, 'studentHome.notification.2');

        expect(location(), StudentRoutes.notifications);
        expect(find.byType(NotificationsView), findsOneWidget);
      },
    );

    testWidgets(
      'diagnosis and case rows open nothing until their screens exist',
      (tester) async {
        await start(tester);
        final view = tester.widget<StudentHomeView>(
          find.byType(StudentHomeView),
        );

        expect(view.onOpenDiagnosis, isNull);
        expect(view.onOpenCase, isNull);
        expect(view.onOpenSchedule, isNotNull);
        expect(view.onOpenNotification, isNotNull);
        expect(view.onOpenNotifications, isNotNull);
      },
    );
  });

  group('Patients tab', () {
    testWidgets('test_st04_patients_tab_shows_my_patients', (tester) async {
      await start(tester);
      await tapTab(tester, ar.navPatients);

      expect(location(), StudentRoutes.patients);
      expect(find.byType(MyPatientsView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
    });

    testWidgets('test_st04_a_patient_opens_its_record_under_the_tab', (
      tester,
    ) async {
      await start(tester);
      await tapTab(tester, ar.navPatients);
      await tapKey(tester, 'patients.row.5');

      expect(location(), '/student/patients/5');
      expect(
        tester
            .widget<PatientRecordView>(find.byType(PatientRecordView))
            .patientId,
        5,
      );
      expectInTheShell();
    });
  });

  group('Work cards tab', () {
    testWidgets('test_st12_work_cards_tab_shows_the_list', (tester) async {
      await start(tester);
      await tapTab(tester, ar.navWorkCards);

      expect(location(), StudentRoutes.workCards);
      expect(find.byType(WorkCardsListView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
    });

    testWidgets('test_st12_a_work_card_opens_under_the_tab', (tester) async {
      await start(tester);
      await go(tester, '/student/work-cards/11');

      expect(
        tester
            .widget<WorkCardDetailView>(find.byType(WorkCardDetailView))
            .cardId,
        11,
      );
      expectInTheShell();
    });
  });

  group('Notifications tab', () {
    testWidgets('test_sys03_notifications_tab_shows_the_list', (tester) async {
      await start(tester);
      await tapTab(tester, ar.navNotifications);

      expect(location(), StudentRoutes.notifications);
      expect(find.byType(NotificationsView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
    });

    testWidgets('test_us24_notifications_tab_icon_shows_the_unread_count', (
      tester,
    ) async {
      await start(tester);

      final badge = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(NotificationsBadge),
      );
      expect(badge, findsOneWidget);
      expect(
        find.descendant(of: badge, matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('the badge goes away once everything is read', (tester) async {
      await start(tester);
      await tapTab(tester, ar.navNotifications);
      await tapKey(tester, 'notifications.markAll');

      final badge = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(NotificationsBadge),
      );
      final label = tester.widget<Badge>(
        find.descendant(of: badge, matching: find.byType(Badge)),
      );
      expect(label.isLabelVisible, isFalse);
    });
  });

  test('the student tabs keep their order (design section 10)', () {
    expect(StudentRoutes.tabs.map((t) => t.path), [
      StudentRoutes.home,
      StudentRoutes.patients,
      StudentRoutes.workCards,
      StudentRoutes.notifications,
      StudentRoutes.profile,
    ]);
  });
}
