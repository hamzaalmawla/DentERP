import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_providers.dart';
import '../../../../shared/models/lookups.dart';
import '../model/work_cards_repository.dart';

/// The app's [WorkCardsRepository]. Tests override it with a fake.
final workCardsRepositoryProvider = Provider<WorkCardsRepository>(
  (ref) => ApiWorkCardsRepository(ref.watch(apiClientProvider)),
);

/// The work card screens do not retry a failed load on their own (Riverpod's default): the
/// error is shown at once with a Try again button and pull to refresh.
Duration? noAutomaticRetry(int retryCount, Object error) => null;

/// The lookup lists, or null when they cannot be loaded: the cards are still shown, with a
/// numbered case type in place of its name.
Future<Lookups?> lookupsOrNull(Future<Lookups> lookups) async {
  try {
    return await lookups;
  } on Object {
    return null;
  }
}
