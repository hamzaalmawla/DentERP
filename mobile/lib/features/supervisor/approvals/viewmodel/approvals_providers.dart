import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/approvals_repository.dart';

/// The app's [ApprovalsRepository]. Tests override it with a fake.
final approvalsRepositoryProvider = Provider<ApprovalsRepository>(
  (ref) => ApiApprovalsRepository(ref.watch(apiClientProvider)),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noApprovalsRetry(int retryCount, Object error) => null;
