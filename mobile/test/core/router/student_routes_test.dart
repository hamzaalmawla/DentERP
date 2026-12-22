import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/router/app_router.dart';
import 'package:spu_dental/core/router/placeholder_tab.dart';
import 'package:spu_dental/core/router/role_shell.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/notifications/model/notification_target.dart';
import 'package:spu_dental/features/notifications/view/notifications_badge.dart';
import 'package:spu_dental/features/notifications/view/notifications_view.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';
import 'package:spu_dental/features/student/cases/view/case_view.dart';
import 'package:spu_dental/features/student/cases/viewmodel/cases_providers.dart';
import 'package:spu_dental/features/student/diagnosis/view/diagnosis_wizard_view.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_providers.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'package:spu_dental/features/student/home/view/student_home_view.dart';
import 'package:spu_dental/features/student/patients/patients_routes.dart';
import 'package:spu_dental/features/student/patients/view/my_patients_view.dart';
import 'package:spu_dental/features/student/patients/view/patient_media_view.dart';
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
import '../../features/student/cases/cases_fixtures.dart' as cases;
import '../../features/student/diagnosis/diagnosis_fixtures.dart' as diagnosis;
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
  late workcards.FakeWorkCardsRepository workCardsRepository;
  late diagnosis.FakeDiagnosisRepository diagnosisRepository;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    homeRepository = home.FakeStudentHomeRepository(
      schedule: [home.entry()],
      cards: [
        home.card(
          cases: [
            home.caseJson(
              id: 21,
              steps: [
                home.stepJson(
                  id: 61,
                  status: 'returned',
                  comment: 'أعد التصوير',
                  submittedAt: '2026-12-10T07:30:00Z',
                  returnedAt: '2026-12-11T09:00:00Z',
                ),
              ],
            ),
          ],
        ),
      ],
      notifications: [
        home.notification(targetKind: 'patient', targetId: 30),
        home.notification(id: 2),
        home.notification(id: 3, targetKind: 'referral', targetId: 4),
        home.diagnosisReturned(diagnosisId: 12),
      ],
      diagnoses: {12: home.diagnosis(id: 12)},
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
      files: {
        5: patients.patientFile(
          patients.record(5, 'سامر الخطيب'),
          media: [patients.media(31, MediaKind.xray)],
        ),
      },
    );
    workCardsRepository = workcards.FakeWorkCardsRepository();
    diagnosisRepository = diagnosis.FakeDiagnosisRepository();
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
        // Also my profile: student 7, who has patient 5 for diagnosis.
        ...schedule.scheduleOverrides(
          schedule.FakeScheduleRepository([schedule.entry()]),
        ),
        ...workcards.workcardsOverrides(workCardsRepository),
        casesRepositoryProvider.overrideWithValue(cases.FakeCasesRepository()),
        stepPhotosProvider.overrideWithValue(cases.FakeStepPhotos()),
        patientsRepositoryProvider.overrideWithValue(patientsRepository),
        diagnosisRepositoryProvider.overrideWithValue(diagnosisRepository),
        diagnosisXraysProvider.overrideWithValue(
          diagnosis.FakeDiagnosisXrays(),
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

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  int openCaseId(WidgetTester tester) =>
      tester.widget<CaseView>(find.byType(CaseView)).caseId;

  DiagnosisTarget openDiagnosis(WidgetTester tester) => tester
      .widget<DiagnosisWizardView>(find.byType(DiagnosisWizardView))
      .target;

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
        // referral:4: a student has no referral screen.
        await tapKey(tester, 'studentHome.notification.3');

        expect(location(), StudentRoutes.notifications);
        expect(find.byType(NotificationsView), findsOneWidget);
      },
    );

    testWidgets('test_st02_a_returned_step_opens_its_case', (tester) async {
      await start(tester);
      await tapKey(tester, 'studentHome.returned.step.61');

      expect(location(), '/student/work-cards/cases/21');
      expect(openCaseId(tester), 21);
      expectInTheShell();

      await back(tester);
      expect(location(), StudentRoutes.workCards);
      expect(find.byType(WorkCardsListView), findsOneWidget);
    });

    testWidgets('test_us24_a_case_notification_on_the_home_opens_the_case', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'studentHome.notification.2');

      expect(location(), '/student/work-cards/cases/21');
      expect(openCaseId(tester), 21);
    });

    testWidgets('test_st02_a_returned_diagnosis_opens_the_wizard', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'studentHome.returned.diagnosis.12');

      expect(location(), '/student/patients/diagnoses/12');
      expect(openDiagnosis(tester), const DiagnosisTarget.ofDiagnosis(12));
      expect(diagnosisRepository.calls, isNot(contains('open 12')));
      expectInTheShell();

      await back(tester);
      expect(location(), StudentRoutes.patients);
      expect(find.byType(MyPatientsView), findsOneWidget);
    });

    testWidgets(
      'test_us24_a_diagnosis_notification_on_the_home_opens_the_wizard',
      (tester) async {
        await start(tester);
        await tapKey(tester, 'studentHome.notification.9');

        expect(location(), '/student/patients/diagnoses/12');
        expect(openDiagnosis(tester), const DiagnosisTarget.ofDiagnosis(12));
      },
    );

    group('coming back', () {
      const returnedStep = ValueKey('studentHome.returned.step.61');
      const waitingStep = ValueKey('studentHome.waiting.step.61');
      const returnedDiagnosis = ValueKey('studentHome.returned.diagnosis.12');
      const waitingDiagnosis = ValueKey('studentHome.waiting.diagnosis.12');

      /// The server after step 61 was sent again.
      void sendStep() => homeRepository.cards = [
        home.card(
          cases: [
            home.caseJson(
              id: 21,
              steps: [
                home.stepJson(
                  id: 61,
                  status: 'submitted',
                  submittedAt: '2026-12-14T07:30:00Z',
                ),
              ],
            ),
          ],
        ),
      ];

      /// The server after diagnosis 12 was sent again.
      void sendDiagnosis() => homeRepository.diagnoses = {
        12: home.diagnosis(id: 12, status: 'submitted'),
      };

      testWidgets('test_us06_a_step_sent_again_is_waiting_on_the_home', (
        tester,
      ) async {
        await start(tester);
        expect(homeRepository.loads, 1);
        await tapKey(tester, returnedStep.value);
        sendStep();
        await tapTab(tester, ar.navHome);

        expect(location(), StudentRoutes.home);
        expect(find.byKey(returnedStep), findsNothing);
        expect(find.byKey(waitingStep), findsOneWidget);
        expect(homeRepository.loads, 2);
        expect(
          Directionality.of(tester.element(find.byType(StudentHomeView))),
          TextDirection.rtl,
        );
      });

      testWidgets('test_us11_a_diagnosis_sent_again_is_waiting_on_the_home', (
        tester,
      ) async {
        await start(tester);
        await tapKey(tester, returnedDiagnosis.value);
        sendDiagnosis();
        await tapTab(tester, ar.navHome);

        expect(find.byKey(returnedDiagnosis), findsNothing);
        expect(find.byKey(waitingDiagnosis), findsOneWidget);
        expect(homeRepository.loads, 2);
      });

      testWidgets('test_st02_android_back_from_the_case_then_the_home_tab', (
        tester,
      ) async {
        await start(tester);
        await tapKey(tester, returnedStep.value);
        sendStep();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(location(), StudentRoutes.workCards);
        expect(homeRepository.loads, 1);
        await tapTab(tester, ar.navHome);

        expect(find.byKey(returnedStep), findsNothing);
        expect(find.byKey(waitingStep), findsOneWidget);
        expect(homeRepository.loads, 2);
      });

      testWidgets('test_st02_android_back_from_my_schedule', (tester) async {
        await start(tester);
        await tapKey(tester, 'studentHome.schedule');
        sendStep();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(location(), StudentRoutes.home);
        expect(find.byKey(waitingStep), findsOneWidget);
        expect(homeRepository.loads, 2);
      });

      testWidgets('test_st02_a_failed_refresh_shows_the_error_with_retry', (
        tester,
      ) async {
        await start(tester);
        await tapKey(tester, returnedStep.value);
        sendStep();
        homeRepository.error = const ApiError(
          code: 'network_error',
          message: 'offline',
        );
        await tapTab(tester, ar.navHome);

        expect(find.byKey(const ValueKey('studentHome.error')), findsOneWidget);
        expect(find.byKey(returnedStep), findsNothing);

        homeRepository.error = null;
        await tester.tap(find.text(ar.widgetsRetry));
        await tester.pumpAndSettle();
        expect(find.byKey(waitingStep), findsOneWidget);
      });

      testWidgets('test_st02_tapping_the_home_tab_on_the_home_does_not_load', (
        tester,
      ) async {
        await start(tester);
        await tapTab(tester, ar.navHome);
        await tester.pump(const Duration(minutes: 5));

        expect(homeRepository.loads, 1);
      });
    });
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
      expect(find.byType(DiagnosisWizardView), findsNothing);
      expectInTheShell();
    });

    testWidgets('test_st04_a_photo_opens_from_the_record_and_closes_to_it', (
      tester,
    ) async {
      await start(tester);
      await go(tester, '/student/patients/5');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('patients.media.31')),
        200,
        scrollable: find.descendant(
          of: find.byType(PatientRecordView),
          matching: find.byType(Scrollable),
        ),
      );
      await tapKey(tester, 'patients.media.31');

      expect(find.byType(PatientMediaView), findsOneWidget);
      expect(patientsRepository.linkCalls, [31]);
      expectInTheShell();

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(location(), '/student/patients/5');
      expect(find.byType(PatientMediaView), findsNothing);
      expect(find.byType(PatientRecordView), findsOneWidget);
    });

    testWidgets(
      'test_us11_the_wizard_opens_from_the_patient_record_in_arabic_rtl',
      (tester) async {
        await start(tester);
        await tapTab(tester, ar.navPatients);
        await tapKey(tester, 'patients.row.5');
        final loads = patientsRepository.fileCalls.length;
        expect(find.text(ar.patientsOpenDiagnosis), findsOneWidget);
        await tapKey(tester, 'patients.openDiagnosis');

        expect(openDiagnosis(tester), const DiagnosisTarget.ofPatient(5));
        expect(diagnosisRepository.calls, contains('open 5'));
        expect(
          Directionality.of(tester.element(find.byType(DiagnosisWizardView))),
          TextDirection.rtl,
        );
        expectInTheShell();

        // The answers can change the red banner (US-12), so the record loads again.
        await back(tester);
        expect(location(), '/student/patients/5');
        expect(find.byType(DiagnosisWizardView), findsNothing);
        expect(find.byType(PatientRecordView), findsOneWidget);
        expect(patientsRepository.fileCalls.length, loads + 1);
      },
    );

    testWidgets('the wizard under a record has the record below it', (
      tester,
    ) async {
      await start(tester);
      await go(tester, PatientsRoutes.diagnosis(5));

      expect(location(), '/student/patients/5/diagnosis');
      expect(openDiagnosis(tester), const DiagnosisTarget.ofPatient(5));

      await back(tester);
      expect(location(), '/student/patients/5');
      expect(find.byType(PatientRecordView), findsOneWidget);
    });

    testWidgets('test_us24_a_diagnosis_notification_opens_the_wizard', (
      tester,
    ) async {
      await start(tester);
      NotificationOpener(
          GoRouterNotificationNavigator(container.read(appRouterProvider)),
        )
        ..roleChanged(Role.student)
        ..open('diagnosis:12');
      await tester.pumpAndSettle();

      expect(location(), StudentRoutes.diagnosis(12));
      expect(openDiagnosis(tester), const DiagnosisTarget.ofDiagnosis(12));
      expectInTheShell();
    });

    for (final path in ['diagnoses/abc', 'abc/diagnosis']) {
      testWidgets('an id that is not a number goes back to the tab: $path', (
        tester,
      ) async {
        await start(tester);
        await go(tester, '${StudentRoutes.patients}/$path');

        expect(location(), StudentRoutes.patients);
        expect(find.byType(MyPatientsView), findsOneWidget);
        expect(find.byType(DiagnosisWizardView), findsNothing);
        expect(diagnosisRepository.calls, isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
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
      expect(find.byType(CaseView), findsNothing);
      expectInTheShell();
    });

    testWidgets('test_st08_a_case_opens_from_the_work_card_in_arabic_rtl', (
      tester,
    ) async {
      await start(tester);
      await go(tester, '/student/work-cards/11');
      final loads = workCardsRepository.detailCalls.length;
      await tapKey(tester, 'workcard.case.22');

      expect(openCaseId(tester), 22);
      expect(find.widgetWithText(AppBar, ar.casesTitle), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(CaseView))),
        TextDirection.rtl,
      );
      expectInTheShell();

      // A step sent from the case changes the card, so it is loaded again.
      await back(tester);
      expect(location(), '/student/work-cards/11');
      expect(find.byType(CaseView), findsNothing);
      expect(find.byType(WorkCardDetailView), findsOneWidget);
      expect(workCardsRepository.detailCalls.length, loads + 1);
    });

    testWidgets('test_us24_a_case_notification_opens_the_case', (tester) async {
      await start(tester);
      NotificationOpener(
          GoRouterNotificationNavigator(container.read(appRouterProvider)),
        )
        ..roleChanged(Role.student)
        ..open('case:9');
      await tester.pumpAndSettle();

      expect(location(), StudentRoutes.caseDetail(9));
      expect(openCaseId(tester), 9);
      expectInTheShell();
    });

    testWidgets('a case id that is not a number goes back to the tab', (
      tester,
    ) async {
      await start(tester);
      await go(tester, '/student/work-cards/cases/abc');

      expect(location(), StudentRoutes.workCards);
      expect(find.byType(WorkCardsListView), findsOneWidget);
      expect(tester.takeException(), isNull);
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
