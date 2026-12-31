import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/cases/view/step_submit_view.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/supervisor/approvals/view/diagnosis_review_view.dart';
import 'package:spu_dental/features/supervisor/clinic_today/view/clinic_today_view.dart';
import 'package:spu_dental/features/supervisor/step_review/view/step_review_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../shared/widgets/harness.dart';
import '../student/cases/cases_fixtures.dart';
import '../student/diagnosis/diagnosis_fixtures.dart';
import '../student/diagnosis/wizard_harness.dart' hide ar;
import '../supervisor/approvals/approvals_fixtures.dart' as approvals;
import '../supervisor/clinic_today/clinic_today_fixtures.dart';
import '../supervisor/step_review/step_review_fixtures.dart' as review;
import 'sensor_fixtures.dart';

/// Where the sensor images open from, and what a taken one becomes (US-27).
void main() {
  Finder key(String name) => find.byKey(ValueKey(name));
  final mediaId = FakeSensorRepository.mediaIdOf(2);

  Future<void> attach(WidgetTester tester, String button) async {
    await tester.ensureVisible(key(button));
    await tester.pumpAndSettle();
    await tester.tap(key(button));
    await tester.pumpAndSettle();
    await tester.tap(key('sensor.image.2'));
    await tester.pumpAndSettle();
    await tester.tap(key('sensor.attach'));
    await tester.pumpAndSettle();
  }

  group('the X-ray step of the diagnosis', () {
    late FakeDiagnosisXrays xrays;
    late FakeSensorRepository sensor;

    Future<WizardDriver> show(WidgetTester tester) async {
      xrays = FakeDiagnosisXrays();
      sensor = seated();
      final repository = FakeDiagnosisRepository()
        ..stored = aDiagnosis(filled: true);
      final wizard = WizardDriver(
        tester,
        repository,
        xrays,
        overrides: sensorOverrides(sensor),
      );
      await wizard.show(step: WizardStep.xrays);
      return wizard;
    }

    testWidgets('test_us27_a_taken_image_is_an_xray_of_the_diagnosis', (
      tester,
    ) async {
      final wizard = await show(tester);
      final before = wizard.state.form.xrayMediaIds;
      await attach(tester, 'diagnosis.xray.sensor');

      expect(sensor.attached, [(2, patientId)]);
      expect(wizard.state.form.xrayMediaIds, [...before, mediaId]);
      expect(key('diagnosis.xray.$mediaId'), findsOneWidget);
      // The server has it: nothing is uploaded.
      expect(xrays.items, isEmpty);
      expect(xrays.picks, isEmpty);
    });

    testWidgets('test_us27_an_image_taken_twice_is_there_once', (tester) async {
      final wizard = await show(tester);
      final before = wizard.state.form.xrayMediaIds;
      await attach(tester, 'diagnosis.xray.sensor');
      await attach(tester, 'diagnosis.xray.sensor');
      expect(wizard.state.form.xrayMediaIds, [...before, mediaId]);

      // Also after the student took it off.
      await wizard.tap('diagnosis.xray.$mediaId.remove');
      expect(wizard.state.form.xrayMediaIds, before);
      await attach(tester, 'diagnosis.xray.sensor');
      expect(wizard.state.form.xrayMediaIds, [...before, mediaId]);
      expect(wizard.state.form.removedMediaIds, isEmpty);
    });
  });

  group('the step submit screen', () {
    late FakeStepPhotos photos;
    late FakeCasesRepository repository;
    late FakeSensorRepository sensor;

    Future<void> show(
      WidgetTester tester, {
      required bool photo,
      required bool xray,
    }) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      photos = FakeStepPhotos();
      sensor = seated();
      repository = FakeCasesRepository(
        aCase(
          second: stepJson(photo: photo, xray: xray),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...casesOverrides(repository, photos),
            ...sensorOverrides(sensor),
          ],
          child: harness(const StepSubmitView(caseId: 9, stepId: 21)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('test_us27_a_taken_image_is_sent_with_the_step', (
      tester,
    ) async {
      await show(tester, photo: false, xray: true);
      FilledButton submit() => tester.widget(key('case.submit'));
      expect(submit().onPressed, isNull);

      await tester.tap(key('case.xray.add'));
      await tester.pumpAndSettle();
      await attach(tester, 'case.xray.sensor');
      expect(sensor.attached, [(2, 51)]);
      expect(key('case.sensorXray.$mediaId'), findsOneWidget);
      expect(photos.picks, isEmpty);

      await tester.tap(key('case.submit'));
      await tester.pumpAndSettle();
      expect(repository.submitted.single.$2.mediaIds, [mediaId]);
    });

    testWidgets('test_us27_an_image_taken_twice_is_there_once', (tester) async {
      await show(tester, photo: false, xray: true);
      await tester.tap(key('case.xray.add'));
      await tester.pumpAndSettle();
      await attach(tester, 'case.xray.sensor');
      await tester.tap(key('case.xray.add'));
      await tester.pumpAndSettle();
      await attach(tester, 'case.xray.sensor');
      expect(key('case.sensorXray.$mediaId'), findsOneWidget);

      await tester.tap(key('case.sensorXray.$mediaId.remove'));
      await tester.pumpAndSettle();
      expect(key('case.sensorXray.$mediaId'), findsNothing);
      expect(tester.widget<FilledButton>(key('case.submit')).onPressed, isNull);
    });

    testWidgets('a photo is not taken from the sensor', (tester) async {
      await show(tester, photo: true, xray: false);
      await tester.tap(key('case.photo.add'));
      await tester.pumpAndSettle();
      expect(key('case.photo.camera'), findsOneWidget);
      expect(find.byIcon(Icons.sensors), findsNothing);
      expect(key('case.photo.sensor'), findsNothing);
    });
  });

  group('a supervisor who reviews', () {
    final ar = lookupAppLocalizations(const Locale('ar'));

    Future<void> show(
      WidgetTester tester,
      Widget view,
      List<Override> overrides,
      FakeSensorRepository sensor,
    ) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [...overrides, ...sensorOverrides(sensor)],
          child: harness(view),
        ),
      );
      await tester.pumpAndSettle();
    }

    const step = StepReviewView(caseId: 9, stepId: 21);
    const diagnosis = DiagnosisReviewView(diagnosisId: 1);

    testWidgets('test_sv16_adds_a_sensor_image_to_the_step', (tester) async {
      final repository = review.FakeStepReviewRepository();
      final sensor = seated();
      await show(tester, step, review.stepReviewOverrides(repository), sensor);
      await attach(tester, 'stepReview.sensor');

      expect(sensor.attached, [(2, 51)]);
      expect(repository.xraysAdded, [(21, mediaId)]);
      expect(find.text(ar.sensorAttached), findsOneWidget);
      await tester.drag(key('stepReview.photo.81'), const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(key('stepReview.photo.$mediaId'), findsOneWidget);
      // The step still waits for the decision.
      expect(key('stepReview.approve'), findsOneWidget);
    });

    testWidgets('test_sv16_adds_a_sensor_image_to_the_diagnosis', (
      tester,
    ) async {
      final repository = approvals.FakeApprovalsRepository();
      final sensor = seated();
      await show(
        tester,
        diagnosis,
        approvals.approvalsOverrides(repository),
        sensor,
      );
      await tester.scrollUntilVisible(
        key('review.sensor'),
        200,
        scrollable: find
            .descendant(
              of: key('review.sections'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await attach(tester, 'review.sensor');

      expect(sensor.attached, [(2, repository.stored.patientId)]);
      expect(repository.xraysAdded, [(1, mediaId)]);
      expect(find.text(ar.sensorAttached), findsOneWidget);
      expect(key('review.approve'), findsOneWidget);
    });

    testWidgets('a refusal is shown and nothing is added', (tester) async {
      final repository = review.FakeStepReviewRepository()
        ..error = const ApiError(code: 'step_status')
        ..failing = 'addXray';
      await show(
        tester,
        step,
        review.stepReviewOverrides(repository),
        seated(),
      );
      await attach(tester, 'stepReview.sensor');

      expect(find.text(ar.sensorAttached), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(repository.xraysAdded, isEmpty);
    });

    testWidgets('an empty list speaks to a supervisor', (tester) async {
      await show(
        tester,
        step,
        review.stepReviewOverrides(review.FakeStepReviewRepository()),
        FakeSensorRepository([]),
      );
      await tester.tap(key('stepReview.sensor'));
      await tester.pumpAndSettle();

      expect(find.text(ar.sensorEmptySupervisor), findsOneWidget);
    });

    testWidgets('test_sv16_an_approved_step_or_diagnosis_takes_no_image', (
      tester,
    ) async {
      await show(
        tester,
        step,
        review.stepReviewOverrides(
          review.FakeStepReviewRepository(
            detail: review.aCase(step: review.stepJson(status: 'approved')),
          ),
        ),
        seated(),
      );
      expect(key('stepReview.sensor'), findsNothing);

      final repository = approvals.FakeApprovalsRepository();
      repository.stored = repository.stored.copyWith(
        status: DiagnosisStatus.approved,
      );
      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        diagnosis,
        approvals.approvalsOverrides(repository),
        seated(),
      );
      expect(key('review.status'), findsOneWidget);
      expect(key('review.sensor'), findsNothing);
    });
  });

  group('Clinic today', () {
    testWidgets('test_sv16_opens_the_sensor_images', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: clinicTodayOverrides(FakeClinicTodayRepository()),
          child: harness(ClinicTodayView(onOpenSensorImages: () => opened++)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(key('clinicToday.sensorImages'));
      expect(opened, 1);
    });
  });
}
