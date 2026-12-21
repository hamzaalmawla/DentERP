import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../../../../shared/models/media.dart';
import '../model/diagnosis_repository.dart';
import '../model/diagnosis_xrays.dart';

/// The app's [DiagnosisRepository]. Tests override it with a fake.
final diagnosisRepositoryProvider = Provider<DiagnosisRepository>(
  (ref) => ApiDiagnosisRepository(ref.watch(apiClientProvider)),
);

/// The X-rays on the app's upload queue. Tests override it with a fake.
final diagnosisXraysProvider = Provider<DiagnosisXrays>(
  (ref) => QueuedDiagnosisXrays(
    service: ref.watch(uploadServiceProvider),
    queue: ref.watch(uploadQueueProvider),
  ),
);

/// The supervisors a diagnosis of the clinic can be sent to; null while the API cannot
/// list them.
final diagnosisSupervisorsProvider = FutureProvider.autoDispose
    .family<List<ClinicSupervisor>?, int>(
      (ref, clinicId) =>
          ref.watch(diagnosisRepositoryProvider).supervisors(clinicId),
      retry: noDiagnosisRetry,
    );

/// The links of one uploaded X-ray, for its thumbnail.
final diagnosisXrayLinksProvider = FutureProvider.autoDispose
    .family<MediaLinks, int>(
      (ref, mediaId) => ref.watch(diagnosisRepositoryProvider).media(mediaId),
      retry: noDiagnosisRetry,
    );

/// No automatic retry: a failure shows at once with a retry button.
Duration? noDiagnosisRetry(int retryCount, Object error) => null;
