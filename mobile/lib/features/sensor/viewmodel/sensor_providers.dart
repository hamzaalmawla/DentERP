import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../model/sensor_repository.dart';

/// The app's [SensorRepository]. Tests override it with a fake.
final sensorRepositoryProvider = Provider<SensorRepository>(
  (ref) => ApiSensorRepository(ref.watch(apiClientProvider)),
);

/// The time now. Tests override it.
final sensorClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
