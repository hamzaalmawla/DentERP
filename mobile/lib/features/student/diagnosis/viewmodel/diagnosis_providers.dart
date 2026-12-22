import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../../../../shared/models/diagnoses.dart';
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

/// The supervisors a diagnosis can be sent to, by diagnosis id.
final diagnosisSupervisorsProvider = FutureProvider.autoDispose
    .family<List<DiagnosisSupervisor>, int>(
      (ref, diagnosisId) =>
          ref.watch(diagnosisRepositoryProvider).supervisors(diagnosisId),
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
