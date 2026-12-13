import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/referrals_repository.dart';

/// The app's [ReferralsRepository]. Tests override it with a fake.
final referralsRepositoryProvider = Provider<ReferralsRepository>(
  (ref) => ApiReferralsRepository(ref.watch(apiClientProvider)),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noReferralsRetry(int retryCount, Object error) => null;
