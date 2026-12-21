import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../model/maintenance_tickets_repository.dart';
import '../model/ticket_photos.dart';

/// The app's [MaintenanceTicketsRepository]. Tests override it with a fake.
final maintenanceTicketsRepositoryProvider =
    Provider<MaintenanceTicketsRepository>(
      (ref) => ApiMaintenanceTicketsRepository(ref.watch(apiClientProvider)),
    );

/// The repair photos on the app's upload queue. Tests override it with a fake.
final ticketPhotosProvider = Provider<TicketPhotos>(
  (ref) => QueuedTicketPhotos(
    service: ref.watch(uploadServiceProvider),
    queue: ref.watch(uploadQueueProvider),
  ),
);

/// The phone's clock: each opening of a ticket queues its repair photos under the time it
/// was opened. Tests override it.
final ticketRepairClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noMaintenanceTicketsRetry(int retryCount, Object error) => null;
