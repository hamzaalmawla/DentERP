import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/clinic_today_repository.dart';

/// The app's [ClinicTodayRepository]. Tests override it with a fake.
final clinicTodayRepositoryProvider = Provider<ClinicTodayRepository>(
  (ref) => ApiClinicTodayRepository(ref.watch(apiClientProvider)),
);

/// The phone's clock, for "today". Tests override it.
final clinicTodayClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noClinicTodayRetry(int retryCount, Object error) => null;
