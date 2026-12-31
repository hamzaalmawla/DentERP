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
    final summary = state.value?.summary;
    final title = summary?.title(l10n) ?? l10n.navWorkCards;
    final number = summary?.subtitle(l10n);
    final titleLines = AppBarTitle.linesFor(context, title);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppBarTitle.toolbarHeightFor(context, titleLines),
        title: number == null
            ? Text(title, maxLines: titleLines)
            : AppBarTitle(title: title, subtitle: number, titleLines: titleLines),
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
    final summary = overview.summary;
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        CardProgress(key: const ValueKey('workcard.total'), summary: summary),
        const SizedBox(height: AppSpacing.sm),
        for (final type in summary.caseTypes) CaseTypeRow(progress: type),
        SectionHeader(title: l10n.workcardsCasesTitle),
        if (overview.cases.isEmpty)
          Text(
            l10n.workcardsNoCases,
            key: const ValueKey('workcard.noCases'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.outline),
          )
        else
          for (final item in overview.cases)
            _CaseRow(
              item: item,
              onTap: onOpenCase == null ? null : () => onOpenCase!(context, item.id),
            ),
      ],
    );
  }
}

class _CaseRow extends StatelessWidget {
  _CaseRow({required this.item, required this.onTap})
    : super(key: ValueKey('workcard.case.${item.id}'));

  final CaseSummary item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tooth = item.tooth;
    return ItemRow(
      leading: LeadTile(
        number: tooth,
        semanticLabel: tooth == null ? null : l10n.workcardsTooth(tooth),
        icon: Icons.medical_services_outlined,
      ),
      title: caseTypeLabel(l10n, item.caseTypeId, item.caseTypeName),
      lines: [
        switch (item.status) {
          CaseStatus.completed => Text(
            l10n.workcardsCaseCompleted,
            style: const TextStyle(color: AppColors.onSuccessTint),
          ),
          CaseStatus.cancelled => Text(l10n.workcardsCaseCancelled),
          CaseStatus.unknown => Text(l10n.workcardsCaseUnknown),
          CaseStatus.open => Text(l10n.workcardsStepsApproved(item.approvedSteps, item.totalSteps)),
        },
      ],
      onTap: onTap,
    );
  }
}
