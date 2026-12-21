import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/referrals/view/assign_referral_view.dart';
import 'package:spu_dental/features/supervisor/referrals/view/create_referral_view.dart';
import 'package:spu_dental/features/supervisor/referrals/view/referrals_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/referrals.dart';

import '../../../shared/widgets/harness.dart';
import 'referrals_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeReferralsRepository repository,
    Widget child, {
    Locale locale = const Locale('ar'),
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: referralsOverrides(repository),
        child: harness(child, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('inbox and sent list', () {
    testWidgets('test_us15_inbox_shows_status_and_age_in_arabic_rtl', (
      tester,
    ) async {
      await show(tester, FakeReferralsRepository(), const ReferralsView());

      expect(
        Directionality.of(tester.element(find.byType(ReferralsView))),
        TextDirection.rtl,
      );
      expect(find.text(ar.referralsTitle), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.card.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.card.2')), findsOneWidget);
      expect(find.text('معالجة لبية للرحى 36'), findsOneWidget);
      expect(find.text(ar.referralsStatusSent), findsWidgets);
      expect(find.text(ar.referralsStatusAccepted), findsWidgets);
      expect(find.text(ar.referralsAge(2)), findsOneWidget);
      expect(find.text(ar.referralsAge(5)), findsOneWidget);
      expect(find.text(ar.referralsFrom('2 عيادة التشخيص')), findsWidgets);
      expect(
        find.text(ar.referralsPatient('سارة الأحمد', '2026-000051')),
        findsWidgets,
      );
      expect(find.text(ar.referralsPatientNo(51)), findsNothing);
      expect(find.byKey(const ValueKey('referrals.accept.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.reject.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.assign.1')), findsNothing);
      expect(find.byKey(const ValueKey('referrals.assign.2')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.accept.2')), findsNothing);
    });

    testWidgets('test_us14_sent_list_shows_my_referrals_without_actions', (
      tester,
    ) async {
      await show(tester, FakeReferralsRepository(), const ReferralsView());

      await tester.tap(find.text(ar.referralsSent));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('referrals.card.3')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.card.4')), findsOneWidget);
      expect(find.text(ar.referralsTo('10 عيادة المداواة ٢')), findsWidgets);
      expect(find.text(ar.referralsAge(0)), findsOneWidget);
      expect(find.text(ar.referralsStatusRejected), findsWidgets);
      expect(find.byKey(const ValueKey('referrals.accept.3')), findsNothing);
      expect(find.byKey(const ValueKey('referrals.assign.3')), findsNothing);
    });

    testWidgets('test_p1_17_the_card_names_the_patient_in_english', (
      tester,
    ) async {
      await show(
        tester,
        FakeReferralsRepository(
          incoming: [referral(patientName: 'Sara Ahmad')],
        ),
        const ReferralsView(),
        locale: const Locale('en'),
      );

      expect(
        find.text(en.referralsPatient('Sara Ahmad', '2026-000051')),
        findsOneWidget,
      );
    });

    testWidgets('test_p1_17_a_card_without_a_name_shows_the_patient_number', (
      tester,
    ) async {
      await show(
        tester,
        FakeReferralsRepository(incoming: [referral(patientName: '')]),
        const ReferralsView(),
      );

      expect(find.text(ar.referralsPatientNo(51)), findsOneWidget);
    });

    testWidgets('the status filter shows one status', (tester) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, const ReferralsView());

      await tester.tap(find.byKey(const ValueKey('referrals.in.status.sent')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('referrals.card.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.card.2')), findsNothing);
    });

    testWidgets('an empty inbox says so', (tester) async {
      await show(
        tester,
        FakeReferralsRepository(incoming: []),
        const ReferralsView(),
      );

      expect(find.byKey(const ValueKey('referrals.in.empty')), findsOneWidget);
      expect(find.text(ar.referralsInboxEmpty), findsOneWidget);
    });

    testWidgets('a failed load shows the localized error and retries', (
      tester,
    ) async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: ApiError.networkError)
        ..failing = 'list';
      await show(tester, repository, const ReferralsView());

      expect(find.byKey(const ValueKey('referrals.in.error')), findsOneWidget);
      expect(find.text(ar.apiErrorNetworkError), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('referrals.card.1')), findsOneWidget);
    });

    testWidgets('test_us15_accept_confirms_and_shows_the_new_status', (
      tester,
    ) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, const ReferralsView());

      await tester.tap(find.byKey(const ValueKey('referrals.accept.1')));
      await tester.pumpAndSettle();
      expect(find.text(ar.referralsAcceptTitle), findsOneWidget);
      await tester.tap(find.text(ar.referralsAccept).last);
      await tester.pumpAndSettle();

      expect(repository.accepted, [1]);
      expect(find.text(ar.referralsAccepted), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.assign.1')), findsOneWidget);
    });

    testWidgets('test_us15_reject_cannot_be_sent_without_a_reason', (
      tester,
    ) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, const ReferralsView());

      await tester.tap(find.byKey(const ValueKey('referrals.reject.1')));
      await tester.pumpAndSettle();
      final send = find.byKey(const ValueKey('referrals.rejectSend'));
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('referrals.rejectReason')),
        '   ',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      expect(find.text(ar.referralsRejectReasonRequired), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('referrals.rejectReason')),
        'لا مقاعد هذا الفصل',
      );
      await tester.pump();
      await tester.tap(send);
      await tester.pumpAndSettle();

      expect(repository.rejected, [(1, 'لا مقاعد هذا الفصل')]);
      expect(find.text(ar.referralsRejected), findsOneWidget);
    });

    testWidgets('a refused action shows the shared localized message', (
      tester,
    ) async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: 'referral_status', statusCode: 409)
        ..failing = 'accept';
      await show(tester, repository, const ReferralsView());

      await tester.tap(find.byKey(const ValueKey('referrals.accept.1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.referralsAccept).last);
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorReferralStatus), findsOneWidget);
    });

    testWidgets('test_us15_assign_opens_the_eligible_students', (tester) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, const ReferralsView());

      await tester.tap(find.byKey(const ValueKey('referrals.assign.2')));
      await tester.pumpAndSettle();
      expect(find.byType(AssignReferralView), findsOneWidget);
      expect(repository.candidateLoads, [2]);

      await tester.tap(find.byKey(const ValueKey('referrals.candidate.8')));
      await tester.pumpAndSettle();
      expect(
        find.text(ar.referralsAssignConfirmMessage('عمر نجار')),
        findsOneWidget,
      );
      await tester.tap(find.text(ar.referralsAssign).last);
      await tester.pumpAndSettle();

      expect(repository.assigned, [(2, 8)]);
      expect(find.byType(AssignReferralView), findsNothing);
      expect(find.text(ar.referralsAssigned), findsOneWidget);
      expect(find.text(ar.referralsStatusAssigned), findsWidgets);
    });

    testWidgets('the list reads left to right in English', (tester) async {
      await show(
        tester,
        FakeReferralsRepository(),
        const ReferralsView(),
        locale: const Locale('en'),
      );

      expect(
        Directionality.of(tester.element(find.byType(ReferralsView))),
        TextDirection.ltr,
      );
      expect(find.text(en.referralsInbox), findsOneWidget);
      expect(find.text(en.referralsAge(2)), findsOneWidget);
    });
  });

  group('assign student', () {
    testWidgets('test_us15_only_eligible_students_are_offered_with_progress', (
      tester,
    ) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, const AssignReferralView(referralId: 2));

      expect(find.text(ar.referralsChooseStudent), findsOneWidget);
      expect(
        find.byKey(const ValueKey('referrals.candidate.7')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('referrals.candidate.8')),
        findsOneWidget,
      );
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.text('ليلى حداد'), findsOneWidget);
      expect(find.text(ar.referralsProgress(1, 4)), findsOneWidget);
      expect(find.text(ar.referralsProgress(3, 4)), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
    });

    testWidgets('names follow the app language', (tester) async {
      await show(
        tester,
        FakeReferralsRepository(),
        const AssignReferralView(referralId: 2),
        locale: const Locale('en'),
      );

      expect(find.text('Layla Haddad'), findsOneWidget);
      expect(find.text(en.referralsProgress(3, 4)), findsOneWidget);
    });

    testWidgets('no eligible student says so', (tester) async {
      await show(
        tester,
        FakeReferralsRepository(candidates: []),
        const AssignReferralView(referralId: 2),
      );

      expect(
        find.byKey(const ValueKey('referrals.candidates.empty')),
        findsOneWidget,
      );
    });

    testWidgets('a refused assignment stays on the list with the message', (
      tester,
    ) async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: 'student_not_eligible', statusCode: 400)
        ..failing = 'assign';
      await show(tester, repository, const AssignReferralView(referralId: 2));

      await tester.tap(find.byKey(const ValueKey('referrals.candidate.7')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.referralsAssign).last);
      await tester.pumpAndSettle();

      expect(find.byType(AssignReferralView), findsOneWidget);
      expect(find.text(ar.apiErrorStudentNotEligible), findsOneWidget);
    });
  });

  group('create referral', () {
    Referral? created;

    /// Builds and scrolls to [finder]; the form's list builds its children lazily.
    Future<void> reveal(WidgetTester tester, Finder finder) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          100,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }

    Widget createView() =>
        CreateReferralView(diagnosisId: 1, onCreated: (r) => created = r);

    setUp(() => created = null);

    testWidgets('test_us14_blocked_items_are_disabled_with_the_reason', (
      tester,
    ) async {
      await show(tester, FakeReferralsRepository(), createView());

      expect(find.text(ar.referralsCreateTitle), findsOneWidget);
      CheckboxListTile tile(int id) => tester.widget<CheckboxListTile>(
        find.byKey(ValueKey('referrals.item.$id')),
      );
      expect(tile(5).enabled, isNot(false));
      expect(tile(6).enabled, isFalse);
      expect(tile(8).enabled, isFalse);
      expect(tile(9).enabled, isFalse);
      expect(find.text(ar.referralsItemInOpenReferral), findsNWidgets(2));
      expect(find.text(ar.referralsItemNotPlanned), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('referrals.item.6')));
      await tester.pump();
      expect(tile(6).value, isFalse);
    });

    testWidgets('test_us14_clinics_follow_the_department_of_the_chosen_items', (
      tester,
    ) async {
      await show(tester, FakeReferralsRepository(), createView());

      expect(find.text(ar.referralsChooseItemsFirst), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.clinic.12')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('referrals.item.5')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('referrals.clinic.12')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.clinic.13')), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.clinic.14')), findsNothing);
      expect(find.byKey(const ValueKey('referrals.clinic.15')), findsNothing);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const ValueKey('referrals.item.7')),
            )
            .enabled,
        isFalse,
      );
      expect(find.text(ar.referralsItemOtherDepartment), findsOneWidget);
    });

    testWidgets('test_us14_create_sends_the_referral_and_reports_it', (
      tester,
    ) async {
      final repository = FakeReferralsRepository();
      await show(tester, repository, createView());
      final submit = find.byKey(const ValueKey('referrals.submit'));

      await tester.tap(find.byKey(const ValueKey('referrals.item.5')));
      await tester.pumpAndSettle();
      await reveal(tester, submit);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      final clinic = find.byKey(const ValueKey('referrals.clinic.12'));
      await reveal(tester, clinic);
      await tester.tap(clinic);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('referrals.procedure')),
        'معالجة لبية',
      );
      await tester.enterText(
        find.byKey(const ValueKey('referrals.note')),
        'ألم ليلي',
      );
      await tester.pumpAndSettle();
      await reveal(tester, submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(repository.created.single, {
        'diagnosis_id': 1,
        'plan_item_ids': [5],
        'to_clinic_id': 12,
        'procedure': 'معالجة لبية',
        'note': 'ألم ليلي',
      });
      expect(created?.id, 40);
    });

    testWidgets('a diagnosis not yet approved cannot be referred', (
      tester,
    ) async {
      await show(
        tester,
        FakeReferralsRepository(diagnosis: aDiagnosis(status: 'submitted')),
        createView(),
      );

      expect(find.text(ar.referralsNotApproved), findsOneWidget);
      expect(find.byKey(const ValueKey('referrals.submit')), findsNothing);
    });

    testWidgets('a refused create shows the shared localized message', (
      tester,
    ) async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: 'clinic_department_mismatch')
        ..failing = 'create';
      await show(tester, repository, createView());

      await tester.tap(find.byKey(const ValueKey('referrals.item.5')));
      await tester.pumpAndSettle();
      final clinic = find.byKey(const ValueKey('referrals.clinic.12'));
      await reveal(tester, clinic);
      await tester.tap(clinic);
      await tester.pumpAndSettle();
      final submit = find.byKey(const ValueKey('referrals.submit'));
      await reveal(tester, submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(
        find.text(
          const ApiError(code: 'clinic_department_mismatch')
              .localizedMessage(ar),
        ),
        findsOneWidget,
      );
      expect(created, isNull);
    });
  });
}
