import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../shared/models/media.dart';
import '../model/patients_repository.dart';

/// The app's [PatientsRepository]. Tests override it with a fake.
final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => ApiPatientsRepository(ref.watch(apiClientProvider)),
);

/// The patient screens do not retry a failed load on their own: a patient outside my scope
/// stays `not_found`, and the screen shows the error with a Retry button.
Duration? noAutomaticRetry(int retryCount, Object error) => null;

/// The signed links of one photo or X-ray, for the screen that shows it. They are asked for
/// when it opens and dropped when it closes, because they are valid ten minutes only.
final patientMediaLinksProvider = FutureProvider.autoDispose.family<MediaLinks, int>(
  (ref, mediaId) => ref.read(patientsRepositoryProvider).mediaLinks(mediaId),
  retry: noAutomaticRetry,
);
