import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/patients_repository.dart';

/// The app's [PatientsRepository]. Tests override it with a fake.
final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => ApiPatientsRepository(ref.watch(apiClientProvider)),
);

/// The patient screens do not retry a failed load on their own: a patient outside my scope
/// stays `not_found`, and the screen shows the error with a Retry button.
Duration? noAutomaticRetry(int retryCount, Object error) => null;
