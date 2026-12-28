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
import 'package:spu_dental/features/notifications/model/notification_target.dart';
import 'package:spu_dental/features/supervisor/approvals/view/approvals_queue_view.dart';
import 'package:spu_dental/features/supervisor/approvals/view/diagnosis_review_view.dart';
import 'package:spu_dental/features/supervisor/approvals/view/to_refer_view.dart';
import 'package:spu_dental/features/supervisor/approvals/viewmodel/approvals_providers.dart';
import 'package:spu_dental/features/supervisor/chairs_now/view/chairs_now_view.dart';
import 'package:spu_dental/features/supervisor/chairs_now/view/seat_students_view.dart';
import 'package:spu_dental/features/supervisor/clinic_today/view/clinic_today_view.dart';
import 'package:spu_dental/features/supervisor/home/view/supervisor_home_view.dart';
import 'package:spu_dental/features/supervisor/queue/view/assign_student_view.dart';
import 'package:spu_dental/features/supervisor/queue/view/diagnosis_queue_view.dart';
import 'package:spu_dental/features/supervisor/referrals/view/assign_referral_view.dart';
import 'package:spu_dental/features/supervisor/referrals/view/create_referral_view.dart';
import 'package:spu_dental/features/supervisor/referrals/view/referrals_view.dart';
import 'package:spu_dental/features/supervisor/referrals/viewmodel/referrals_providers.dart';
import 'package:spu_dental/features/supervisor/report_fault/view/report_fault_view.dart';
import 'package:spu_dental/features/supervisor/report_fault/viewmodel/report_fault_providers.dart';
import 'package:spu_dental/features/supervisor/step_review/view/cases_to_complete_view.dart';
import 'package:spu_dental/features/supervisor/step_review/view/step_review_view.dart';
import 'package:spu_dental/features/supervisor/step_review/viewmodel/step_review_providers.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/features/supervisor/transfer/view/patient_transfer_view.dart';
import 'package:spu_dental/features/supervisor/transfer/view/transfer_patients_view.dart';
import 'package:spu_dental/features/supervisor/transfer/view/transfer_student_picker_view.dart';
import 'package:spu_dental/features/supervisor/transfer/viewmodel/transfer_providers.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'approvals/approvals_fixtures.dart' as approvals;
import 'chairs_now/chairs_now_fixtures.dart' as chairs;
import 'clinic_today/clinic_today_fixtures.dart' as clinic_today;
import 'home/supervisor_home_fixtures.dart' as home;
import 'queue/diagnosis_queue_fixtures.dart' as queue;
import 'referrals/referrals_fixtures.dart' as referrals;
import 'report_fault/report_fault_fixtures.dart' as fault;
import 'step_review/step_review_fixtures.dart' as steps;
import 'transfer/transfer_fixtures.dart' as transfer;

/// A supervisor who stays logged in, without the network.
class _Supervisor extends AuthSessionController {
  @override
  AuthSession build() => const AuthLoggedIn([Role.supervisor]);
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late home.FakeSupervisorHomeRepository homeRepository;
  late approvals.FakeApprovalsRepository approvalsRepository;
  late steps.FakeStepReviewRepository stepRepository;
  late queue.FakeDiagnosisQueueRepository queueRepository;
  late referrals.FakeReferralsRepository referralsRepository;
  late transfer.FakeTransferRepository transferRepository;
  late chairs.FakeChairsNowRepository chairsRepository;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    homeRepository = home.FakeSupervisorHomeRepository(
      approvalItems: [
        home.approval(type: 'diagnosis'),
        home.approval(id: 2),
        home.approval(id: 3),
      ],
      schedule: [home.entry()],
    );
    approvalsRepository = approvals.FakeApprovalsRepository(
      items: [
        approvals.approval(),
        approvals.approval(id: 2, type: 'step'),
      ],
    );
    // Step 2 of case 9 waits; step 1 is still pending, so approving step 2 does not make
    // the case ready to complete and the review closes.
    stepRepository = steps.FakeStepReviewRepository(
      detail: steps.aCase(
        first: steps.stepJson(id: 20, order: 1, status: 'pending'),
        step: steps.stepJson(id: 2),
      ),
    );
    queueRepository = queue.FakeDiagnosisQueueRepository();
    referralsRepository = referrals.FakeReferralsRepository();
    transferRepository = transfer.FakeTransferRepository();
    chairsRepository = chairs.FakeChairsNowRepository(
      clinics: [chairs.clinic()],
    );
    // One lookups for every screen of the interface.
    final lookups = approvals.reviewLookups.copyWith(
      caseTypes: steps.stepLookups().caseTypes,
      gradingSchemes: steps.stepLookups().gradingSchemes,
      departments: referrals.referralsLookups.departments,
      treatmentTypes: referrals.referralsLookups.treatmentTypes,
      faultCategories: fault.faultLookups().faultCategories,
    );
    container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_Supervisor.new),
        ...home.supervisorHomeOverrides(homeRepository),
        approvalsRepositoryProvider.overrideWithValue(approvalsRepository),
        stepReviewRepositoryProvider.overrideWithValue(stepRepository),
        ...queue.diagnosisQueueOverrides(queueRepository),
        referralsRepositoryProvider.overrideWithValue(referralsRepository),
        transferRepositoryProvider.overrideWithValue(transferRepository),
        ...clinic_today.clinicTodayOverrides(
          clinic_today.FakeClinicTodayRepository(),
        ),
        ...chairs.chairsNowOverrides(chairsRepository),
        reportFaultRepositoryProvider.overrideWithValue(
          fault.FakeReportFaultRepository(),
        ),
        faultPhotosProvider.overrideWithValue(fault.FakeFaultPhotos()),
        reportFaultClockProvider.overrideWithValue(() => fault.testNow),
        lookupsRepositoryProvider.overrideWithValue(
          steps.FakeLookupsRepository(lookups),
        ),
        lookupsProvider.overrideWith((ref) async => lookups),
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

  ApprovalsQueueView queueView(WidgetTester tester) =>
      tester.widget<ApprovalsQueueView>(find.byType(ApprovalsQueueView));

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  testWidgets('test_sv02_approvals_tab_shows_the_home_in_arabic_rtl', (
    tester,
  ) async {
    await start(tester);

    expect(location(), SupervisorRoutes.approvals);
    expect(find.byType(SupervisorHomeView), findsOneWidget);
    expect(find.text(ar.supervisorHomeTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SupervisorHomeView))),
      TextDirection.rtl,
    );
  });

  testWidgets('test_sv04_diagnoses_row_opens_the_queue_on_diagnoses', (
    tester,
  ) async {
    await start(tester);
    await tapKey(tester, 'supervisorHome.approvals.diagnosis');

    expect(location(), '/supervisor/approvals/queue?type=diagnosis');
    expect(queueView(tester).initialType, ApprovalItemType.diagnosis);
    expect(
      find.byKey(const ValueKey('approvals.item.diagnosis.1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('approvals.item.step.2')), findsNothing);
    // Still inside the tab's shell.
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('test_sv04_steps_row_opens_the_queue_on_steps', (tester) async {
    await start(tester);
    await tapKey(tester, 'supervisorHome.approvals.step');

    expect(location(), '/supervisor/approvals/queue?type=step');
    expect(queueView(tester).initialType, ApprovalItemType.step);
    expect(find.byKey(const ValueKey('approvals.item.step.2')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('approvals.item.diagnosis.1')),
      findsNothing,
    );
  });

  testWidgets('test_sv04_unknown_queue_type_shows_both_types', (tester) async {
    await start(tester);
    container.read(appRouterProvider).go('/supervisor/approvals/queue?type=x');
    await tester.pumpAndSettle();

    expect(queueView(tester).initialType, isNull);
    expect(
      find.byKey(const ValueKey('approvals.item.diagnosis.1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('approvals.item.step.2')), findsOneWidget);
  });

  testWidgets('test_sv04_diagnosis_opens_its_review_and_back_returns', (
    tester,
  ) async {
    await start(tester);
    await tapKey(tester, 'supervisorHome.approvals.diagnosis');
    await tapKey(tester, 'approvals.item.diagnosis.1');

    expect(location(), SupervisorRoutes.diagnosisReview(1));
    expect(
      tester
          .widget<DiagnosisReviewView>(find.byType(DiagnosisReviewView))
          .diagnosisId,
      1,
    );
    expect(find.byType(NavigationBar), findsOneWidget);

    final loads = approvalsRepository.queueLoads;
    await back(tester);

    expect(find.byType(DiagnosisReviewView), findsNothing);
    expect(find.byType(ApprovalsQueueView), findsOneWidget);
    expect(location(), '/supervisor/approvals/queue?type=diagnosis');
    expect(approvalsRepository.queueLoads, greaterThan(loads));
  });

  testWidgets('test_us13_approve_offers_the_referral_then_back_is_the_queue', (
    tester,
  ) async {
    await start(tester);
    await tapKey(tester, 'supervisorHome.approvals.diagnosis');
    await tapKey(tester, 'approvals.item.diagnosis.1');

    await tapKey(tester, 'review.approve');
    // The server drops the approved diagnosis from the queue.
    approvalsRepository.items = [approvals.approval(id: 2, type: 'step')];
    await tester.tap(find.text(ar.approvalsApprove).last);
    await tester.pumpAndSettle();

    expect(approvalsRepository.approved, [1]);
    // T-CAGWW12G0Z48J: the review stays open, so the plan can be referred at once.
    expect(find.byType(DiagnosisReviewView), findsOneWidget);
    expect(find.byKey(const ValueKey('review.refer')), findsOneWidget);

    await back(tester);

    expect(find.byType(DiagnosisReviewView), findsNothing);
    expect(find.byType(ApprovalsQueueView), findsOneWidget);
    expect(
      find.byKey(const ValueKey('approvals.item.diagnosis.1')),
      findsNothing,
    );
  });

  testWidgets('test_sv02_back_from_the_queue_loads_the_home_again', (
    tester,
  ) async {
    await start(tester);
    final loads = homeRepository.loads;
    await tapKey(tester, 'supervisorHome.approvals.step');
    await back(tester);

    expect(location(), SupervisorRoutes.approvals);
    expect(find.byType(SupervisorHomeView), findsOneWidget);
    expect(homeRepository.loads, greaterThan(loads));
  });

  testWidgets('a review id that is not a number goes back to the tab', (
    tester,
  ) async {
    await start(tester);
    container.read(appRouterProvider).go('/supervisor/approvals/diagnoses/x');
    await tester.pumpAndSettle();

    expect(location(), SupervisorRoutes.approvals);
    expect(find.byType(SupervisorHomeView), findsOneWidget);
  });

  group('step review (P2.6f)', () {
    Future<void> openStep(WidgetTester tester) async {
      await start(tester);
      await tapKey(tester, 'supervisorHome.approvals.step');
      await tapKey(tester, 'approvals.item.step.2');
    }

    /// What the server does once step 2 is decided: it leaves the queue.
    void dropTheStep() =>
        approvalsRepository.items = [approvals.approval(id: 1)];

    void expectBackOnTheQueueWithoutTheStep(WidgetTester tester) {
      expect(find.byType(StepReviewView), findsNothing);
      expect(find.byType(ApprovalsQueueView), findsOneWidget);
      expect(location(), '/supervisor/approvals/queue?type=step');
      expect(find.byKey(const ValueKey('approvals.item.step.2')), findsNothing);
    }

    testWidgets('test_sv07_step_in_the_queue_opens_its_review_in_the_tab', (
      tester,
    ) async {
      await openStep(tester);

      expect(location(), SupervisorRoutes.stepReview(9, 2));
      expect(location(), '/supervisor/approvals/cases/9/steps/2');
      final view = tester.widget<StepReviewView>(find.byType(StepReviewView));
      expect((view.caseId, view.stepId), (9, 2));
      expect(find.byKey(const ValueKey('stepReview.approve')), findsOneWidget);
      // Still inside the tab's shell.
      expect(find.byType(RoleShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_us07_approving_returns_to_the_queue_without_the_step', (
      tester,
    ) async {
      await openStep(tester);
      final loads = approvalsRepository.queueLoads;

      // The pad scrolls with the page.
      final nine = find.byKey(const ValueKey('grade-key-9'));
      await tester.ensureVisible(nine);
      await tester.pumpAndSettle();
      await tester.tap(nine);
      await tester.pump();
      dropTheStep();
      await tapKey(tester, 'stepReview.approve');

      expect(stepRepository.approved.single.$1, 2);
      expect(approvalsRepository.queueLoads, greaterThan(loads));
      expectBackOnTheQueueWithoutTheStep(tester);
    });

    testWidgets('test_us07_returning_returns_to_the_queue_without_the_step', (
      tester,
    ) async {
      await openStep(tester);

      await tapKey(tester, 'stepReview.return');
      await tester.enterText(
        find.byKey(const ValueKey('stepReview.returnComment')),
        'الصورة غير واضحة',
      );
      await tester.pumpAndSettle();
      dropTheStep();
      await tapKey(tester, 'stepReview.returnSend');

      expect(stepRepository.returned, [(2, 'الصورة غير واضحة')]);
      expectBackOnTheQueueWithoutTheStep(tester);
    });

    testWidgets('test_sv08_completing_the_case_returns_to_the_queue', (
      tester,
    ) async {
      await start(tester);
      // Both steps approved: the review offers "Confirm case complete".
      stepRepository.stored = steps.aCase(
        step: steps.stepJson(id: 2, status: 'approved', gradeValue: '9.00'),
      );
      await tapKey(tester, 'supervisorHome.approvals.step');
      await tapKey(tester, 'approvals.item.step.2');

      dropTheStep();
      await tapKey(tester, 'stepReview.complete');
      await tester.tap(find.text(ar.stepReviewComplete).last);
      await tester.pumpAndSettle();

      expect(stepRepository.completed, [9]);
      expectBackOnTheQueueWithoutTheStep(tester);
    });

    testWidgets('back from the step review returns to the queue', (
      tester,
    ) async {
      await openStep(tester);
      final loads = approvalsRepository.queueLoads;
      await back(tester);

      expect(find.byType(StepReviewView), findsNothing);
      expect(find.byType(ApprovalsQueueView), findsOneWidget);
      expect(location(), '/supervisor/approvals/queue?type=step');
      expect(approvalsRepository.queueLoads, greaterThan(loads));
    });

    for (final path in [
      '/supervisor/approvals/cases/x/steps/2',
      '/supervisor/approvals/cases/9/steps/x',
    ]) {
      testWidgets('a case or step id that is not a number goes back: $path', (
        tester,
      ) async {
        await start(tester);
        container.read(appRouterProvider).go(path);
        await tester.pumpAndSettle();

        expect(location(), SupervisorRoutes.approvals);
        expect(find.byType(SupervisorHomeView), findsOneWidget);
      });
    }
  });

  group('diagnosis queue (P2.7d)', () {
    testWidgets('test_sv03_patients_waiting_opens_the_diagnosis_queue', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'supervisorHome.diagnosisQueue');

      expect(location(), SupervisorRoutes.diagnosisQueue());
      expect(location(), '/supervisor/approvals/diagnosis-queue');
      expect(find.byType(DiagnosisQueueView), findsOneWidget);
      expect(
        find.byKey(const ValueKey('diagnosisQueue.entry.1')),
        findsOneWidget,
      );
      // Still inside the tab's shell.
      expect(find.byType(RoleShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_us10_assigning_opens_the_students_and_comes_back', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'supervisorHome.diagnosisQueue');
      await tapKey(tester, 'diagnosisQueue.assign.1');

      // The student list is pushed on the same navigator, over the queue.
      expect(find.byType(AssignStudentView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(location(), '/supervisor/approvals/diagnosis-queue');

      await tapKey(tester, 'diagnosisQueue.student.8');
      await tester.tap(find.text(ar.diagnosisQueueAssign).last);
      await tester.pumpAndSettle();

      expect(queueRepository.assigned, [(1, 8)]);
      expect(find.byType(AssignStudentView), findsNothing);
      expect(find.byType(DiagnosisQueueView), findsOneWidget);
      expect(
        find.byKey(const ValueKey('diagnosisQueue.entry.1')),
        findsNothing,
      );
    });

    testWidgets('test_sv02_back_from_the_diagnosis_queue_loads_the_home', (
      tester,
    ) async {
      await start(tester);
      final loads = homeRepository.loads;
      await tapKey(tester, 'supervisorHome.diagnosisQueue');
      await back(tester);

      expect(location(), SupervisorRoutes.approvals);
      expect(find.byType(SupervisorHomeView), findsOneWidget);
      expect(homeRepository.loads, greaterThan(loads));
    });
  });

  group('referrals (P2.7e)', () {
    Future<void> go(String location) async {
      container.read(appRouterProvider).go(location);
    }

    Future<void> openReferralsTab(WidgetTester tester) async {
      await tester.tap(find.text(ar.navReferrals));
      await tester.pumpAndSettle();
    }

    Future<void> reveal(WidgetTester tester, Finder finder) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          100,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }

    int tabIndex(WidgetTester tester) => DefaultTabController.of(
      tester.element(find.byKey(const ValueKey('referrals.tab.in'))),
    ).index;

    testWidgets('test_sv06_referrals_tab_shows_the_inbox_and_sent_list', (
      tester,
    ) async {
      await start(tester);
      await openReferralsTab(tester);

      expect(location(), SupervisorRoutes.referrals);
      expect(find.byType(ReferralsView), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.tab.in')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.tab.out')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.card.1')), findsOneWidget);
      expect(tabIndex(tester), 0);
      expect(
        Directionality.of(tester.element(find.byType(ReferralsView))),
        TextDirection.rtl,
      );

      await tapKey(tester, 'referrals.tab.out');
      expect(find.byKey(const ValueKey('referrals.card.3')), findsOneWidget);
    });

    testWidgets('test_us15_assign_opens_the_students_and_comes_back', (
      tester,
    ) async {
      await start(tester);
      await openReferralsTab(tester);
      final loads = referralsRepository.lists.length;
      await tapKey(tester, 'referrals.assign.2');

      expect(location(), SupervisorRoutes.referralAssign(2));
      expect(location(), '/supervisor/referrals/2/assign');
      expect(
        tester
            .widget<AssignReferralView>(find.byType(AssignReferralView))
            .referralId,
        2,
      );
      expect(find.byType(NavigationBar), findsOneWidget);

      await tapKey(tester, 'referrals.candidate.8');
      await tester.tap(find.text(ar.referralsAssign).last);
      await tester.pumpAndSettle();

      expect(referralsRepository.assigned, [(2, 8)]);
      expect(find.byType(AssignReferralView), findsNothing);
      expect(location(), SupervisorRoutes.referrals);
      expect(find.text(ar.referralsAssigned), findsOneWidget);
      expect(referralsRepository.lists.length, greaterThan(loads));
    });

    testWidgets('test_sv05_refer_plan_items_opens_new_referral', (
      tester,
    ) async {
      await start(tester);
      approvalsRepository.stored = approvals.aDiagnosis(status: 'approved');
      await go(SupervisorRoutes.diagnosisReview(1));
      await tester.pumpAndSettle();

      await tapKey(tester, 'review.refer');

      expect(location(), SupervisorRoutes.newReferral(1));
      expect(location(), '/supervisor/referrals/new/1');
      expect(
        tester
            .widget<CreateReferralView>(find.byType(CreateReferralView))
            .diagnosisId,
        1,
      );
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_sv05_the_home_lists_what_is_still_to_refer', (
      tester,
    ) async {
      await start(tester);
      approvalsRepository.stored = approvals.aDiagnosis(status: 'approved');
      await tester.ensureVisible(
        find.byKey(const ValueKey('supervisorHome.toRefer')),
      );
      await tapKey(tester, 'supervisorHome.toRefer');

      expect(location(), SupervisorRoutes.toRefer());
      expect(find.byType(ToReferView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tapKey(tester, 'toRefer.item.1');
      expect(location(), SupervisorRoutes.diagnosisReview(1));
      await tapKey(tester, 'review.refer');
      expect(location(), SupervisorRoutes.newReferral(1));
    });

    testWidgets('test_us16_the_home_lists_the_finished_cases_to_confirm', (
      tester,
    ) async {
      await start(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('supervisorHome.casesToComplete')),
      );
      await tapKey(tester, 'supervisorHome.casesToComplete');

      expect(location(), SupervisorRoutes.casesToComplete());
      expect(find.byType(CasesToCompleteView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tapKey(tester, 'casesToComplete.item.9');
      expect(location(), SupervisorRoutes.stepReview(9, 21));
    });

    testWidgets('a diagnosis waiting for approval offers no referral', (
      tester,
    ) async {
      await start(tester);
      await go(SupervisorRoutes.diagnosisReview(1));
      await tester.pumpAndSettle();

      expect(find.byType(DiagnosisReviewView), findsOneWidget);
      expect(find.byKey(const ValueKey('review.refer')), findsNothing);
    });

    testWidgets('test_us14_creating_a_referral_lands_on_the_sent_list', (
      tester,
    ) async {
      await start(tester);
      await go(SupervisorRoutes.newReferral(1));
      await tester.pumpAndSettle();

      await tapKey(tester, 'referrals.item.5');
      final clinic = find.byKey(const ValueKey('referrals.clinic.12'));
      await reveal(tester, clinic);
      await tester.tap(clinic);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('referrals.procedure')),
        'معالجة لبية',
      );
      await tester.pumpAndSettle();
      // The server lists the new referral among the sent ones.
      referralsRepository.outgoing = [
        referrals.referral(id: 40, procedure: 'معالجة لبية', ageDays: 0),
        ...referralsRepository.outgoing,
      ];
      final submit = find.byKey(const ValueKey('referrals.submit'));
      await reveal(tester, submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(referralsRepository.created.single['diagnosis_id'], 1);
      expect(find.byType(CreateReferralView), findsNothing);
      expect(location(), SupervisorRoutes.referralsSent());
      expect(find.byType(ReferralsView), findsOneWidget);
      expect(tabIndex(tester), 1);
      expect(find.byKey(const ValueKey('referrals.card.40')), findsOneWidget);
    });

    testWidgets('test_sv02_referrals_row_opens_the_referrals_tab', (
      tester,
    ) async {
      await start(tester);
      await tapKey(tester, 'supervisorHome.referrals');

      expect(location(), SupervisorRoutes.referrals);
      expect(find.byType(ReferralsView), findsOneWidget);
      expect(tabIndex(tester), 0);
    });

    for (final path in [
      '/supervisor/referrals/x/assign',
      '/supervisor/referrals/new/x',
    ]) {
      testWidgets('an id that is not a number goes back to the tab: $path', (
        tester,
      ) async {
        await start(tester);
        await go(path);
        await tester.pumpAndSettle();

        expect(location(), SupervisorRoutes.referrals);
        expect(find.byType(ReferralsView), findsOneWidget);
      });
    }
  });

  group('transfer patient (P2.7f)', () {
    Future<void> tapVisible(WidgetTester tester, String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openSearch(WidgetTester tester) async {
      await start(tester);
      await tapVisible(tester, 'supervisorHome.transfer');
    }

    testWidgets('test_sv09_transfer_tile_opens_the_patient_search', (
      tester,
    ) async {
      await openSearch(tester);

      expect(location(), SupervisorRoutes.transferPatients());
      expect(location(), '/supervisor/approvals/transfer');
      expect(find.byType(TransferPatientsView), findsOneWidget);
      expect(find.byType(RoleShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_us17_a_patient_opens_the_transfer_form', (tester) async {
      await openSearch(tester);
      await tapVisible(tester, 'transfer.patient.52');

      expect(location(), SupervisorRoutes.patientTransfer(52));
      expect(location(), '/supervisor/approvals/transfer/52');
      expect(
        tester
            .widget<PatientTransferView>(find.byType(PatientTransferView))
            .patientId,
        52,
      );
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_us17_finishing_a_transfer_returns_to_the_search', (
      tester,
    ) async {
      await openSearch(tester);
      await tapVisible(tester, 'transfer.patient.51');
      await tapVisible(tester, 'transfer.clinic.4');
      // The default student list is pushed on the same navigator.
      await tapVisible(tester, 'transfer.toStudent');
      expect(find.byType(TransferStudentPickerView), findsOneWidget);
      await tapVisible(tester, 'transfer.student.8');
      await tester.enterText(
        find.byKey(const ValueKey('transfer.reason')),
        'الطالب في إجازة مرضية',
      );
      await tapVisible(tester, 'transfer.submit');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(ar.transferSubmit),
        ),
      );
      await tester.pumpAndSettle();
      expect(transferRepository.transfers, hasLength(1));

      await tapVisible(tester, 'transfer.finish');

      expect(find.byType(PatientTransferView), findsNothing);
      expect(find.byType(TransferPatientsView), findsOneWidget);
      expect(location(), SupervisorRoutes.transferPatients());
    });

    testWidgets('a patient id that is not a number goes back to the tab', (
      tester,
    ) async {
      await start(tester);
      container.read(appRouterProvider).go('/supervisor/approvals/transfer/x');
      await tester.pumpAndSettle();

      expect(location(), SupervisorRoutes.approvals);
      expect(find.byType(SupervisorHomeView), findsOneWidget);
    });
  });

  group('clinic today (P2.8d)', () {
    testWidgets('test_sv11_clinic_today_tab_shows_the_grid_in_arabic_rtl', (
      tester,
    ) async {
      await start(tester);
      await tester.tap(find.text(ar.navClinicToday));
      await tester.pumpAndSettle();

      expect(location(), SupervisorRoutes.clinicToday);
      expect(find.byType(ClinicTodayView), findsOneWidget);
      expect(find.byType(PlaceholderTab), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(ar.clinicTodayTitle),
        ),
        findsOneWidget,
      );
      expect(
        Directionality.of(tester.element(find.byType(ClinicTodayView))),
        TextDirection.rtl,
      );
    });

    testWidgets('test_sv02_a_clinic_row_opens_the_clinic_today_tab', (
      tester,
    ) async {
      await start(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('supervisorHome.clinic.4')),
      );
      await tapKey(tester, 'supervisorHome.clinic.4');

      expect(location(), SupervisorRoutes.clinicToday);
      expect(find.byType(ClinicTodayView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('the ticket deep link is unchanged and still handled', (
      tester,
    ) async {
      await start(tester);
      final ticket = notificationTargetLocation(
        Role.supervisor,
        TargetRef.parse('ticket:5'),
      );
      expect(ticket, '/supervisor/clinic-today/tickets/5');

      final opener = NotificationOpener(
        GoRouterNotificationNavigator(container.read(appRouterProvider)),
      )..roleChanged(Role.supervisor);
      opener.open('ticket:5');
      await tester.pumpAndSettle();

      // The supervisor's ticket screen is not built yet: the opener shows the
      // Notifications tab, as before this task.
      expect(location(), SupervisorRoutes.notifications);
    });
  });

  group('chairs now (P2.8e)', () {
    Future<void> openClinicToday(WidgetTester tester) async {
      await start(tester);
      await tester.tap(find.text(ar.navClinicToday));
      await tester.pumpAndSettle();
    }

    Future<void> tapVisible(WidgetTester tester, String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('test_sv15_chairs_now_opens_from_the_clinic_today_bar', (
      tester,
    ) async {
      await openClinicToday(tester);
      expect(find.byTooltip(ar.chairsNowTitle), findsOneWidget);

      await tapKey(tester, 'clinicToday.chairsNow');

      expect(location(), SupervisorRoutes.chairsNow());
      expect(location(), '/supervisor/clinic-today/chairs-now');
      expect(find.byType(ChairsNowView), findsOneWidget);
      expect(find.byType(RoleShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('test_us26_seating_students_comes_back_to_chairs_now', (
      tester,
    ) async {
      chairsRepository.afterSeat = chairs.clinicNow(
        chairs: [
          chairs.chairNowJson(
            state: 'busy',
            students: [
              chairs.boardStudentJson(id: 20, nameAr: 'رنا سليمان'),
              chairs.boardStudentJson(id: 21, nameAr: 'سامي علي'),
            ],
            seatedAt: chairs.seatedAtJson,
          ),
        ],
      );
      await openClinicToday(tester);
      await tapKey(tester, 'clinicToday.chairsNow');

      await tapVisible(tester, 'chairsNow.seat');
      expect(find.byType(SeatStudentsView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      await tapVisible(tester, 'chairsNow.student.20');
      await tapVisible(tester, 'chairsNow.student.21');
      await tapVisible(tester, 'chairsNow.chooseChair');
      await tapVisible(tester, 'chairsNow.pick.11');

      expect(chairsRepository.seats.single.$2, [20, 21]);
      expect(find.byType(SeatStudentsView), findsNothing);
      expect(find.byType(ChairsNowView), findsOneWidget);
      expect(location(), SupervisorRoutes.chairsNow());
    });

    testWidgets('back from chairs now returns to the clinic today grid', (
      tester,
    ) async {
      await openClinicToday(tester);
      await tapKey(tester, 'clinicToday.chairsNow');
      await back(tester);

      expect(find.byType(ChairsNowView), findsNothing);
      expect(find.byType(ClinicTodayView), findsOneWidget);
      expect(location(), SupervisorRoutes.clinicToday);
    });
  });

  group('report fault (P2.8f)', () {
    Future<void> openReportFault(WidgetTester tester) async {
      await start(tester);
      await tester.tap(find.text(ar.navClinicToday));
      await tester.pumpAndSettle();
      expect(find.byTooltip(ar.reportFaultTitle), findsOneWidget);
      await tapKey(tester, 'clinicToday.reportFault');
    }

    testWidgets('test_sv13_report_fault_opens_from_the_clinic_today_bar', (
      tester,
    ) async {
      await openReportFault(tester);

      expect(location(), SupervisorRoutes.reportFault());
      expect(location(), '/supervisor/clinic-today/report-fault');
      expect(find.byType(ReportFaultView), findsOneWidget);
      expect(find.byType(RoleShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('back from report fault returns to the clinic today grid', (
      tester,
    ) async {
      await openReportFault(tester);
      await back(tester);

      expect(find.byType(ReportFaultView), findsNothing);
      expect(find.byType(ClinicTodayView), findsOneWidget);
      expect(location(), SupervisorRoutes.clinicToday);
    });
  });

  test('path helpers', () {
    expect(SupervisorRoutes.approvalsQueue(), '/supervisor/approvals/queue');
    expect(
      SupervisorRoutes.approvalsQueue(ApprovalItemType.step),
      '/supervisor/approvals/queue?type=step',
    );
    expect(
      SupervisorRoutes.diagnosisReview(7),
      '/supervisor/approvals/diagnoses/7',
    );
    expect(
      SupervisorRoutes.stepReview(9, 21),
      '/supervisor/approvals/cases/9/steps/21',
    );
    expect(
      SupervisorRoutes.diagnosisQueue(),
      '/supervisor/approvals/diagnosis-queue',
    );
    expect(
      SupervisorRoutes.referralAssign(4),
      '/supervisor/referrals/4/assign',
    );
    expect(SupervisorRoutes.newReferral(1), '/supervisor/referrals/new/1');
    expect(SupervisorRoutes.referralsSent(), '/supervisor/referrals?list=sent');
    expect(
      SupervisorRoutes.transferPatients(),
      '/supervisor/approvals/transfer',
    );
    expect(
      SupervisorRoutes.patientTransfer(51),
      '/supervisor/approvals/transfer/51',
    );
    expect(SupervisorRoutes.chairsNow(), '/supervisor/clinic-today/chairs-now');
    expect(
      SupervisorRoutes.reportFault(),
      '/supervisor/clinic-today/report-fault',
    );
  });
}
