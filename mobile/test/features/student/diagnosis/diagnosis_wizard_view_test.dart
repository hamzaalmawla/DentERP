import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';

import '../../../shared/widgets/harness.dart';
import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// The wizard's shell, the X-ray step and the checklist.
void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  bool canSubmit(WidgetTester tester) =>
      tester.widget<FilledButton>(byKey('diagnosis.submit')).onPressed != null;

  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  for (final (locale, direction) in locales) {
    testWidgets('every step fits a small phone in ${locale.languageCode}', (
      tester,
    ) async {
      repository.stored = aDiagnosis(filled: true, xrays: [70]);
      final wizard = WizardDriver(tester, repository, xrays);
      // 360 × 640: an overflow fails the test.
      await wizard.show(locale: locale, size: const Size(900, 1600));
      for (final step in WizardStep.values) {
        await wizard.goTo(step);
        final body = byKey('diagnosis.step.${step.name}');
        expect(Directionality.of(tester.element(body)), direction);
      }
    });
  }

  testWidgets('a failed load shows the error and tries again', (tester) async {
    repository.error = const ApiError(code: 'not_found');
    await WizardDriver(tester, repository, xrays).show();
    expect(find.text(ar.apiErrorNotFound), findsOneWidget);
    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();
    expect(byKey('diagnosis.step.review'), findsOneWidget);
  });

  testWidgets('the system back button leads from a part to the checklist', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.xrays);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(wizard.state.step, WizardStep.review);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(byKey('open'), findsOneWidget);
  });

  group('leaving', () {
    testWidgets('with nothing changed closes at once', (tester) async {
      await WizardDriver(tester, repository, xrays).show();
      await leave(tester);
      expect(byKey('open'), findsOneWidget);
    });

    testWidgets('with answers not sent closes at once and keeps them', (
      tester,
    ) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.complaint);
      await wizard.enter('diagnosis.complaint', 'ألم');
      await wizard.goTo(WizardStep.review);
      await leave(tester);
      expect(find.text(ar.diagnosisLeaveMessage), findsNothing);
      expect(byKey('open'), findsOneWidget);
      await wizard.tap('open');
      expect(find.text('ألم'), findsOneWidget);
    });

    testWidgets('asks first when the phone could not keep the answers', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final wizard = WizardDriver(tester, repository, xrays, database: db);
      await wizard.show(step: WizardStep.complaint);
      await db.customStatement('DROP TABLE diagnosis_drafts');
      await wizard.enter('diagnosis.complaint', 'ألم');
      expect(find.text(ar.diagnosisDraftNotOnPhone), findsOneWidget);
      await wizard.goTo(WizardStep.review);
      await leave(tester);
      expect(find.text(ar.diagnosisLeaveMessage), findsOneWidget);
      await tester.tap(find.text(ar.widgetsCancel));
      await tester.pumpAndSettle();
      expect(find.text('ألم'), findsOneWidget);
      await leave(tester);
      await tester.tap(find.text(ar.diagnosisLeave));
      await tester.pumpAndSettle();
      expect(byKey('open'), findsOneWidget);
    });
  });

  group('X-rays', () {
    testWidgets('one is taken, waits, uploads and is removed', (tester) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.xrays);
      expect(find.text(ar.diagnosisXrayNone), findsOneWidget);
      await wizard.tap('diagnosis.xray.camera');
      expect(find.text(ar.uploadsWaiting), findsOneWidget);
      xrays.setState(1, UploadState.uploaded, mediaId: 70);
      await tester.pumpAndSettle();
      expect(find.text(ar.uploadsUploaded), findsOneWidget);
      await wizard.tap('diagnosis.xray.70.remove');
      expect(find.text(ar.diagnosisXrayNone), findsOneWidget);
    });

    testWidgets('a failed one can be tried again', (tester) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.xrays);
      await wizard.tap('diagnosis.xray.gallery');
      xrays.setState(1, UploadState.failed);
      await tester.pumpAndSettle();
      expect(find.text(ar.uploadsFailed), findsOneWidget);
      await wizard.tap('diagnosis.upload.1.retry');
      expect(xrays.retried, [1]);
      expect(find.text(ar.uploadsWaiting), findsOneWidget);
    });

    testWidgets('a refused camera says why', (tester) async {
      xrays.next = const CameraPermissionDeniedException();
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.xrays);
      await wizard.tap('diagnosis.xray.camera');
      expect(find.text(ar.uploadsCameraPermissionDenied), findsOneWidget);
    });
  });

  group('review and submit', () {
    testWidgets('lists what each step holds, and a tap opens the step', (
      tester,
    ) async {
      repository.stored = aDiagnosis(filled: true, xrays: [70]);
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(locale: const Locale('en'), step: WizardStep.review);
      expect(find.text(en.diagnosisReviewAlerts(1)), findsOneWidget);
      expect(find.text(en.diagnosisReviewTeeth(1)), findsOneWidget);
      expect(find.text(en.diagnosisReviewFindings(1)), findsOneWidget);
      expect(find.text('Calculus index: 2.00'), findsOneWidget);
      expect(find.textContaining(en.diagnosisReviewXrays(1)), findsOneWidget);
      await wizard.tap('diagnosis.review.chart');
      expect(byKey('diagnosis.step.chart'), findsOneWidget);
    });

    testWidgets('with a part missing leads there and cannot be sent', (
      tester,
    ) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.complaint);
      await wizard.tap('diagnosis.next');
      await wizard.goTo(WizardStep.review);
      // The part the student left says what is missing.
      expect(find.text(ar.diagnosisComplaintMissing), findsWidgets);
      expect(byKey('diagnosis.submit'), findsNothing);
      await wizard.tap('diagnosis.continue');
      expect(wizard.state.step, WizardStep.complaint);
      expect(repository.saved, isEmpty);
    });

    testWidgets('waits for an X-ray that is still uploading', (tester) async {
      repository.stored = aDiagnosis(filled: true);
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.xrays);
      await wizard.tap('diagnosis.xray.camera');
      await wizard.goTo(WizardStep.review);
      await wizard.tap('diagnosis.supervisor.3');
      await wizard.tap('diagnosis.submit');
      expect(find.text(ar.diagnosisXrayWaiting), findsOneWidget);
      expect(repository.saved, isEmpty);

      xrays.setState(1, UploadState.uploaded, mediaId: 70);
      await tester.pumpAndSettle();
      await wizard.tap('diagnosis.submit');
      expect(repository.saved.single.xrayMediaIds, [70]);
    });

    testWidgets('a refusal is shown and the wizard stays open', (tester) async {
      repository
        ..stored = aDiagnosis(filled: true)
        ..failing = 'submit'
        ..error = const ApiError(
          code: 'supervisor_not_in_scope',
          details: {'field': 'supervisor_id'},
        );
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.review);
      await wizard.tap('diagnosis.supervisor.8');
      await wizard.tap('diagnosis.submit');
      expect(find.text(ar.apiErrorSupervisorNotInScope), findsOneWidget);
      expect(byKey('diagnosis.step.review'), findsOneWidget);
    });

    for (final (locale, layla) in [
      (const Locale('ar'), 'د. ليلى حداد'),
      (const Locale('en'), 'Dr Layla Haddad'),
    ]) {
      testWidgets(
        'offers the supervisors of the diagnosis in ${locale.languageCode}',
        (tester) async {
          repository.stored = aDiagnosis(filled: true);
          final wizard = WizardDriver(tester, repository, xrays);
          await wizard.show(locale: locale, step: WizardStep.review);
          expect(repository.calls, contains('supervisors 12'));
          expect(find.text(layla), findsOneWidget);
          // No English name: the Arabic one is shown.
          expect(find.text('د. عمر ناصر'), findsOneWidget);
          expect(canSubmit(tester), isTrue);

          await wizard.tap('diagnosis.supervisor.3');
          await wizard.tap('diagnosis.submit');
          expect(repository.calls, contains('submit (12, 3)'));
        },
      );
    }

    testWidgets('says so when the clinic has no supervisor', (tester) async {
      repository
        ..stored = aDiagnosis(filled: true)
        ..supervisorList = const [];
      await WizardDriver(
        tester,
        repository,
        xrays,
      ).show(step: WizardStep.review);
      expect(byKey('diagnosis.supervisors.none'), findsOneWidget);
      expect(find.text(ar.diagnosisSupervisorNone), findsOneWidget);
      expect(canSubmit(tester), isFalse);
    });

    testWidgets('a failed list of supervisors can be loaded again', (
      tester,
    ) async {
      repository
        ..stored = aDiagnosis(filled: true)
        ..failing = 'supervisors'
        ..error = const ApiError(code: ApiError.networkError);
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.review);
      expect(canSubmit(tester), isFalse);
      repository.error = null;
      await wizard.tap('diagnosis.supervisors.retry');
      expect(byKey('diagnosis.supervisor.3'), findsOneWidget);
      expect(canSubmit(tester), isTrue);
    });
  });
}
