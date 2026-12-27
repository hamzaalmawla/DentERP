import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../core/uploads/uploads_providers.dart';
import '../model/cases_repository.dart';
import '../model/step_photos.dart';

/// The app's [CasesRepository]. Tests override it with a fake.
final casesRepositoryProvider = Provider<CasesRepository>(
  (ref) => ApiCasesRepository(ref.watch(apiClientProvider)),
);

/// The step images on the app's upload queue. Tests override it with a fake.
final stepPhotosProvider = Provider<StepPhotos>(
  (ref) => QueuedStepPhotos(
    service: ref.watch(uploadServiceProvider),
    queue: ref.watch(uploadQueueProvider),
  ),
);

/// The uploaded images the student took off a step. The queue keeps an uploaded item, so
/// they are remembered here, while the app runs, to stay off when the step is reopened.
final droppedStepPhotosProvider = Provider<Set<int>>((ref) => <int>{});

/// The X-rays taken from the sensor images for a step not sent yet: media ids by step id. The
/// server has the files, so they are not in the upload queue; they are remembered here, while
/// the app runs, for when the step is reopened. After that the student takes the image again
/// and gets the same X-ray.
final stepSensorXraysProvider = Provider<Map<int, List<int>>>(
  (ref) => <int, List<int>>{},
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noCasesRetry(int retryCount, Object error) => null;
