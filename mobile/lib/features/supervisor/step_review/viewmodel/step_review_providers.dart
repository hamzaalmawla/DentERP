import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../shared/models/media.dart';
import '../model/step_review_repository.dart';

/// The app's [StepReviewRepository]. Tests override it with a fake.
final stepReviewRepositoryProvider = Provider<StepReviewRepository>(
  (ref) => ApiStepReviewRepository(ref.watch(apiClientProvider)),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noStepReviewRetry(int retryCount, Object error) => null;

/// The signed links of one step photo, for its thumbnail and the full screen view. Kept
/// while the review is open; a failure shows a broken-image tile that retries on tap.
final stepPhotoLinksProvider = FutureProvider.autoDispose
    .family<MediaLinks, int>(
      (ref, mediaId) => ref.read(stepReviewRepositoryProvider).media(mediaId),
      retry: noStepReviewRetry,
    );
