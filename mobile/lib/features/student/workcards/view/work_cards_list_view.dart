import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/work_card_progress.dart';
import '../viewmodel/work_cards_list_view_model.dart';
import 'work_card_detail_view.dart';
import 'work_card_title.dart';
import 'work_cards_routes.dart';

/// The Work cards tab of the Student interface (ST-07).
///
/// A student with one card, as most have, sees that card at once instead of a list of one.
class WorkCardsListView extends ConsumerWidget {
  const WorkCardsListView({super.key, this.onOpenCase});

  /// Opens a case of the only card.
  final OpenCaseOfCard? onOpenCase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(workCardsListViewModelProvider);
    final viewModel = ref.read(workCardsListViewModelProvider.notifier);
    if (state.value case [final card]) {
      final onOpenCase = this.onOpenCase;
      return WorkCardDetailView(
        cardId: card.id,
        onOpenCase: onOpenCase == null
            ? null
            : (context, caseId) => onOpenCase(context, card.id, caseId),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navWorkCards)),
      body: switch (state) {
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.reload,
          child: value.isEmpty
              ? ListView(
                  children: [
                    EmptyState(
                      key: const ValueKey('workcards.empty'),
                      message: l10n.workcardsEmpty,
                      icon: Icons.assignment_outlined,
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                  itemCount: value.length,
                  itemBuilder: (context, index) => _WorkCardTile(card: value[index]),
                ),
        ),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('workcards.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.workcardsLoadFailed,
          onRetry: viewModel.reload,
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _WorkCardTile extends StatelessWidget {
  const _WorkCardTile({required this.card});

  final WorkCardSummary card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ItemRow(
      key: ValueKey('workcards.card.${card.id}'),
      title: card.title(l10n),
      lines: [
        if (card.subtitle(l10n) case final number?) Text(number),
        Text(
          card.requiredCount <= 0
              ? l10n.workcardsNoneRequired
              : l10n.workcardsDoneOfRequired(card.completed, card.requiredCount),
        ),
      ],
      onTap: () => context.go(WorkCardsRoutes.detail(card.id)),
    );
  }
}
