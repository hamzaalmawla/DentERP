import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/connectivity/connectivity_provider.dart';
import '../../../../core/db/database_provider.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../model/diagnosis_repository.dart';
import '../model/diagnosis_xrays.dart';
import '../model/draft_store.dart';
import '../model/draft_sync.dart';
import '../model/drafts_work.dart';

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

/// The drafts on the phone.
final diagnosisDraftStoreProvider = Provider<DiagnosisDraftStore>(
  (ref) => DriftDiagnosisDraftStore(ref.watch(appDatabaseProvider)),
);

/// How long after the last change a draft is sent.
final draftSyncDelayProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 2),
);

/// Sends the drafts to the server. It starts with the login and then lives as long as the
/// app; the drafts that wait are sent when the connection comes back.
final diagnosisDraftSyncProvider = Provider<DiagnosisDraftSync>((ref) {
  final sync = DiagnosisDraftSync(
    repository: ref.watch(diagnosisRepositoryProvider),
    store: ref.watch(diagnosisDraftStoreProvider),
    lookups: () => ref.read(lookupsProvider.future),
    studentId: ref.watch(loggedInUserProvider),
    releaseXrays: (mediaIds) =>
        ref.read(diagnosisXraysProvider).release(mediaIds),
    delay: ref.watch(draftSyncDelayProvider),
  );
  ref.onDispose(sync.dispose);
  // Not `ref.listen`: Riverpod pauses it while no widget watches this provider.
  var first = true;
  final connection = ref
      .watch(connectivitySourceProvider)
      .watch()
      .distinct()
      .listen((status) {
        final atStart = first;
        first = false;
        if (status != ConnectivityStatus.online) return;
        atStart ? sync.syncAllSoon() : sync.syncAll().ignore();
      }, onError: (Object _) {});
  ref.onDispose(connection.cancel);
  return sync;
});

/// The drafts on the phone, for the login and logout.
final diagnosisDraftsWorkProvider = Provider<DiagnosisDraftsWork>(
  (ref) => DiagnosisDraftsWork(
    ref.watch(diagnosisDraftStoreProvider),
    ref.watch(diagnosisDraftSyncProvider),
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
