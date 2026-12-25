import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/features/sensor/view/sensor_images_view.dart';
import 'package:spu_dental/features/student/cases/view/step_submit_view.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/supervisor/clinic_today/view/clinic_today_view.dart';

import '../../shared/widgets/harness.dart';
import '../student/cases/cases_fixtures.dart';
import '../student/diagnosis/diagnosis_fixtures.dart';
import '../student/diagnosis/wizard_harness.dart' hide ar;
import '../supervisor/clinic_today/clinic_today_fixtures.dart';
import 'sensor_fixtures.dart';

/// Where the sensor images open from, on Android only (US-27).
void main() {
  Finder key(String name) => find.byKey(ValueKey(name));

  Future<void> attach(WidgetTester tester, String button) async {
    await tester.ensureVisible(key(button));
    await tester.pumpAndSettle();
    await tester.tap(key(button));
    await tester.pumpAndSettle();
    await tester.tap(key('sensor.image.e2'));
    await tester.pumpAndSettle();
    await tester.tap(key('sensor.attach'));
    await tester.pumpAndSettle();
  }

  group('the X-ray step of the diagnosis', () {
    testWidgets('test_us27_attach_queues_the_image_as_an_xray', (tester) async {
      final xrays = FakeDiagnosisXrays();
      final repository = FakeDiagnosisRepository()
        ..stored = aDiagnosis(filled: true);
      final wizard = WizardDriver(
        tester,
        repository,
        xrays,
        overrides: sensorOverrides(seated()),
      );
      await wizard.show(step: WizardStep.xrays);
      await attach(tester, 'diagnosis.xray.sensor');

      expect(xrays.attached.single.$1, pngBytes);
      expect(xrays.attached.single.$3, patientId);
      expect(xrays.items.single.kind, UploadKind.xray);
      expect(xrays.picks, isEmpty);
    });

    testWidgets('has no sensor button where the PC cannot be reached', (
      tester,
    ) async {
      final repository = FakeDiagnosisRepository()
        ..stored = aDiagnosis(filled: true);
      final wizard = WizardDriver(
        tester,
        repository,
        FakeDiagnosisXrays(),
        overrides: sensorOverrides(seated(), supported: false),
      );
      await wizard.show(step: WizardStep.xrays);

      expect(find.byIcon(Icons.sensors), findsNothing);
      expect(key('diagnosis.xray.gallery'), findsOneWidget);
    });
  });

  group('the step submit screen', () {
    late FakeStepPhotos photos;

    Future<void> show(
      WidgetTester tester, {
      required bool photo,
      required bool xray,
    }) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      photos = FakeStepPhotos();
      final repository = FakeCasesRepository(
        aCase(
          second: stepJson(photo: photo, xray: xray),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...casesOverrides(repository, photos),
            ...sensorOverrides(seated()),
          ],
          child: harness(const StepSubmitView(caseId: 9, stepId: 21)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('test_us27_attach_queues_the_image_as_an_xray', (tester) async {
      await show(tester, photo: false, xray: true);
      await attach(tester, 'case.xray.sensor');

      expect(photos.attached.single, (pngBytes, 21, 51));
      expect(photos.picks, isEmpty);
    });

    testWidgets('a photo is not taken from the sensor', (tester) async {
      await show(tester, photo: true, xray: false);
      // The X-ray section, always there, has the only one.
      expect(find.byIcon(Icons.sensors), findsOneWidget);
      expect(key('case.xray.sensor'), findsOneWidget);
      expect(key('case.photo.sensor'), findsNothing);
    });
  });

  group('Clinic today', () {
    Future<int> open(WidgetTester tester, List<Override> overrides) async {
      var opened = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...clinicTodayOverrides(FakeClinicTodayRepository()),
            ...overrides,
          ],
          child: harness(ClinicTodayView(onOpenSensorImages: () => opened++)),
        ),
      );
      await tester.pumpAndSettle();
      final button = key('clinicToday.sensorImages');
      if (button.evaluate().isNotEmpty) await tester.tap(button);
      return opened;
    }

    testWidgets('test_sv16_opens_the_sensor_images', (tester) async {
      expect(await open(tester, sensorOverrides(seated())), 1);
    });

    testWidgets('has no button where the PC cannot be reached', (tester) async {
      expect(
        await open(tester, sensorOverrides(seated(), supported: false)),
        0,
      );
      expect(find.byType(SensorImagesView), findsNothing);
    });
  });
}
