import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../model/round_photos.dart';
import '../model/round_repository.dart';

/// The app's [MaintenanceRoundRepository]. Tests override it with a fake.
final maintenanceRoundRepositoryProvider = Provider<MaintenanceRoundRepository>(
  (ref) => ApiMaintenanceRoundRepository(ref.watch(apiClientProvider)),
);

/// The fault photos on the app's upload queue. Tests override it with a fake.
final roundPhotosProvider = Provider<RoundPhotos>(
  (ref) => QueuedRoundPhotos(
    service: ref.watch(uploadServiceProvider),
    queue: ref.watch(uploadQueueProvider),
  ),
);

/// The phone's clock: it picks morning or afternoon, and each new round's photos are queued
/// under the time it was opened. Tests override it.
final maintenanceRoundClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noMaintenanceRoundRetry(int retryCount, Object error) => null;
