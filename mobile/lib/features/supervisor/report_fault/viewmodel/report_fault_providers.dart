import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../model/fault_photos.dart';
import '../model/report_fault_repository.dart';

/// The app's [ReportFaultRepository]. Tests override it with a fake.
final reportFaultRepositoryProvider = Provider<ReportFaultRepository>(
  (ref) => ApiReportFaultRepository(ref.watch(apiClientProvider)),
);

/// The fault photos on the app's upload queue. Tests override it with a fake.
final faultPhotosProvider = Provider<FaultPhotos>(
  (ref) => QueuedFaultPhotos(
    service: ref.watch(uploadServiceProvider),
    queue: ref.watch(uploadQueueProvider),
  ),
);

/// The phone's clock: each new report's photos are queued under the time it was opened.
/// Tests override it.
final reportFaultClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noReportFaultRetry(int retryCount, Object error) => null;
