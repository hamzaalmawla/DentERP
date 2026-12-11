import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../model/work_card_progress.dart';
import 'work_cards_providers.dart';

/// The Work card screen (ST-07, US-08): progress per case type and every case with its
/// status, steps approved and grades.
class WorkCardDetailViewModel extends AsyncNotifier<WorkCardOverview> {
  WorkCardDetailViewModel(this.cardId);

  final int cardId;

  @override
  Future<WorkCardOverview> build() async {
    final repository = ref.watch(workCardsRepositoryProvider);
    final languageCode = ref.watch(appLocaleProvider).languageCode;
    final lookups = lookupsOrNull(ref.watch(lookupsProvider.future));
    final detail = await repository.detail(cardId);
    return WorkCardOverview.from(detail, caseTypeNames(await lookups), languageCode);
  }

  /// Loads the card again (pull to refresh, or retry after a failure).
  Future<void> reload() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The error is in the state.
    }
  }
}

final workCardDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<WorkCardDetailViewModel, WorkCardOverview, int>(
      WorkCardDetailViewModel.new,
      retry: noAutomaticRetry,
    );
