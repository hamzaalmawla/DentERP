import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/student_home_repository.dart';

/// The app's [StudentHomeRepository]. Tests override it with a fake.
final studentHomeRepositoryProvider = Provider<StudentHomeRepository>(
  (ref) => ApiStudentHomeRepository(ref.watch(apiClientProvider)),
);

/// The phone's clock, for "today". Tests override it.
final studentHomeClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
