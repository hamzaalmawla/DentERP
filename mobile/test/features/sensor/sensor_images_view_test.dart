import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/sensor/view/sensor_image_view.dart';
import 'package:spu_dental/features/sensor/view/sensor_images_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../packages/nanopix_bridge_client/test/fake_bridge.dart' show row;
import '../../shared/widgets/harness.dart';
import 'sensor_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  Finder key(String name) => find.byKey(ValueKey(name));

  /// What the student picked; empty when nothing was.
  late List<Uint8List?> picked;

  /// Opens the list from a page under it.
  Future<void> show(
    WidgetTester tester,
    FakeSensorRepository repository, {
    bool canAttach = true,
    Locale locale = const Locale('ar'),
  }) async {
    picked = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: sensorOverrides(repository),
        child: harness(
          Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () async => picked.add(
                canAttach
                    ? await SensorImagesView.pick(context)
                    : await Navigator.of(context).push<Uint8List>(
                        MaterialPageRoute(
                          builder: (_) =>
                              const SensorImagesView(canAttach: false),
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
      expect(find.byType(SensorPicture), findsNWidgets(3));
      double start(String id) {
        final x = tester.getTopLeft(key('sensor.image.$id')).dx;
        return direction == TextDirection.rtl ? -x : x;
      }

      expect(start('e3'), lessThan(start('e2')));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a new image appears by itself', (tester) async {
    final repository = seated();
    await show(tester, repository);

    repository.show(bridgeA, [
      row('c', name: 'Patient C', images: {'e9': '10:00'}),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Patient C'), findsOneWidget);
    expect(find.text('Patient Old'), findsNothing);
  });

  testWidgets('test_us27_attach_gives_the_opened_image_back', (tester) async {
    await show(tester, seated());
    await tester.tap(key('sensor.image.e2'));
    await tester.pumpAndSettle();
    expect(find.byType(SensorImageView), findsOneWidget);
    await tester.tap(key('sensor.attach'));
    await tester.pumpAndSettle();

    expect(picked.single, pngBytes);
    expect(find.byType(SensorImagesView), findsNothing);
  });

  testWidgets('test_br16_a_freed_chair_closes_the_image_and_empties_the_list', (
    tester,
  ) async {
    final repository = seated();
    await show(tester, repository);
    await tester.tap(key('sensor.image.e2'));
    await tester.pumpAndSettle();

    repository.allowed = [];
    await repository.check();
    await tester.pumpAndSettle();

    expect(find.byType(SensorImageView), findsNothing);
    expect(find.byType(SensorPicture), findsNothing);
    expect(key('sensor.none'), findsOneWidget);
    expect(find.text(ar.sensorNotSeated), findsOneWidget);
    expect(picked, isEmpty);
    expect(repository.connected, [bridgeA]);
  });

  testWidgets('a student who is not seated sees why there is nothing', (
    tester,
  ) async {
    final repository = FakeSensorRepository([]);
    await show(tester, repository);

    expect(find.text(ar.sensorNotSeated), findsOneWidget);
    expect(repository.connected, isEmpty);
  });

  testWidgets('an API failure can be retried', (tester) async {
    final repository = seated()
      ..checkError = const ApiError(code: ApiError.networkError);
    await show(tester, repository);
    expect(key('sensor.checkError'), findsOneWidget);

    repository.checkError = null;
    await tester.tap(
      find.descendant(
        of: key('sensor.checkError'),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Patient New'), findsOneWidget);
  });

  testWidgets('a PC that cannot be reached is said and can be retried', (
    tester,
  ) async {
    final repository = seated()..connectError = BridgeErrorCode.unreachable;
    await show(tester, repository);
    expect(find.text(ar.sensorUnreachable), findsOneWidget);

    repository.connectError = null;
    await tester.tap(
      find.descendant(
        of: key('sensor.connectError'),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Patient New'), findsOneWidget);
  });

  testWidgets('a lost connection keeps the list and says so', (tester) async {
    final repository = seated();
    await show(tester, repository);

    repository.connection.value = BridgeConnectionState.reconnecting;
    await tester.pumpAndSettle();

    expect(key('sensor.reconnecting'), findsOneWidget);
    expect(find.text('Patient New'), findsOneWidget);
  });

  testWidgets('a session that ended is paired once more without asking', (
    tester,
  ) async {
    final repository = seated();
    await show(tester, repository);

    repository.waitList.clear();
    repository.connection.value = BridgeConnectionState.unpaired;
    await tester.pumpAndSettle();

    expect(repository.connected, [bridgeA, bridgeA]);
    expect(find.text('Patient New'), findsOneWidget);
  });

  testWidgets('an image that cannot be opened is said', (tester) async {
    final repository = seated()..openError = BridgeErrorCode.imageGone;
    await show(tester, repository);
    await tester.tap(key('sensor.image.e2'));
    await tester.pumpAndSettle();

    expect(find.text(ar.sensorImageGone), findsOneWidget);
    expect(key('sensor.attach'), findsNothing);
  });

  testWidgets('closing the screen closes the connection', (tester) async {
    final repository = seated();
    await show(tester, repository);
    Navigator.of(tester.element(find.byType(SensorImagesView))).pop();
    await tester.pumpAndSettle();

    expect(repository.connection.value, BridgeConnectionState.stopped);
    expect(picked, [null]);
  });

  group('supervisor (SV-16)', () {
    testWidgets('chooses the clinic when there are two', (tester) async {
      final repository = seated()..allowed = [bridgeA, bridgeB];
      repository.rows['8'] = [
        row('b', name: 'Patient B', clinicNumber: '8', images: {'e7': '09:00'}),
      ];
      await show(tester, repository, canAttach: false);
      expect(find.text('Patient New'), findsOneWidget);

      await tester.tap(key('sensor.clinic.6'));
      await tester.pumpAndSettle();

      expect(find.text('Patient B'), findsOneWidget);
      expect(find.text('Patient New'), findsNothing);
    });

    testWidgets('looks at an image without attaching it', (tester) async {
      await show(tester, seated(), canAttach: false);
      await tester.tap(key('sensor.image.e2'));
      await tester.pumpAndSettle();

      expect(find.byType(SensorPicture), findsOneWidget);
      expect(key('sensor.attach'), findsNothing);
    });

    testWidgets('takes a wrong row off the list after a confirmation', (
      tester,
    ) async {
      final repository = seated();
      await show(tester, repository, canAttach: false);
      await tester.tap(key('sensor.entry.new.remove'));
      await tester.pumpAndSettle();
      expect(find.text(ar.sensorRemoveMessage(2)), findsOneWidget);
      expect(repository.sent, isEmpty);

      await tester.tap(find.widgetWithText(FilledButton, ar.sensorRemove));
      await tester.pump();
      expect(repository.sent, hasLength(1));
      repository.show(bridgeA, repository.rows['7']!.sublist(0, 1));
      await tester.pumpAndSettle();

      expect(find.text('Patient New'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('is told when the row could not be removed', (tester) async {
      final repository = seated();
      await show(tester, repository, canAttach: false);
      await tester.tap(key('sensor.entry.new.remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, ar.sensorRemove));
      await tester.pump();
      repository.waitList.connectionLost();
      await tester.pumpAndSettle();

      expect(find.text(ar.sensorUnreachable), findsOneWidget);
      expect(find.text('Patient New'), findsOneWidget);
    });
  });

  testWidgets('a student cannot take rows off the list', (tester) async {
    await show(tester, seated());
    expect(key('sensor.entry.new.remove'), findsNothing);
  });
}
