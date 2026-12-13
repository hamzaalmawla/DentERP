import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../model/transfer_repository.dart';

/// The app's [TransferRepository]. Tests override it with a fake.
final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) => ApiTransferRepository(ref.watch(apiClientProvider)),
);

/// No automatic retry: a failure shows at once with a retry button.
Duration? noTransferRetry(int retryCount, Object error) => null;
