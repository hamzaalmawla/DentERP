import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/chairs_now_repository.dart';

/// The app's [ChairsNowRepository]. Tests override it with a fake.
final chairsNowRepositoryProvider = Provider<ChairsNowRepository>(
  (ref) => ApiChairsNowRepository(ref.watch(apiClientProvider)),
);

/// The phone's clock, for "updated at". Tests override it.
final chairsNowClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// How often the chair table is loaded again while it is open (SV-15: every 15 seconds);
/// null turns the automatic refresh off (tests).
final chairsNowRefreshIntervalProvider = Provider<Duration?>(
  (ref) => const Duration(seconds: 15),
);

/// How long the student search waits after the last key before it asks the API.
final chairsNowSearchDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 350),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noChairsNowRetry(int retryCount, Object error) => null;
