import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/supervisor_home_repository.dart';

/// The app's [SupervisorHomeRepository]. Tests override it with a fake.
final supervisorHomeRepositoryProvider = Provider<SupervisorHomeRepository>(
  (ref) => ApiSupervisorHomeRepository(ref.watch(apiClientProvider)),
);
