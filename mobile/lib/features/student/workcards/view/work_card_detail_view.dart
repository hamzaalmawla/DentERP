import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/work_card_progress.dart';
import '../viewmodel/work_card_detail_view_model.dart';
import 'progress_row.dart';
import 'work_card_title.dart';

/// The Work card screen (ST-07, US-08): done / required per case type, then each case with
/// its status, steps approved and grades. [onOpenCase] opens the Case screen (P2.5b); when
/// it is null the cases are not tappable.
class WorkCardDetailView extends ConsumerWidget {
  const WorkCardDetailView({super.key, required this.cardId, this.onOpenCase});

  final int cardId;
  final void Function(BuildContext context, int caseId)? onOpenCase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = workCardDetailViewModelProvider(cardId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.value?.summary.title(l10n) ?? l10n.navWorkCards),
      ),
      body: switch (state) {
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.reload,
          child: _Overview(overview: value, onOpenCase: onOpenCase),
        ),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('workcard.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.workcardsLoadFailed,
          onRetry: viewModel.reload,
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview, required this.onOpenCase});

  final WorkCardOverview overview;
  final void Function(BuildContext context, int caseId)? onOpenCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summary = overview.summary;
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        ProgressRow(
          key: const ValueKey('workcard.total'),
          label: summary.title(l10n),
          subtitle: summary.subtitle(l10n),
          completed: summary.completed,
          requiredCount: summary.requiredCount,
          fraction: summary.fraction,
          emphasized: true,
        ),
        const SizedBox(height: AppSpacing.md),
        if (summary.caseTypes.isNotEmpty) ...[
          Text(l10n.workcardsProgressTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final type in summary.caseTypes)
            ProgressRow.caseType(type, l10n, key: ValueKey('workcard.type.${type.caseTypeId}')),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(l10n.workcardsCasesTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (overview.cases.isEmpty)
          EmptyState(key: const ValueKey('workcard.noCases'), message: l10n.workcardsNoCases)
        else
          for (final item in overview.cases)
            _CaseCard(
              item: item,
              onTap: onOpenCase == null ? null : () => onOpenCase!(context, item.id),
            ),
      ],
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, required this.onTap});

  final CaseSummary item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = [
      if (item.tooth case final tooth?) l10n.workcardsTooth(tooth),
      l10n.workcardsExercise(item.exerciseNo),
      l10n.workcardsStepsApproved(item.approvedSteps, item.totalSteps),
    ];
    return Card(
      key: ValueKey('workcard.case.${item.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      caseTypeLabel(l10n, item.caseTypeId, item.caseTypeName),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  _caseStatusChip(l10n, item.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(details.join(' · '), style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.workcardsGrades, style: theme.textTheme.labelLarge),
              if (item.grades.isEmpty)
                Text(l10n.workcardsNoGrades, style: theme.textTheme.bodySmall)
              else
                for (final grade in item.grades)
                  Text(
                    l10n.workcardsGradeLine(grade.stepName, grade.grade),
                    style: theme.textTheme.bodyMedium,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The localized status of a case with its colour.
StatusChip _caseStatusChip(AppLocalizations l10n, CaseStatus status) => switch (status) {
  CaseStatus.open => StatusChip(label: l10n.workcardsCaseOpen, tone: StatusTone.info),
  CaseStatus.completed => StatusChip(label: l10n.workcardsCaseCompleted, tone: StatusTone.success),
  CaseStatus.cancelled => StatusChip(label: l10n.workcardsCaseCancelled),
  CaseStatus.unknown => StatusChip(label: l10n.workcardsCaseUnknown),
};
