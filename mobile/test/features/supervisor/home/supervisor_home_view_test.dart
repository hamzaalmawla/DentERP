import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/home/view/supervisor_home_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import '../step_review/step_review_fixtures.dart' show caseToComplete;
import 'supervisor_home_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeSupervisorHomeRepository repository, {
    Locale locale = const Locale('ar'),
    SupervisorHomeView view = const SupervisorHomeView(),
    // Tall enough to build every row at once.
    Size size = const Size(540, 2000),
  }) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = size * 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: supervisorHomeOverrides(repository),
        child: harness(view, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The number shown on the count row with [key].
  String countOf(WidgetTester tester, String key) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byKey(const ValueKey('count')),
        ),
      )
      .data!;

  FakeSupervisorHomeRepository busy() => FakeSupervisorHomeRepository(
    approvalItems: [
      approval(type: 'diagnosis'),
      approval(id: 2),
      approval(id: 3),
      approval(id: 4),
    ],
    schedule: [
      entry(assignmentId: 1, present: true),
      entry(assignmentId: 2, studentId: 8, present: false),
      entry(assignmentId: 3, sessionId: 2, studentId: 9),
    ],
    referrals: [referral(), referral(id: 2)],
    queue: [queueEntry(), queueEntry(id: 2), queueEntry(id: 3)],
    toReferItems: [toRefer(), toRefer(id: 2)],
    casesToConfirm: [caseToComplete()],
  );

  testWidgets('test_sv02_shows_counts_per_type_in_arabic_rtl', (tester) async {
    await show(tester, busy());

    expect(
      Directionality.of(tester.element(find.byType(SupervisorHomeView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.supervisorHomeTitle), findsOneWidget);
    expect(find.text(ar.supervisorHomeApprovals), findsOneWidget);
    expect(find.text(ar.supervisorHomeDiagnoses), findsOneWidget);
    expect(find.text(ar.supervisorHomeSteps), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.approvals.diagnosis'), '1');
    expect(countOf(tester, 'supervisorHome.approvals.step'), '3');
    expect(find.text(ar.supervisorHomeNewReferrals), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.referrals'), '2');
    expect(find.text(ar.supervisorHomeToRefer), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.toRefer'), '2');
    expect(find.text(ar.supervisorHomeCasesToComplete), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.casesToComplete'), '1');
    expect(find.text(ar.supervisorHomePatientsWaiting), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.diagnosisQueue'), '3');
  });

  testWidgets('test_sv02_shows_my_clinics_today', (tester) async {
    await show(tester, busy());

    expect(find.text(ar.supervisorHomeClinicsToday), findsOneWidget);
    expect(
      find.byKey(const ValueKey('supervisorHome.clinic.4')),
      findsOneWidget,
    );
    expect(
      find.text(ar.supervisorHomeClinic('2 عيادة اللبية')),
      findsOneWidget,
    );
    expect(find.text(ar.supervisorHomeClinicCounts(2, 3)), findsOneWidget);
    expect(find.text(ar.supervisorHomePresent(1)), findsOneWidget);
    expect(find.text(ar.supervisorHomeAbsent(1)), findsOneWidget);
    expect(
      find.byKey(const ValueKey('supervisorHome.clinics.none')),
      findsNothing,
    );
  });

  testWidgets('test_sv02_no_clinic_today_says_so_and_keeps_the_counts', (
    tester,
  ) async {
    await show(
      tester,
      FakeSupervisorHomeRepository(approvalItems: [approval()]),
    );

    expect(find.text(ar.supervisorHomeNoClinicsToday), findsOneWidget);
    expect(countOf(tester, 'supervisorHome.approvals.step'), '1');
    expect(countOf(tester, 'supervisorHome.approvals.diagnosis'), '0');
  });

  testWidgets('test_sv02_shows_english_ltr', (tester) async {
    await show(tester, busy(), locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(SupervisorHomeView))),
      TextDirection.ltr,
    );
    expect(
      find.text(en.supervisorHomeClinic('2 Endodontics clinic')),
      findsOneWidget,
    );
    expect(find.text(en.supervisorHomeSteps), findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('test_nfr09_large_text_fits_on_a_small_phone_in_'
        '${locale.languageCode}', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await show(
        tester,
        busy(),
        locale: locale,
        view: SupervisorHomeView(
          onOpenApprovals: (_) {},
          onOpenClinic: (_) {},
          onOpenToRefer: () {},
          onOpenCasesToComplete: () {},
          onOpenReferrals: () {},
          onOpenDiagnosisQueue: () {},
          onOpenTransfer: () {},
        ),
        size: const Size(360, 2000),
      );

      expect(tester.takeException(), isNull);
      final cards = [
        for (final type in ['step', 'diagnosis'])
          tester.getSize(
            find.byKey(ValueKey('supervisorHome.approvals.$type')),
          ),
      ];
      expect(cards.first, cards.last);
    });
  }

  testWidgets('test_sv02_rows_open_their_screens', (tester) async {
    final opened = <Object>[];
    await show(
      tester,
      busy(),
      view: SupervisorHomeView(
        onOpenApprovals: opened.add,
        onOpenClinic: opened.add,
        onOpenToRefer: () => opened.add('to refer'),
        onOpenCasesToComplete: () => opened.add('to confirm'),
        onOpenReferrals: () => opened.add('referrals'),
        onOpenDiagnosisQueue: () => opened.add('queue'),
      ),
    );

    for (final key in [
      'supervisorHome.approvals.diagnosis',
      'supervisorHome.approvals.step',
      'supervisorHome.casesToComplete',
      'supervisorHome.clinic.4',
      'supervisorHome.toRefer',
      'supervisorHome.referrals',
      'supervisorHome.diagnosisQueue',
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
    }

    expect(opened, [
      ApprovalItemType.diagnosis,
      ApprovalItemType.step,
      'to confirm',
      4,
      'to refer',
      'referrals',
      'queue',
    ]);
  });

  testWidgets('test_sv02_loading_shows_the_spinner', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: supervisorHomeOverrides(FakeSupervisorHomeRepository()),
        child: harness(const SupervisorHomeView()),
      ),
    );

    expect(find.byType(LoadingState), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(LoadingState), findsNothing);
  });

  testWidgets('test_sv02_empty_state_when_nothing_waits', (tester) async {
    await show(tester, FakeSupervisorHomeRepository());

    expect(find.byKey(const ValueKey('supervisorHome.empty')), findsOneWidget);
    expect(find.text(ar.supervisorHomeEmpty), findsOneWidget);
    expect(find.text(ar.supervisorHomeApprovals), findsNothing);
  });

  testWidgets('test_sv02_error_shows_the_message_and_retries', (tester) async {
    const error = ApiError(code: ApiError.networkError, message: 'offline');
    final repository = busy()
      ..error = error
      ..failing = 'queue';
    await show(tester, repository);

    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text(error.localizedMessage(ar)), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsNothing);
    expect(countOf(tester, 'supervisorHome.diagnosisQueue'), '3');
  });

  group('transfer patient (P2.7f)', () {
    const tile = ValueKey('supervisorHome.transfer');

    testWidgets('test_sv09_transfer_patient_shows_when_it_can_open', (
      tester,
    ) async {
      var opened = 0;
      await show(
        tester,
        busy(),
        view: SupervisorHomeView(onOpenTransfer: () => opened++),
      );

      await tester.scrollUntilVisible(find.byKey(tile), 200);
      expect(find.text(ar.supervisorHomeTransferPatient), findsOneWidget);
      await tester.tap(find.byKey(tile));
      expect(opened, 1);
    });

    testWidgets('without onOpenTransfer there is no transfer tile', (
      tester,
    ) async {
      await show(tester, busy());
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.byKey(tile), findsNothing);
      expect(find.text(ar.supervisorHomeTransferPatient), findsNothing);
    });

    testWidgets('the transfer tile stays when nothing waits', (tester) async {
      await show(
        tester,
        FakeSupervisorHomeRepository(),
        view: SupervisorHomeView(onOpenTransfer: () {}),
      );

      expect(
        find.byKey(const ValueKey('supervisorHome.empty')),
        findsOneWidget,
      );
      expect(find.byKey(tile), findsOneWidget);
    });

    testWidgets('transfer patient reads in English', (tester) async {
      await show(
        tester,
        busy(),
        locale: const Locale('en'),
        view: SupervisorHomeView(onOpenTransfer: () {}),
      );

      await tester.scrollUntilVisible(find.byKey(tile), 200);
      expect(find.text(en.supervisorHomeTransferPatient), findsOneWidget);
    });
  });
}
