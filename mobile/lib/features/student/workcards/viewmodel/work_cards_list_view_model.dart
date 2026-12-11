import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/lookups/lookups_providers.dart';
import '../model/work_card_progress.dart';
import 'work_cards_providers.dart';

/// The Work cards tab (ST-07): one card per course and term with done / required, overall
/// and per case type. Loading, data and error are the states of the [AsyncValue].
class WorkCardsListViewModel extends AsyncNotifier<List<WorkCardSummary>> {
  @override
  Future<List<WorkCardSummary>> build() async {
    final repository = ref.watch(workCardsRepositoryProvider);
    final lookups = lookupsOrNull(ref.watch(lookupsProvider.future));
    final items = await repository.list();
    final names = caseTypeNames(await lookups);
    return [for (final item in items) WorkCardSummary.from(item.card, item.progress, names)];
  }

  /// Loads the cards again (pull to refresh, or retry after a failure). A failure is shown
  /// by the state, not thrown.
  Future<void> reload() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The error is in the state.
    }
  }
}

final workCardsListViewModelProvider =
    AsyncNotifierProvider.autoDispose<WorkCardsListViewModel, List<WorkCardSummary>>(
      WorkCardsListViewModel.new,
      retry: noAutomaticRetry,
    );
