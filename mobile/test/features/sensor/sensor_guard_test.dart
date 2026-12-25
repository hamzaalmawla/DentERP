import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/sensor/model/sensor_guard.dart';

import 'sensor_fixtures.dart';

void main() {
  testWidgets('test_br16_asks_the_server_at_the_start_and_every_minute', (
    tester,
  ) async {
    final repository = seated();
    final guard = SensorGuard(repository)..start();
    await tester.pump();
    expect(repository.checks, 1);

    repository.checkError = const ApiError(code: ApiError.networkError);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(repository.checks, 3);

    guard.pause();
    await tester.pump(const Duration(minutes: 5));
    expect(repository.checks, 3);
  });

  testWidgets('asks nothing while the phone keeps nothing of a bridge', (
    tester,
  ) async {
    final repository = seated()..access = false;
    final guard = SensorGuard(repository)..start();
    await tester.pump(const Duration(minutes: 3));
    guard.pause();

    expect(repository.checks, 0);
  });

  testWidgets('a logout clears everything and stops asking', (tester) async {
    final repository = seated();
    final guard = SensorGuard(repository)..start();
    await tester.pump();

    guard.end();
    await tester.pump(const Duration(minutes: 3));

    expect(repository.clears, 1);
    expect(repository.checks, 1);
  });
}
