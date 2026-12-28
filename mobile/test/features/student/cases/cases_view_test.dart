import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/features/student/cases/view/case_view.dart';
import 'package:spu_dental/features/student/cases/view/step_submit_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import 'cases_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  late FakeCasesRepository repository;
  late FakeStepPhotos photos;

  Finder key(String name) => find.byKey(ValueKey(name));

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    FakeCasesRepository? cases,
    void Function(FakeStepPhotos photos)? seed,
    Locale locale = const Locale('ar'),
    Size size = const Size(1080, 3000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    repository = cases ?? FakeCasesRepository();
    photos = FakeStepPhotos();
    seed?.call(photos);
    await tester.pumpWidget(
      ProviderScope(
        overrides: casesOverrides(repository, photos),
        child: harness(screen, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeCasesRepository withStep(Map<String, Object?> step) =>
      FakeCasesRepository(aCase(second: step));

  bool enabled(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(key('case.submit')).onPressed != null;

  const caseView = CaseView(caseId: 9);
  const stepView = StepSubmitView(caseId: 9, stepId: 21);

  group('CaseView', () {
    for (final (locale, direction) in locales) {
      testWidgets('shows the patient, tooth, type and steps in $locale', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        await show(tester, caseView, locale: locale);

        expect(
          Directionality.of(tester.element(find.byType(CaseView))),
          direction,
        );
        expect(find.byType(PatientAlertBanner), findsOneWidget);
        expect(find.text('حساسية دوائية: بنسلين'), findsOneWidget);
        expect(find.text('سامر الخطيب'), findsOneWidget);
        expect(find.textContaining('معالجة لبية'), findsOneWidget);
        expect(find.textContaining(l10n.casesTooth(36)), findsOneWidget);
        final name = locale.languageCode == 'ar'
            ? 'تحضير القناة'
            : 'Canal preparation';
        expect(find.text(name), findsOneWidget);
        expect(
          tester.widget<Text>(find.text(name)).semanticsLabel,
          l10n.casesStepTitle(2, name),
        );
        expect(find.text(l10n.casesStepPending), findsOneWidget);
        expect(find.text(l10n.casesNeedsPhoto), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('test_us08_steps_show_the_grade_and_the_supervisor', (
      tester,
    ) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(
          aCase(
            second: approvedStepJson(
              id: 21,
              order: 2,
              gradeValue: null,
              gradeCode: 'pass',
            ),
          ),
        ),
      );

      expect(find.text(ar.casesGrade('8.5')), findsOneWidget);
      expect(find.text(ar.casesGrade(ar.gradingPass)), findsOneWidget);
      expect(find.text(ar.casesSupervisorName('د. سامي')), findsNWidgets(2));
      expect(find.text(ar.casesSupervisor(3)), findsNothing);
    });

    for (final (locale, _) in locales) {
      testWidgets('test_us08_names_the_supervisor_in_$locale', (tester) async {
        final l10n = lookupAppLocalizations(locale);
        final arabic = locale.languageCode == 'ar';
        await show(
          tester,
          caseView,
          locale: locale,
          cases: FakeCasesRepository(
            aCase(
              first: approvedStepJson(),
              // No name in the app's language: the other one is shown.
              second: approvedStepJson(
                id: 21,
                order: 2,
                supervisorAr: arabic ? '' : 'د. رنا',
                supervisorEn: arabic ? 'Dr Rana' : '',
              ),
            ),
          ),
        );

        final name = arabic ? 'د. سامي' : 'Dr Sami';
        final other = arabic ? 'Dr Rana' : 'د. رنا';
        expect(find.text(l10n.casesSupervisorName(name)), findsOneWidget);
        expect(find.text(l10n.casesSupervisorName(other)), findsOneWidget);
      });
    }

    testWidgets('a supervisor without a name is shown by number', (
      tester,
    ) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(
          aCase(
            first: approvedStepJson(supervisorAr: '', supervisorEn: ' '),
          ),
        ),
      );

      // Step 1 is decided; nobody decided on step 2.
      expect(find.text(ar.casesSupervisor(3)), findsOneWidget);
    });

    testWidgets('test_us08_a_case_counts_only_once_it_is_complete', (
      tester,
    ) async {
      final last = approvedStepJson(id: 21, order: 2);
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(aCase(second: last)),
      );
      expect(find.text(ar.casesStepsApproved(2, 2)), findsOneWidget);
      expect(find.text(ar.casesStatusOpen), findsOneWidget);
      expect(find.text(ar.casesReadyToComplete), findsOneWidget);
      expect(find.text(ar.casesStatusCompleted), findsNothing);
    });

    testWidgets('a complete case opens without its patient', (tester) async {
      await show(
        tester,
        caseView,
        cases:
            FakeCasesRepository(
                aCase(
                  second: approvedStepJson(id: 21, order: 2),
                  status: 'completed',
                ),
              )
              ..errors['patient'] = const ApiError(
                code: 'not_found',
                statusCode: 404,
              ),
      );

      expect(find.text(ar.casesStatusCompleted), findsOneWidget);
      expect(find.text(ar.casesPatientEnded), findsOneWidget);
      expect(find.text(ar.casesReadyToComplete), findsNothing);
    });

    testWidgets('the button opens the returned step before any other', (
      tester,
    ) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(
          aCase(first: stepJson(id: 20, order: 1), second: returnedStepJson()),
        ),
      );
      expect(find.text(ar.casesOpenStep(1)), findsNothing);

      await tester.tap(find.text(ar.casesFixStep(2)));
      await tester.pumpAndSettle();

      expect(tester.widget<StepSubmitView>(find.byType(StepSubmitView)).stepId, 21);
    });

    testWidgets('the button opens the next step to send', (tester) async {
      await show(tester, caseView);

      await tester.tap(find.text(ar.casesOpenStep(2)));
      await tester.pumpAndSettle();

      expect(tester.widget<StepSubmitView>(find.byType(StepSubmitView)).stepId, 21);
    });

    testWidgets('there is no button when nothing is left to do', (tester) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(
          aCase(second: approvedStepJson(id: 21, order: 2)),
        ),
      );
      expect(key('case.next'), findsNothing);
    });

    testWidgets('there is no button while the step before waits for a supervisor', (
      tester,
    ) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository(
          aCase(first: stepJson(id: 20, order: 1, status: 'submitted')),
        ),
      );
      expect(key('case.next'), findsNothing);
      // Its needs are still told, by the icon beside it.
      expect(find.bySemanticsLabel(RegExp(ar.casesNeedsPhoto)), findsWidgets);
    });

    for (final screen in const [caseView, stepView]) {
      testWidgets('${screen.runtimeType} fits a narrow phone with large text', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await show(
          tester,
          screen,
          cases: withStep(returnedStepJson()),
          size: const Size(900, 5000),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a returned step shows the comment in the list', (
      tester,
    ) async {
      await show(tester, caseView, cases: withStep(returnedStepJson()));

      expect(find.text(ar.casesStepReturned), findsOneWidget);
      expect(find.text('الصورة غير واضحة، أعد التصوير'), findsOneWidget);
    });

    testWidgets('a failed load shows the message and a retry', (tester) async {
      await show(
        tester,
        caseView,
        cases: FakeCasesRepository()
          ..errors['case'] = const ApiError(code: ApiError.networkError),
      );
      expect(key('case.error'), findsOneWidget);

      repository.errors.clear();
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();

      expect(find.text('سامر الخطيب'), findsOneWidget);
    });

    testWidgets('test_us06_a_sent_step_shows_as_waiting_for_approval', (
      tester,
    ) async {
      await show(
        tester,
        caseView,
        seed: (photos) => photos.seed(21, UploadState.uploaded, mediaId: 501),
      );

      await tester.tap(key('case.step.21'));
      await tester.pumpAndSettle();
      await tester.enterText(key('case.note'), 'تم التحضير');
      await tester.pump();
      await tester.tap(key('case.submit'));
      await tester.pumpAndSettle();

      expect(repository.submitted.single.$2.note, 'تم التحضير');
      expect(repository.submitted.single.$2.mediaIds, [501]);
      expect(find.byType(StepSubmitView), findsNothing);
      expect(find.text(ar.casesSubmitted), findsOneWidget);
      expect(find.text(ar.casesStepSubmitted), findsOneWidget);
    });
  });

  group('StepSubmitView', () {
    testWidgets(
      'test_us06_send_is_disabled_and_waiting_to_upload_until_uploaded',
      (tester) async {
        await show(tester, stepView);
        expect(enabled(tester), isFalse);
        expect(find.text(ar.casesPhotoMissing), findsOneWidget);

        await tester.tap(key('case.photo.camera'));
        await tester.pumpAndSettle();
        expect(enabled(tester), isFalse);
        expect(key('case.waitingToUpload'), findsOneWidget);
        expect(find.text(ar.uploadsWaiting), findsNWidgets(2));

        photos.setState(1, UploadState.uploaded, mediaId: 501);
        await tester.pumpAndSettle();
        expect(find.text(ar.uploadsUploaded), findsOneWidget);
        expect(key('case.waitingToUpload'), findsNothing);
        expect(enabled(tester), isTrue);
      },
    );

    testWidgets('test_us06_a_failed_upload_offers_retry_and_remove', (
      tester,
    ) async {
      await show(
        tester,
        stepView,
        seed: (photos) => photos.seed(21, UploadState.failed),
      );
      expect(find.text(ar.casesUploadFailedHint), findsOneWidget);
      expect(enabled(tester), isFalse);

      await tester.tap(key('case.upload.1.retry'));
      await tester.pumpAndSettle();
      expect(photos.retried, [1]);
      expect(key('case.waitingToUpload'), findsOneWidget);

      await tester.tap(key('case.upload.1.remove'));
      await tester.pumpAndSettle();
      expect(photos.removed, [1]);
      expect(find.text(ar.casesPhotoMissing), findsOneWidget);
    });

    testWidgets('a returned step shows the comment and is sent again', (
      tester,
    ) async {
      await show(tester, stepView, cases: withStep(returnedStepJson()));

      expect(find.text(ar.casesSupervisorComment), findsOneWidget);
      expect(find.text(ar.casesSupervisorName('د. سامي')), findsOneWidget);
      expect(find.text('الصورة غير واضحة، أعد التصوير'), findsOneWidget);
      expect(find.text('تم التحضير'), findsOneWidget);
      expect(find.text(ar.casesFilesSent(1)), findsOneWidget);
      expect(find.text(ar.casesResubmit), findsOneWidget);

      await tester.tap(key('case.photo.gallery'));
      await tester.pumpAndSettle();
      photos.setState(1, UploadState.uploaded, mediaId: 90);
      await tester.pumpAndSettle();
      await tester.enterText(key('case.note'), 'أعدت التصوير');
      await tester.pump();
      await tester.tap(key('case.submit'));
      await tester.pumpAndSettle();

      expect(repository.submitted.single.$2.note, 'أعدت التصوير');
      expect(repository.submitted.single.$2.mediaIds, [90]);
      expect(find.text(ar.casesSubmitted), findsOneWidget);
    });

    testWidgets('an X-ray step asks for an X-ray', (tester) async {
      await show(
        tester,
        stepView,
        cases: withStep(stepJson(photo: false, xray: true)),
        locale: const Locale('en'),
      );
      expect(find.text(en.casesXrayMissing), findsOneWidget);

      await tester.tap(key('case.xray.gallery'));
      await tester.pumpAndSettle();

      expect(photos.picks.single.kind, UploadKind.xray);
    });

    testWidgets('a step after one not approved says so and can be tried', (
      tester,
    ) async {
      await show(
        tester,
        stepView,
        cases:
            FakeCasesRepository(
                aCase(
                  first: stepJson(id: 20, order: 1),
                  second: stepJson(photo: false),
                ),
              )
              ..errors['submit'] = const ApiError(
                code: 'step_out_of_order',
                statusCode: 400,
              ),
      );
      expect(find.text(ar.casesEarlierSteps), findsOneWidget);

      await tester.tap(key('case.submit'));
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorStepOutOfOrder), findsOneWidget);
      expect(find.byType(StepSubmitView), findsOneWidget);
    });

    testWidgets('an approved step is read-only', (tester) async {
      await show(
        tester,
        stepView,
        cases: withStep(approvedStepJson(id: 21, order: 2)),
      );

      expect(key('case.submit'), findsNothing);
      expect(key('case.note'), findsNothing);
      expect(key('case.photo.camera'), findsNothing);
      expect(find.text(ar.casesNoNote), findsOneWidget);
      expect(find.text(ar.casesGrade('8.5')), findsOneWidget);
    });

    testWidgets('a step the case does not have says so', (tester) async {
      await show(tester, const StepSubmitView(caseId: 9, stepId: 99));

      expect(find.text(ar.casesStepNotFound), findsOneWidget);
    });
  });
}
