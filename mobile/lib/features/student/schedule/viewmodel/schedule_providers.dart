import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/schedule_repository.dart';

/// The app's [ScheduleRepository]. Tests override it with a fake.
final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ApiScheduleRepository(ref.watch(apiClientProvider)),
);

/// The phone's clock, for "today" and "tomorrow". Tests override it.
final scheduleClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
