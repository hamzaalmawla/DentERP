import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/approvals/view/approvals_queue_view.dart';
import 'package:spu_dental/features/supervisor/approvals/view/diagnosis_review_view.dart';
import 'package:spu_dental/features/supervisor/approvals/view/to_refer_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import 'approvals_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeApprovalsRepository repository,
    Widget view, {
    Locale locale = const Locale('ar'),
    Size size = const Size(432, 960),
  }) async {
    tester.view.devicePixelRatio = 2.5;
    tester.view.physicalSize = size * 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: approvalsOverrides(repository),
        child: harness(view, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('queue', () {
    FakeApprovalsRepository busy() => FakeApprovalsRepository(
      items: [
        approval(clinicId: 9),
        approval(id: 2, type: 'step'),
        approval(id: 3),
      ],
      clinics: [
        clinic(),
        clinic(id: 9, number: '10', name: 'عيادة اللبية'),
      ],
    );

    testWidgets('test_sv04_queue_lists_waiting_items_in_arabic_rtl', (
      tester,
    ) async {
      await show(tester, busy(), const ApprovalsQueueView());

      expect(
        Directionality.of(tester.element(find.byType(ApprovalsQueueView))),
        TextDirection.rtl,
      );
      expect(find.text(ar.approvalsTitle), findsOneWidget);
      expect(
        find.byKey(const ValueKey('approvals.item.diagnosis.1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('approvals.item.step.2')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('approvals.item.diagnosis.3')),
        findsOneWidget,
      );
      expect(
        find.text(ar.approvalsStepItem(2, 'تحضير القناة')),
        findsOneWidget,
      );
      expect(
        find.text(ar.approvalsClinicChip('2 عيادة التشخيص', 2)),
        findsOneWidget,
      );
      expect(
        find.text(ar.approvalsClinicChip('10 عيادة اللبية', 1)),
        findsOneWidget,
      );
      // P1.16: who the work is for and by whom.
      expect(
        find.text(ar.approvalsPatient('مريض 2', '2026-000052')),
        findsOneWidget,
      );
      expect(find.text(ar.approvalsStudent('سارة')), findsNWidgets(3));
      expect(find.text(ar.approvalsPatientNo(52)), findsNothing);
    });

    testWidgets('test_p1_16_an_item_without_names_shows_the_patient_number', (
      tester,
    ) async {
      await show(
        tester,
        FakeApprovalsRepository(
          items: [approval(named: false)],
          clinics: [clinic()],
        ),
        const ApprovalsQueueView(),
      );

      expect(find.text(ar.approvalsPatientNo(51)), findsOneWidget);
      expect(find.textContaining(ar.approvalsStudent('')), findsNothing);
    });

    testWidgets('test_sv04_filter_by_clinic', (tester) async {
      await show(tester, busy(), const ApprovalsQueueView());

      await tester.ensureVisible(
        find.byKey(const ValueKey('approvals.clinic.9')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('approvals.clinic.9')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('approvals.item.diagnosis.1')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('approvals.item.step.2')), findsNothing);
      expect(
        find.byKey(const ValueKey('approvals.item.diagnosis.3')),
        findsNothing,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('approvals.clinic.all')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('approvals.clinic.all')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('approvals.item.step.2')),
        findsOneWidget,
      );
    });

    testWidgets(
      'opened on steps from the home, then a filter that hides everything',
      (tester) async {
        await show(
          tester,
          busy(),
          const ApprovalsQueueView(initialType: ApprovalItemType.step),
        );

        expect(
          find.byKey(const ValueKey('approvals.item.step.2')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('approvals.item.diagnosis.1')),
          findsNothing,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('approvals.clinic.9')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('approvals.clinic.9')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('approvals.filteredEmpty')),
          findsOneWidget,
        );
        expect(find.text(ar.approvalsFilteredEmpty), findsOneWidget);
      },
    );

    testWidgets('nothing waiting shows the empty state', (tester) async {
      await show(
        tester,
        FakeApprovalsRepository(items: const []),
        const ApprovalsQueueView(),
      );

      expect(find.byKey(const ValueKey('approvals.empty')), findsOneWidget);
      expect(find.text(ar.approvalsEmpty), findsOneWidget);
    });

    testWidgets('test_sv04_api_error_codes_shown_localized_and_retried', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository()
        ..error = const ApiError(code: ApiError.networkError);
      await show(tester, repository, const ApprovalsQueueView());

      expect(find.byType(ErrorState), findsOneWidget);
      expect(
        find.text(apiErrorMessageFor(ar, ApiError.networkError)),
        findsOneWidget,
      );

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('approvals.item.diagnosis.1')),
        findsOneWidget,
      );
    });

    testWidgets('a step is not tappable until the step review exists', (
      tester,
    ) async {
      await show(tester, busy(), const ApprovalsQueueView());

      final tile = tester.widget<ListTile>(
        find.descendant(
          of: find.byKey(const ValueKey('approvals.item.step.2')),
          matching: find.byType(ListTile),
        ),
      );
      expect(tile.onTap, isNull);
    });

    testWidgets(
      'a diagnosis opens its review and the queue loads again after',
      (tester) async {
        final repository = busy();
        int? opened;
        await show(
          tester,
          repository,
          ApprovalsQueueView(onOpenDiagnosis: (_, id) async => opened = id),
        );
        expect(repository.queueLoads, 1);

        await tester.tap(
          find.byKey(const ValueKey('approvals.item.diagnosis.3')),
        );
        await tester.pumpAndSettle();

        expect(opened, 3);
        expect(repository.queueLoads, 2);
      },
    );

    testWidgets('by default a diagnosis is pushed as the review screen', (
      tester,
    ) async {
      await show(tester, busy(), const ApprovalsQueueView());

      await tester.tap(
        find.byKey(const ValueKey('approvals.item.diagnosis.1')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DiagnosisReviewView), findsOneWidget);
      expect(find.text(ar.approvalsReviewTitle), findsOneWidget);
    });

    testWidgets('the queue reads in English left to right', (tester) async {
      await show(
        tester,
        busy(),
        const ApprovalsQueueView(),
        locale: const Locale('en'),
      );

      expect(
        Directionality.of(tester.element(find.byType(ApprovalsQueueView))),
        TextDirection.ltr,
      );
      expect(find.text(en.approvalsTitle), findsOneWidget);
      expect(
        find.text(en.approvalsStepItem(2, 'Canal preparation')),
        findsOneWidget,
      );
      expect(
        find.text(en.approvalsPatient('مريض 1', '2026-000051')),
        findsOneWidget,
      );
      expect(find.text(en.approvalsStudent('Sara')), findsNWidgets(3));
    });
  });

  group('review', () {
    const review = DiagnosisReviewView(diagnosisId: 1);

    testWidgets(
      'test_sv04_review_shows_every_section_read_only_in_arabic_rtl',
      (tester) async {
        await show(tester, FakeApprovalsRepository(), review);

        expect(
          Directionality.of(tester.element(find.byType(DiagnosisReviewView))),
          TextDirection.rtl,
        );
        expect(find.byType(PatientAlertBanner), findsOneWidget);
        expect(find.text('حساسية دوائية: بنسلين'), findsOneWidget);
        expect(find.text('سامر الخطيب'), findsOneWidget);
        expect(find.text('ألم في الرحى السفلية'), findsOneWidget);

        final sections = find.byKey(const ValueKey('review.sections'));
        Future<void> see(Finder finder) => tester.scrollUntilVisible(
          finder,
          200,
          scrollable: find
              .descendant(of: sections, matching: find.byType(Scrollable))
              .first,
        );

        await see(find.byKey(const ValueKey('review.history.1')));
        expect(find.text('${ar.approvalsAnswerYes}: بنسلين'), findsOneWidget);
        await see(find.byKey(const ValueKey('review.tooth.36')));
        await see(find.byKey(const ValueKey('review.teeth')));
        await see(find.byKey(const ValueKey('review.softTissue.1')));
        expect(find.text('اللسان'), findsOneWidget);
        await see(find.byKey(const ValueKey('review.indices')));
        expect(
          tester
              .widget<PeriodontalIndices>(find.byType(PeriodontalIndices))
              .onChanged,
          isNull,
        );
        await see(find.byKey(const ValueKey('review.xray.70')));
        expect(find.text('آفة ذروية على 36'), findsOneWidget);
        await see(find.byKey(const ValueKey('review.plan.5')));
        expect(find.text('التهاب لب غير ردود'), findsOneWidget);
        expect(find.text('معالجة لبية'), findsWidgets);

        expect(find.byKey(const ValueKey('review.approve')), findsOneWidget);
        expect(find.byKey(const ValueKey('review.return')), findsOneWidget);
      },
    );

    testWidgets('test_sv04_the_answers_with_no_open_with_a_tap', (tester) async {
      await show(tester, FakeApprovalsRepository(), review);
      // Only what the supervisor must notice at first, and how many answers there are.
      expect(find.byKey(const ValueKey('review.history.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('review.history.2')), findsNothing);

      await tester.tap(find.text(ar.approvalsShowAnswers(2)));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('review.history.2')), findsOneWidget);
      expect(find.text(ar.approvalsShowAnswers(2)), findsNothing);
    });

    testWidgets('test_sv04_the_teeth_open_to_look_at_only', (tester) async {
      await show(tester, FakeApprovalsRepository(), review);
      final button = find.byKey(const ValueKey('review.teeth'));
      await tester.scrollUntilVisible(
        button,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('review.sections')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      // The test machine has no 3D, so the squares show.
      expect(tester.widget<DentalChart>(find.byType(DentalChart)).readOnly, isTrue);
    });

    testWidgets('test_sv04_xray_opens_full_screen', (tester) async {
      await show(tester, FakeApprovalsRepository(), review);
      final sections = find.byKey(const ValueKey('review.sections'));
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('review.xray.70')),
        200,
        scrollable: find
            .descendant(of: sections, matching: find.byType(Scrollable))
            .first,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('review.xray.70')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('review.xray.70')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('review.xrayFull')), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text(ar.approvalsXrayLabel(1)), findsOneWidget);
    });

    testWidgets('test_us13_approve_after_confirming', (tester) async {
      final repository = FakeApprovalsRepository();
      var decided = 0;
      await show(
        tester,
        repository,
        DiagnosisReviewView(diagnosisId: 1, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('review.approve')));
      await tester.pumpAndSettle();
      expect(find.text(ar.approvalsApproveTitle), findsOneWidget);
      await tester.tap(find.text(ar.approvalsApprove).last);
      await tester.pumpAndSettle();

      expect(repository.approved, [1]);
      expect(decided, 1);
      expect(find.text(ar.approvalsApproved), findsOneWidget);
      expect(find.byKey(const ValueKey('review.status')), findsOneWidget);
      expect(find.text(ar.approvalsStatusApproved), findsOneWidget);
    });

    testWidgets('cancelling the confirm dialog approves nothing', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository();
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('review.approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.widgetsCancel));
      await tester.pumpAndSettle();

      expect(repository.approved, isEmpty);
    });

    testWidgets('test_us13_return_blocked_without_a_comment', (tester) async {
      final repository = FakeApprovalsRepository();
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('review.return')));
      await tester.pumpAndSettle();

      FilledButton send() => tester.widget<FilledButton>(
        find.byKey(const ValueKey('review.returnSend')),
      );
      expect(send().onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('review.returnComment')),
        '   ',
      );
      await tester.pumpAndSettle();
      expect(send().onPressed, isNull);
      expect(find.text(ar.approvalsReturnCommentRequired), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('review.returnSend')));
      await tester.pumpAndSettle();
      expect(repository.returned, isEmpty);
    });

    testWidgets('test_us13_return_with_a_comment_sends_it_to_the_student', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository();
      var decided = 0;
      await show(
        tester,
        repository,
        DiagnosisReviewView(diagnosisId: 1, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('review.return')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('review.returnComment')),
        'أكمل القصة الطبية',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('review.returnSend')));
      await tester.pumpAndSettle();

      expect(repository.returned, [(1, 'أكمل القصة الطبية')]);
      expect(decided, 1);
      expect(find.text(ar.approvalsReturned), findsOneWidget);
      expect(find.text(ar.approvalsStatusReturned), findsOneWidget);
    });

    testWidgets('test_us13_api_error_codes_shown_localized', (tester) async {
      final repository = FakeApprovalsRepository()
        ..failing = 'approve'
        ..error = const ApiError(code: 'own_work', statusCode: 403);
      var decided = 0;
      await show(
        tester,
        repository,
        DiagnosisReviewView(diagnosisId: 1, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('review.approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.approvalsApprove).last);
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorOwnWork), findsOneWidget);
      expect(decided, 0);
      expect(find.byKey(const ValueKey('review.approve')), findsOneWidget);
    });

    testWidgets('a server comment_required is shown localized too', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository()
        ..failing = 'return'
        ..error = const ApiError(code: 'comment_required', statusCode: 400);
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('review.return')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('review.returnComment')),
        'x',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('review.returnSend')));
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorCommentRequired), findsOneWidget);
    });

    testWidgets('a load failure is shown localized and retried', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository()
        ..failing = 'diagnosis'
        ..error = const ApiError(code: 'not_found', statusCode: 404);
      await show(tester, repository, review);

      expect(find.byKey(const ValueKey('review.error')), findsOneWidget);
      expect(find.text(apiErrorMessageFor(ar, 'not_found')), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review.approve')), findsOneWidget);
    });

    testWidgets('an approved diagnosis shows its status and no actions', (
      tester,
    ) async {
      await show(
        tester,
        FakeApprovalsRepository(diagnosis: aDiagnosis(status: 'approved')),
        review,
      );

      expect(find.byKey(const ValueKey('review.approve')), findsNothing);
      expect(find.byKey(const ValueKey('review.return')), findsNothing);
      expect(find.text(ar.approvalsStatusApproved), findsOneWidget);
    });

    testWidgets('a resubmitted diagnosis shows the last return comment', (
      tester,
    ) async {
      await show(
        tester,
        FakeApprovalsRepository(
          diagnosis: aDiagnosis(returnComment: 'أضف الصورة الشعاعية'),
        ),
        review,
      );

      expect(
        find.byKey(const ValueKey('review.previousComment')),
        findsOneWidget,
      );
      expect(find.text('أضف الصورة الشعاعية'), findsOneWidget);
    });

    testWidgets('the review reads in English left to right', (tester) async {
      await show(
        tester,
        FakeApprovalsRepository(),
        review,
        locale: const Locale('en'),
      );

      expect(
        Directionality.of(tester.element(find.byType(DiagnosisReviewView))),
        TextDirection.ltr,
      );
      expect(find.text(en.approvalsReviewTitle), findsOneWidget);
      expect(find.text(en.approvalsApprove), findsOneWidget);
      expect(find.text(en.approvalsReturn), findsOneWidget);
    });
  });

  group('small phone, large text', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final (name, view) in [
        ('queue', const ApprovalsQueueView() as Widget),
        ('review', const DiagnosisReviewView(diagnosisId: 1)),
        ('diagnoses to refer', const ToReferView()),
      ]) {
        testWidgets('test_nfr09_${name}_fits_in_${locale.languageCode}', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await show(
            tester,
            FakeApprovalsRepository(),
            view,
            locale: locale,
            size: const Size(360, 640),
          );
          expect(tester.takeException(), isNull);

          await tester.drag(
            find.byType(ListView).first,
            const Offset(0, -5000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('refer plan items (P2.7e)', () {
    const refer = ValueKey('review.refer');

    Future<int Function()> showWithRefer(
      WidgetTester tester,
      String status, {
      bool withRefer = true,
      Locale locale = const Locale('ar'),
    }) async {
      var referred = 0;
      await show(
        tester,
        FakeApprovalsRepository(diagnosis: aDiagnosis(status: status)),
        DiagnosisReviewView(
          diagnosisId: 1,
          onRefer: withRefer ? (_) => referred++ : null,
        ),
        locale: locale,
      );
      return () => referred;
    }

    testWidgets('test_sv05_an_approved_diagnosis_offers_refer_plan_items', (
      tester,
    ) async {
      final referred = await showWithRefer(tester, 'approved');

      expect(find.byKey(refer), findsOneWidget);
      expect(find.text(ar.approvalsReferPlanItems), findsOneWidget);
      expect(find.text(ar.approvalsStatusApproved), findsOneWidget);

      await tester.tap(find.byKey(refer));
      await tester.pumpAndSettle();
      expect(referred(), 1);
    });

    testWidgets('refer plan items reads in English', (tester) async {
      await showWithRefer(tester, 'approved', locale: const Locale('en'));

      expect(find.text(en.approvalsReferPlanItems), findsOneWidget);
    });

    for (final status in ['submitted', 'returned', 'draft']) {
      testWidgets('a $status diagnosis does not offer refer plan items', (
        tester,
      ) async {
        await showWithRefer(tester, status);

        expect(find.byKey(refer), findsNothing);
      });
    }

    testWidgets('without onRefer an approved diagnosis offers no referral', (
      tester,
    ) async {
      await showWithRefer(tester, 'approved', withRefer: false);

      expect(find.byKey(refer), findsNothing);
      expect(find.text(ar.approvalsStatusApproved), findsOneWidget);
    });

    testWidgets('test_sv05_approving_stays_and_offers_the_referral', (
      tester,
    ) async {
      final repository = FakeApprovalsRepository();
      var decided = 0;
      var referred = 0;
      await show(
        tester,
        repository,
        DiagnosisReviewView(
          diagnosisId: 1,
          onDecided: (_) => decided++,
          onRefer: (_) => referred++,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('review.approve')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.approvalsApprove).last);
      await tester.pumpAndSettle();

      expect(repository.approved, [1]);
      expect(decided, 0);
      expect(find.text(ar.approvalsApprovedReferNow), findsOneWidget);
      await tester.tap(find.byKey(refer));
      expect(referred, 1);
    });

    testWidgets('a return still closes the review', (tester) async {
      final repository = FakeApprovalsRepository();
      var decided = 0;
      await show(
        tester,
        repository,
        DiagnosisReviewView(
          diagnosisId: 1,
          onDecided: (_) => decided++,
          onRefer: (_) {},
        ),
      );

      await tester.tap(find.byKey(const ValueKey('review.return')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('review.returnComment')),
        'أكمل القصة الطبية',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('review.returnSend')));
      await tester.pumpAndSettle();

      expect(repository.returned, [(1, 'أكمل القصة الطبية')]);
      expect(decided, 1);
    });
  });

  group('diagnoses to refer (T-CAGWW12G0Z48J)', () {
    testWidgets('test_sv05_lists_the_approved_diagnoses_to_refer_in_arabic', (
      tester,
    ) async {
      final opened = <int>[];
      final repository = FakeApprovalsRepository(
        toReferItems: [
          toRefer(),
          toRefer(id: 2, items: 1, patientName: ''),
        ],
      );
      await show(
        tester,
        repository,
        ToReferView(onOpen: (_, id) async => opened.add(id)),
      );

      expect(
        Directionality.of(tester.element(find.byType(ToReferView))),
        TextDirection.rtl,
      );
      expect(find.text(ar.toReferTitle), findsOneWidget);
      expect(
        find.text(ar.approvalsPatient('مريض 1', '2026-000051')),
        findsOneWidget,
      );
      expect(find.text(ar.approvalsPatientNo(52)), findsOneWidget);
      expect(find.text(ar.toReferItems(2)), findsOneWidget);
      expect(find.text(ar.toReferItems(1)), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('toRefer.item.2')));
      await tester.pumpAndSettle();

      expect(opened, [2]);
      expect(repository.toReferLoads, 2);
    });

    testWidgets('an empty list says so', (tester) async {
      await show(
        tester,
        FakeApprovalsRepository(toReferItems: const []),
        const ToReferView(),
      );

      expect(find.byKey(const ValueKey('toRefer.empty')), findsOneWidget);
      expect(find.text(ar.toReferEmpty), findsOneWidget);
    });

    testWidgets('a failure is shown localized and retried', (tester) async {
      final repository = FakeApprovalsRepository()
        ..error = const ApiError(code: 'permission_denied');
      await show(tester, repository, const ToReferView());

      expect(
        find.text(
          const ApiError(code: 'permission_denied').localizedMessage(ar),
        ),
        findsOneWidget,
      );

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('toRefer.item.1')), findsOneWidget);
    });

    testWidgets('the list reads in English', (tester) async {
      await show(
        tester,
        FakeApprovalsRepository(),
        const ToReferView(),
        locale: const Locale('en'),
      );

      expect(find.text(en.toReferTitle), findsOneWidget);
      expect(find.text(en.toReferItems(2)), findsOneWidget);
    });
  });
}
