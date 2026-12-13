import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/router/app_router.dart';
import 'package:spu_dental/core/router/role_shell.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/supervisor/approvals/view/approvals_queue_view.dart';
import 'package:spu_dental/features/supervisor/approvals/view/diagnosis_review_view.dart';
import 'package:spu_dental/features/supervisor/home/view/supervisor_home_view.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'approvals/approvals_fixtures.dart' as approvals;
import 'home/supervisor_home_fixtures.dart' as home;

/// A supervisor who stays logged in, without the network.
class _Supervisor extends AuthSessionController {
  @override
  AuthSession build() => const AuthLoggedIn([Role.supervisor]);
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late home.FakeSupervisorHomeRepository homeRepository;
  late approvals.FakeApprovalsRepository approvalsRepository;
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
    );
    approvalsRepository = approvals.FakeApprovalsRepository(
      items: [
        approvals.approval(),
        approvals.approval(id: 2, type: 'step'),
      ],
    );
    container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_Supervisor.new),
        ...home.supervisorHomeOverrides(homeRepository),
        ...approvals.approvalsOverrides(approvalsRepository),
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

  testWidgets('test_us13_approve_returns_to_the_queue_which_loads_again', (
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
  });
}
