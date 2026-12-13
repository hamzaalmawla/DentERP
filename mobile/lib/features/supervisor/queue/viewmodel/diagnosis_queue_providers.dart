import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/diagnosis_queue_repository.dart';

/// The app's [DiagnosisQueueRepository]. Tests override it with a fake.
final diagnosisQueueRepositoryProvider = Provider<DiagnosisQueueRepository>(
  (ref) => ApiDiagnosisQueueRepository(ref.watch(apiClientProvider)),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noDiagnosisQueueRetry(int retryCount, Object error) => null;
