import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/step_review/view/step_review_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/grading/grading.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import 'step_review_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  const review = StepReviewView(caseId: 9, stepId: 21);

  Future<void> show(
    WidgetTester tester,
    FakeStepReviewRepository repository,
    Widget view, {
    Locale locale = const Locale('ar'),
    LookupsRepository? lookups,
    Size size = const Size(432, 1200),
  }) async {
    tester.view.devicePixelRatio = 2.5;
    tester.view.physicalSize = size * 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: stepReviewOverrides(repository, lookups: lookups),
        child: harness(view, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeStepReviewRepository withScheme(int? schemeId) =>
      FakeStepReviewRepository(
        detail: aCase(step: stepJson(schemeId: schemeId)),
      );

  /// Taps [finder] and counts the tap in [taps].
  Future<void> Function(Finder finder) counter(
    WidgetTester tester,
    List<Finder> taps,
  ) => (finder) async {
    taps.add(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  };

  testWidgets('test_sv07_shows_the_step_note_photos_and_grade_in_arabic_rtl', (
    tester,
  ) async {
    await show(tester, FakeStepReviewRepository(), review);

    expect(
      Directionality.of(tester.element(find.byType(StepReviewView))),
      TextDirection.rtl,
    );
    expect(find.byType(PatientAlertBanner), findsOneWidget);
    // The header: the step over the patient and the tooth.
    expect(
      find.text('سامر الخطيب · ${ar.stepReviewTooth(36)}'),
      findsOneWidget,
    );
    expect(
      find.textContaining(ar.stepReviewFileNo('2026-0051')),
      findsOneWidget,
    );
    expect(find.text(ar.stepReviewStep(2, 'تحضير القناة')), findsOneWidget);
    expect(
      find.text(
        '${ar.stepReviewCase('معالجة لبية')} · ${ar.stepReviewTooth(36)}',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('stepReview.photo.80')), findsOneWidget);
    expect(find.byKey(const ValueKey('stepReview.photo.81')), findsOneWidget);
    expect(find.byType(NumericGradeInput), findsOneWidget);
    expect(find.text(ar.gradingRange('0', '10')), findsOneWidget);
    expect(find.byKey(const ValueKey('stepReview.approve')), findsOneWidget);
    expect(find.byKey(const ValueKey('stepReview.return')), findsOneWidget);
    expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('stepReview.note')),
      100,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('stepReview.sections')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('تم تحضير القناة حتى الطول العامل'), findsOneWidget);
  });

  testWidgets('test_sv07_photo_opens_full_screen_with_zoom', (tester) async {
    await show(tester, FakeStepReviewRepository(), review);

    await tester.tap(find.byKey(const ValueKey('stepReview.photo.81')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('stepReview.photoFull')), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text(ar.stepReviewPhotoLabel(2)), findsOneWidget);
  });

  testWidgets('a step without photos or note says so', (tester) async {
    await show(
      tester,
      FakeStepReviewRepository(
        detail: aCase(
          step: stepJson(note: '', media: const []),
        ),
      ),
      review,
    );

    expect(find.text(ar.stepReviewNoPhotos), findsOneWidget);
    expect(find.text(ar.stepReviewNoNote), findsOneWidget);
  });

  group('two taps', () {
    testWidgets('test_us07_numeric_grade_approval_takes_2_taps_after_opening', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository();
      final taps = <Finder>[];
      final tap = counter(tester, taps);
      await show(tester, repository, review);

      await tap(find.byKey(const ValueKey('grade-key-9')));
      await tap(find.byKey(const ValueKey('stepReview.approve')));

      expect(taps, hasLength(2));
      expect(repository.approved.single.$1, 21);
      expect(repository.approved.single.$2.gradeValue, '9');
      expect(find.text(ar.stepReviewApproved), findsOneWidget);
    });

    testWidgets('test_nfr08_two_digit_grade_approval_takes_2_taps', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository();
      final taps = <Finder>[];
      final tap = counter(tester, taps);
      await show(tester, repository, review);

      await tap(find.byKey(const ValueKey('grade-quick-10')));
      await tap(find.byKey(const ValueKey('stepReview.approve')));

      expect(taps, hasLength(2));
      expect(repository.approved.single.$2.gradeValue, '10');
    });

    testWidgets('test_us07_code_grade_approval_takes_2_taps_after_opening', (
      tester,
    ) async {
      final repository = withScheme(2);
      final taps = <Finder>[];
      final tap = counter(tester, taps);
      await show(tester, repository, review);

      await tap(find.byKey(const ValueKey('grade-code-B')));
      await tap(find.byKey(const ValueKey('stepReview.approve')));

      expect(taps, hasLength(2));
      expect(repository.approved.single.$2.gradeCode, 'B');
    });

    testWidgets('test_us07_pass_fail_approval_takes_2_taps_after_opening', (
      tester,
    ) async {
      final repository = withScheme(3);
      final taps = <Finder>[];
      final tap = counter(tester, taps);
      await show(tester, repository, review);

      await tap(find.text(ar.gradingPass));
      await tap(find.byKey(const ValueKey('stepReview.approve')));

      expect(taps, hasLength(2));
      expect(repository.approved.single.$2.gradeCode, Grade.passCode);
    });
  });

  group('small phone', () {
    const small = Size(360, 640);

    for (final (scheme, grade) in [
      (1, 'grade-quick-10'),
      (2, 'grade-code-B'),
    ]) {
      testWidgets('test_nfr08_two_taps_without_scrolling_scheme_$scheme', (
        tester,
      ) async {
        final repository = withScheme(scheme);
        final taps = <Finder>[];
        final tap = counter(tester, taps);
        await show(tester, repository, review, size: small);
        expect(find.byType(PatientAlertBanner), findsOneWidget);

        await tap(find.byKey(ValueKey(grade)).hitTestable());
        await tap(
          find.byKey(const ValueKey('stepReview.approve')).hitTestable(),
        );

        expect(taps, hasLength(2));
        expect(repository.approved, hasLength(1));
      });
    }

    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final scheme in [1, 2, 3, null]) {
        testWidgets('test_nfr09_large_text_fits_in_${locale.languageCode}_'
            'scheme_$scheme', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await show(
            tester,
            withScheme(scheme),
            review,
            locale: locale,
            size: small,
          );
          expect(tester.takeException(), isNull);

          await tester.drag(
            find.byKey(const ValueKey('stepReview.sections')),
            const Offset(0, -3000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('a common grade in the bar and the pad show the same number', (
    tester,
  ) async {
    await show(tester, FakeStepReviewRepository(), review);
    String shown() =>
        tester.widget<Text>(find.byKey(const ValueKey('grade-value'))).data!;
    final quick = find.byKey(const ValueKey('grade-quick-10'));

    await tester.tap(quick);
    await tester.pumpAndSettle();
    expect(shown(), '10');

    await tester.tap(quick);
    await tester.pumpAndSettle();
    expect(shown(), '');
    expect(find.text(ar.stepReviewGradeRequired), findsOneWidget);

    // A number outside the range stays on the pad with its error.
    await tester.tap(find.byKey(const ValueKey('grade-key-1')));
    await tester.tap(find.byKey(const ValueKey('grade-key-2')));
    await tester.pumpAndSettle();
    expect(shown(), '12');
    expect(find.text(ar.gradingOutOfRange), findsOneWidget);
  });

  testWidgets('a long step name takes a second line instead of being cut', (
    tester,
  ) async {
    const long = 'صورة شعاعية قبل المعالجة وتأكيد التشخيص';
    double bar() => tester.getSize(find.byType(AppBar)).height;
    await show(
      tester,
      FakeStepReviewRepository(
        detail: aCase(step: {...stepJson(), 'name_ar': 'فتح'}),
      ),
      review,
      size: const Size(360, 800),
    );
    final short = bar();

    await tester.pumpWidget(const SizedBox());
    await show(
      tester,
      FakeStepReviewRepository(
        detail: aCase(step: {...stepJson(), 'name_ar': long}),
      ),
      review,
      size: const Size(360, 800),
    );
    expect(bar(), greaterThan(short));
    expect(
      tester.widget<Text>(find.text(ar.stepReviewStep(2, long))).maxLines,
      2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('one photo fills the width', (tester) async {
    await show(
      tester,
      FakeStepReviewRepository(
        detail: aCase(step: stepJson(media: const [80])),
      ),
      review,
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('stepReview.photo.80'))).width,
      432 - 2 * 16,
    );
  });

  testWidgets('test_us07_approve_waits_for_a_grade_that_fits', (tester) async {
    final repository = FakeStepReviewRepository();
    await show(tester, repository, review);

    FilledButton approve() => tester.widget<FilledButton>(
      find.byKey(const ValueKey('stepReview.approve')),
    );
    expect(approve().onPressed, isNull);
    expect(find.text(ar.stepReviewGradeRequired), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('grade-key-1')));
    await tester.tap(find.byKey(const ValueKey('grade-key-1')));
    await tester.pumpAndSettle();
    expect(approve().onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('stepReview.approve')));
    await tester.pumpAndSettle();
    expect(repository.approved, isEmpty);
  });

  testWidgets('a step without a scheme is approved in one tap', (tester) async {
    final repository = withScheme(null);
    await show(tester, repository, review);

    expect(find.text(ar.stepReviewNoGrade), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stepReview.approve')));
    await tester.pumpAndSettle();

    expect(repository.approved.single.$2.gradeValue, isNull);
    expect(repository.approved.single.$2.gradeCode, '');
  });

  testWidgets('a missing scheme blocks approval and refreshes the lists', (
    tester,
  ) async {
    final lookups = FakeLookupsRepository(
      stepLookups(schemes: const [numericScheme]),
      refreshed: stepLookups(),
    );
    await show(tester, withScheme(3), review, lookups: lookups);

    expect(find.text(ar.stepReviewSchemeMissing), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('stepReview.approve')),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('stepReview.refreshLookups')));
    await tester.pumpAndSettle();

    expect(lookups.refreshes, 1);
    expect(find.byType(PassFailGradeInput), findsOneWidget);
  });

  testWidgets('after approving a step before the last the screen closes', (
    tester,
  ) async {
    final repository = FakeStepReviewRepository(
      detail: aCase(
        first: stepJson(id: 20, order: 1),
        step: stepJson(status: 'pending', media: const []),
      ),
    );
    var decided = 0;
    await show(
      tester,
      repository,
      StepReviewView(caseId: 9, stepId: 20, onDecided: (_) => decided++),
    );

    await tester.tap(find.byKey(const ValueKey('grade-key-7')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stepReview.approve')));
    await tester.pumpAndSettle();

    expect(decided, 1);
    expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);
  });

  group('return', () {
    testWidgets('test_us07_return_blocked_without_a_comment', (tester) async {
      final repository = FakeStepReviewRepository();
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('stepReview.return')));
      await tester.pumpAndSettle();

      FilledButton send() => tester.widget<FilledButton>(
        find.byKey(const ValueKey('stepReview.returnSend')),
      );
      expect(send().onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('stepReview.returnComment')),
        '   ',
      );
      await tester.pumpAndSettle();
      expect(send().onPressed, isNull);
      expect(find.text(ar.stepReviewReturnCommentRequired), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('stepReview.returnSend')));
      await tester.pumpAndSettle();
      expect(repository.returned, isEmpty);
    });

    testWidgets('test_us07_return_with_a_comment_sends_it_to_the_student', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository();
      var decided = 0;
      await show(
        tester,
        repository,
        StepReviewView(caseId: 9, stepId: 21, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('stepReview.return')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('stepReview.returnComment')),
        'الصورة غير واضحة',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stepReview.returnSend')));
      await tester.pumpAndSettle();

      expect(repository.returned, [(21, 'الصورة غير واضحة')]);
      expect(decided, 1);
      expect(find.text(ar.stepReviewReturned), findsOneWidget);
      expect(find.text(ar.stepReviewStatusReturned), findsOneWidget);
    });

    testWidgets('a server comment_required is shown localized', (tester) async {
      final repository = FakeStepReviewRepository()
        ..failing = 'return'
        ..error = const ApiError(code: 'comment_required', statusCode: 400);
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('stepReview.return')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('stepReview.returnComment')),
        'x',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stepReview.returnSend')));
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorCommentRequired), findsOneWidget);
    });
  });

  group('complete', () {
    testWidgets('test_us16_approving_the_last_step_offers_complete', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository();
      var decided = 0;
      await show(
        tester,
        repository,
        StepReviewView(caseId: 9, stepId: 21, onDecided: (_) => decided++),
      );
      expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('grade-key-8')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('stepReview.approve')));
      await tester.pumpAndSettle();

      expect(decided, 0);
      expect(find.byKey(const ValueKey('stepReview.complete')), findsOneWidget);
      expect(find.text(ar.stepReviewReadyToComplete), findsOneWidget);
    });

    testWidgets('test_us16_confirm_case_complete', (tester) async {
      final repository = FakeStepReviewRepository(
        detail: aCase(
          step: stepJson(status: 'approved', gradeValue: '9.00'),
        ),
      );
      var decided = 0;
      await show(
        tester,
        repository,
        StepReviewView(caseId: 9, stepId: 21, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('stepReview.complete')));
      await tester.pumpAndSettle();
      expect(find.text(ar.stepReviewCompleteTitle), findsOneWidget);
      await tester.tap(find.text(ar.stepReviewComplete).last);
      await tester.pumpAndSettle();

      expect(repository.completed, [9]);
      expect(decided, 1);
      expect(find.text(ar.stepReviewCompleted), findsOneWidget);
      expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);
      expect(find.text(ar.stepReviewCaseCompleted), findsOneWidget);
    });

    testWidgets('cancelling the confirm dialog completes nothing', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository(
        detail: aCase(
          step: stepJson(status: 'approved', gradeValue: '9.00'),
        ),
      );
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('stepReview.complete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.widgetsCancel));
      await tester.pumpAndSettle();

      expect(repository.completed, isEmpty);
    });

    testWidgets('test_us16_complete_hidden_while_a_step_is_not_approved', (
      tester,
    ) async {
      await show(
        tester,
        FakeStepReviewRepository(
          detail: aCase(step: stepJson(status: 'returned')),
        ),
        review,
      );

      expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);
      expect(find.byKey(const ValueKey('stepReview.approve')), findsNothing);
      expect(find.text(ar.stepReviewStatusReturned), findsOneWidget);
    });

    testWidgets('an approved step shows the grade it was given', (
      tester,
    ) async {
      await show(
        tester,
        FakeStepReviewRepository(
          detail: aCase(
            step: stepJson(status: 'approved', gradeValue: '9.50'),
            caseStatus: 'completed',
            readyToComplete: false,
          ),
        ),
        review,
      );

      expect(find.byKey(const ValueKey('stepReview.approve')), findsNothing);
      expect(find.byKey(const ValueKey('stepReview.complete')), findsNothing);
      expect(find.text('9.50'), findsOneWidget);
      expect(find.text(ar.stepReviewCaseCompleted), findsOneWidget);
    });
  });

  group('errors', () {
    testWidgets('test_us07_api_error_codes_shown_localized', (tester) async {
      final repository = FakeStepReviewRepository()
        ..failing = 'approve'
        ..error = const ApiError(code: 'invalid_grade', statusCode: 400);
      var decided = 0;
      await show(
        tester,
        repository,
        StepReviewView(caseId: 9, stepId: 21, onDecided: (_) => decided++),
      );

      await tester.tap(find.byKey(const ValueKey('grade-key-9')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('stepReview.approve')));
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorInvalidGrade), findsOneWidget);
      expect(decided, 0);
      expect(find.byKey(const ValueKey('stepReview.approve')), findsOneWidget);
    });

    testWidgets('test_us16_complete_error_shown_localized', (tester) async {
      final repository =
          FakeStepReviewRepository(
              detail: aCase(
                step: stepJson(status: 'approved', gradeValue: '9.00'),
              ),
            )
            ..failing = 'complete'
            ..error = const ApiError(
              code: 'steps_not_approved',
              statusCode: 409,
            );
      await show(tester, repository, review);

      await tester.tap(find.byKey(const ValueKey('stepReview.complete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.stepReviewComplete).last);
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorStepsNotApproved), findsOneWidget);
      expect(find.byKey(const ValueKey('stepReview.complete')), findsOneWidget);
    });

    testWidgets('a load failure is shown localized and retried', (
      tester,
    ) async {
      final repository = FakeStepReviewRepository()
        ..failing = 'case'
        ..error = const ApiError(code: 'not_found', statusCode: 404);
      await show(tester, repository, review);

      expect(find.byKey(const ValueKey('stepReview.error')), findsOneWidget);
      expect(find.text(apiErrorMessageFor(ar, 'not_found')), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('stepReview.approve')), findsOneWidget);
    });

    testWidgets('a step no longer in the case says so', (tester) async {
      await show(
        tester,
        FakeStepReviewRepository(),
        const StepReviewView(caseId: 9, stepId: 404),
      );

      expect(find.text(ar.stepReviewNotFound), findsOneWidget);
      expect(find.byKey(const ValueKey('stepReview.approve')), findsNothing);
    });
  });

  testWidgets('the review reads in English left to right', (tester) async {
    await show(
      tester,
      FakeStepReviewRepository(),
      review,
      locale: const Locale('en'),
    );

    expect(
      Directionality.of(tester.element(find.byType(StepReviewView))),
      TextDirection.ltr,
    );
    expect(
      find.text(en.stepReviewStep(2, 'Canal preparation')),
      findsOneWidget,
    );
    expect(find.text(en.stepReviewApprove), findsOneWidget);
  });
}
