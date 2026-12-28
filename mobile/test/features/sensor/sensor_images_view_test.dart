import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/sensor/view/sensor_image_view.dart';
import 'package:spu_dental/features/sensor/view/sensor_images_view.dart';
import 'package:spu_dental/features/sensor/view/sensor_picture.dart';
import 'package:spu_dental/features/sensor/viewmodel/sensor_images_view_model.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../shared/widgets/harness.dart';
import 'sensor_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  const offline = ApiError(code: ApiError.networkError);
  Finder key(String name) => find.byKey(ValueKey(name));

  /// What the student took; empty while the screen is open.
  late List<int?> taken;
  late DateTime now;

  /// Opens the list from a page under it: a student's, or without [patientId] a supervisor's.
  Future<void> show(
    WidgetTester tester,
    FakeSensorRepository repository, {
    int? patientId = 51,
    Locale locale = const Locale('ar'),
  }) async {
    taken = [];
    now = DateTime(2026, 12, 27, 12);
    await tester.pumpWidget(
      ProviderScope(
        overrides: sensorOverrides(repository, clock: () => now),
        child: harness(
          Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () async => taken.add(
                await Navigator.of(context).push<int>(
                  MaterialPageRoute(
                    builder: (_) => SensorImagesView(patientId: patientId),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
          locale: locale,
        ),
      ),
    );
    await tester.tap(key('open'));
    await tester.pumpAndSettle();
  }

  /// Lets the app ask the server again.
  Future<void> nextAnswer(WidgetTester tester) async {
    await tester.pump(SensorImagesViewModel.every);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, int id) async {
    await tester.tap(key('sensor.image.$id'));
    await tester.pumpAndSettle();
    expect(find.byType(SensorImageView), findsOneWidget);
  }

  void lifecycle(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  for (final (locale, direction) in locales) {
    testWidgets('test_us27_lists_the_newest_image_first_in_$locale', (
      tester,
    ) async {
      await show(tester, seated(), locale: locale);

      final list = find.byType(SensorImagesView);
      expect(Directionality.of(tester.element(list)), direction);
      expect(
        find.text(lookupAppLocalizations(locale).sensorTitle),
        findsOneWidget,
      );
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Patient New'), lessThan(top('Patient Old')));
      expect(find.byType(SensorPicture), findsNWidgets(2));
      final picture = tester.getCenter(find.byType(SensorPicture).first).dx;
      final name = tester.getCenter(find.text('Patient New')).dx;
      expect(picture > name, direction == TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  }

  group('asking the server', () {
    testWidgets('test_us27_a_new_image_appears_by_itself', (tester) async {
      final repository = seated();
      await show(tester, repository);

      repository.listed = [
        sensorImage(3, label: 'Patient C'),
        ...repository.listed,
      ];
      await nextAnswer(tester);

      expect(find.text('Patient C'), findsOneWidget);
      expect(find.text('Patient Old'), findsOneWidget);
    });

    testWidgets('stops when the screen is closed', (tester) async {
      final repository = seated();
      await show(tester, repository);
      Navigator.of(tester.element(find.byType(SensorImagesView))).pop();
      await tester.pumpAndSettle();
      final asked = repository.asked;

      await tester.pump(const Duration(minutes: 2));

      expect(repository.asked, asked);
      expect(taken, [null]);
    });

    testWidgets('stops in the background and starts again after it', (
      tester,
    ) async {
      final repository = seated();
      await show(tester, repository);
      final asked = repository.asked;

      lifecycle(tester, toBackground);
      await tester.pump(const Duration(seconds: 30));
      expect(repository.asked, asked);

      lifecycle(tester, toForeground);
      await tester.pumpAndSettle();
      expect(repository.asked, asked + 1);
      await nextAnswer(tester);
      expect(repository.asked, asked + 2);
    });

    testWidgets('old images are not shown when the app comes back', (
      tester,
    ) async {
      final repository = seated();
      await show(tester, repository);
      lifecycle(tester, toBackground);
      // The phone slept: its timers did not run.
      now = now.add(const Duration(minutes: 5));
      final gate = Completer<void>();
      repository
        ..listed = []
        ..listGate = gate.future;

      lifecycle(tester, toForeground);
      await tester.pump();
      expect(find.text('Patient New'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(key('sensor.empty'), findsOneWidget);
    });

    testWidgets('one question at a time', (tester) async {
      final repository = seated();
      await show(tester, repository);
      final asked = repository.asked;
      final gate = Completer<void>();
      repository.listGate = gate.future;

      await tester.pump(SensorImagesViewModel.every);
      await tester.pump(SensorImagesViewModel.every * 3);

      expect(repository.asked, asked + 1);
      gate.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('a failure can be retried', (tester) async {
      final repository = seated()..listError = offline;
      await show(tester, repository);
      expect(find.text(ar.apiErrorNetworkError), findsOneWidget);

      repository.listError = null;
      await tester.tap(
        find.descendant(
          of: key('sensor.error'),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Patient New'), findsOneWidget);
    });

    testWidgets('a short failure keeps the list and says so', (tester) async {
      final repository = seated();
      await show(tester, repository);

      repository.listError = offline;
      await nextAnswer(tester);
      expect(key('sensor.notCurrent'), findsOneWidget);
      expect(find.text('Patient New'), findsOneWidget);

      repository.listError = null;
      await nextAnswer(tester);
      expect(key('sensor.notCurrent'), findsNothing);
    });

    testWidgets('test_br16_a_longer_failure_empties_the_list', (tester) async {
      final repository = seated();
      await show(tester, repository);

      repository.listError = offline;
      await tester.pump(SensorImagesViewModel.keepFor);
      await tester.pumpAndSettle();

      expect(find.text('Patient New'), findsNothing);
      expect(key('sensor.error'), findsOneWidget);
    });

    testWidgets('test_br16_a_refusal_empties_the_list_at_once', (tester) async {
      final repository = seated();
      await show(tester, repository);

      repository.listError = const ApiError(
        code: 'permission_denied',
        statusCode: 403,
      );
      await nextAnswer(tester);

      expect(find.text('Patient New'), findsNothing);
      expect(find.text(ar.apiErrorPermissionDenied), findsOneWidget);
    });
  });

  group('student (ST-16)', () {
    testWidgets('sees why there is nothing', (tester) async {
      await show(tester, FakeSensorRepository([]));
      expect(find.text(ar.sensorEmptyStudent), findsOneWidget);
    });

    testWidgets('test_us27_takes_the_opened_image_for_the_patient', (
      tester,
    ) async {
      final repository = seated();
      await show(tester, repository);
      await open(tester, 2);
      await tester.tap(key('sensor.attach'));
      await tester.pumpAndSettle();

      expect(repository.attached, [(2, 51)]);
      expect(taken, [FakeSensorRepository.mediaIdOf(2)]);
      expect(find.byType(SensorImagesView), findsNothing);
    });

    testWidgets('test_us27_a_double_tap_takes_the_image_once', (tester) async {
      final gate = Completer<void>();
      final repository = seated()..attachGate = gate.future;
      await show(tester, repository);
      await open(tester, 2);
      await tester.tap(key('sensor.attach'));
      await tester.tap(key('sensor.attach'));
      await tester.pump();
      await tester.tap(key('sensor.attach'));
      gate.complete();
      await tester.pumpAndSettle();

      expect(repository.attached, hasLength(1));
      expect(taken, hasLength(1));
    });

    testWidgets('an image that leaves the list while it is taken is taken', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repository = seated()..attachGate = gate.future;
      await show(tester, repository);
      await open(tester, 2);
      await tester.tap(key('sensor.attach'));
      repository.listed = [];
      await tester.pump(SensorImagesViewModel.every);
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();

      expect(taken, [FakeSensorRepository.mediaIdOf(2)]);
    });

    testWidgets('a failure is said and the image can be taken again', (
      tester,
    ) async {
      final repository = seated()..attachError = offline;
      await show(tester, repository);
      await open(tester, 2);
      await tester.tap(key('sensor.attach'));
      await tester.pumpAndSettle();
      expect(find.text(ar.apiErrorNetworkError), findsOneWidget);
      expect(taken, isEmpty);

      repository.attachError = null;
      await tester.tap(key('sensor.attach'));
      await tester.pumpAndSettle();
      expect(taken, [FakeSensorRepository.mediaIdOf(2)]);
    });

    testWidgets('an image that is gone closes', (tester) async {
      final repository = seated()
        ..attachError = const ApiError(code: 'not_found', statusCode: 404);
      await show(tester, repository);
      await open(tester, 2);
      repository.listed = [sensorImage(1, label: 'Patient Old')];
      await tester.tap(key('sensor.attach'));
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorNotFound), findsOneWidget);
      expect(find.byType(SensorImageView), findsNothing);
      expect(find.text('Patient Old'), findsOneWidget);
    });

    testWidgets(
      'test_br16_a_freed_chair_closes_the_image_and_empties_the_list',
      (tester) async {
        final repository = seated();
        await show(tester, repository);
        await open(tester, 2);

        repository.listed = [];
        await nextAnswer(tester);

        expect(find.byType(SensorImageView), findsNothing);
        expect(find.byType(SensorPicture), findsNothing);
        expect(find.text(ar.sensorEmptyStudent), findsOneWidget);
        expect(taken, isEmpty);
      },
    );

    testWidgets('cannot remove an image', (tester) async {
      await show(tester, seated());
      expect(key('sensor.image.2.remove'), findsNothing);
    });
  });

  group('supervisor (SV-16)', () {
    FakeSensorRepository twoClinics() => FakeSensorRepository([
      sensorImage(3, clinicId: 6, label: 'Patient B', time: '09:30'),
      ...seated().listed,
    ]);

    testWidgets('looks at an image without taking it', (tester) async {
      await show(tester, seated(), patientId: null);
      await open(tester, 2);
      expect(find.byType(SensorPicture), findsOneWidget);
      expect(key('sensor.attach'), findsNothing);
    });

    testWidgets('sees why there is nothing', (tester) async {
      await show(tester, FakeSensorRepository([]), patientId: null);
      expect(find.text(ar.sensorEmptySupervisor), findsOneWidget);
    });

    testWidgets('chooses between two clinics', (tester) async {
      final repository = twoClinics();
      await show(tester, repository, patientId: null);
      expect(find.text('Patient B'), findsOneWidget);
      expect(find.text('Patient New'), findsOneWidget);

      await tester.tap(key('sensor.clinic.6'));
      await tester.pumpAndSettle();
      expect(find.text('Patient B'), findsOneWidget);
      expect(find.text('Patient New'), findsNothing);

      // The last image of the chosen clinic is gone: the others are not hidden.
      repository.listed = seated().listed;
      await nextAnswer(tester);
      expect(find.text('Patient New'), findsOneWidget);
      expect(key('sensor.clinic.6'), findsNothing);
      expect(repository.namesAsked, 1);
    });

    testWidgets('one clinic needs no choice', (tester) async {
      final repository = seated();
      await show(tester, repository, patientId: null);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(repository.namesAsked, 0);
    });

    Future<void> remove(WidgetTester tester) async {
      await tester.tap(key('sensor.image.2.remove'));
      await tester.pumpAndSettle();
      expect(find.text(ar.sensorRemoveMessage), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, ar.sensorRemove));
    }

    testWidgets('removes a wrong image after a confirmation', (tester) async {
      final repository = seated();
      await show(tester, repository, patientId: null);
      // An answer from before the removal is still on its way.
      final gate = Completer<void>();
      repository.listGate = gate.future;
      await tester.pump(SensorImagesViewModel.every);
      await remove(tester);
      await tester.pumpAndSettle();
      expect(repository.removed, [2]);
      expect(find.text('Patient New'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Patient New'), findsNothing);
      expect(find.text('Patient Old'), findsOneWidget);
    });

    testWidgets('is told when an image could not be removed', (tester) async {
      final repository = seated()..removeError = offline;
      await show(tester, repository, patientId: null);
      await remove(tester);
      await tester.pumpAndSettle();

      expect(find.text(ar.apiErrorNetworkError), findsOneWidget);
      expect(find.text('Patient New'), findsOneWidget);
    });
  });

  testWidgets('new links do not load an image again; after a failure they do', (
    tester,
  ) async {
    Future<String> shown(String url) async {
      await tester.pumpWidget(harness(SensorPicture(url: url)));
      final image = tester.widget<Image>(find.byType(Image)).image;
      return (image as NetworkImage).url;
    }

    expect(await shown('https://files.test/1?s=a'), endsWith('s=a'));
    expect(await shown('https://files.test/1?s=b'), endsWith('s=a'));
    // The test's HTTP client answers 400.
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(await shown('https://files.test/1?s=c'), endsWith('s=c'));
  });
}
