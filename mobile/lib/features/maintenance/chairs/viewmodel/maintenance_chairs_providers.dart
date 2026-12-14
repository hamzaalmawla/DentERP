import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/maintenance_chairs_repository.dart';

/// The app's [MaintenanceChairsRepository]. Tests override it with a fake.
final maintenanceChairsRepositoryProvider =
    Provider<MaintenanceChairsRepository>(
      (ref) => ApiMaintenanceChairsRepository(ref.watch(apiClientProvider)),
    );

/// No automatic retry: a failure shows at once with a retry button.
Duration? noMaintenanceChairsRetry(int retryCount, Object error) => null;
