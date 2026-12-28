import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import 'case_labels.dart';

/// One step of a case in the case's list (ST-08): a mark for its status, its name, the
/// grade and supervisor or the comment, and its status in words. A step still to come
/// shows its number and is quiet; [isNext] is the one to do now.
class StepRow extends StatelessWidget {
  const StepRow({super.key, required this.step, required this.isNext, this.onTap});

  final CaseStep step;
  final bool isNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pending = step.status == StepStatus.pending;
    final returned = step.status == StepStatus.returned;
    final comment = step.comment.trim();
    final detail = text.bodyMedium?.copyWith(color: AppColors.outline);
    final needs = [
      if (step.photoRequired) (Icons.photo_camera_outlined, l10n.casesNeedsPhoto),
      if (step.xrayRequired) (Icons.image_search_outlined, l10n.casesNeedsXray),
    ];
    return Material(
      color: returned ? AppColors.errorTint : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + AppSpacing.xs,
          ),
          child: Row(
            children: [
              _StepMark(step: step),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stepName(step),
                      semanticsLabel: l10n.stepTitle(step),
                      style: text.bodyLarge?.copyWith(
                        fontWeight: pending && !isNext ? FontWeight.w400 : FontWeight.w600,
                        color: pending && !isNext ? AppColors.outline : null,
                        height: 1.4,
                      ),
                    ),
                    if (l10n.stepGrade(step) case final grade?) Text(grade, style: detail),
                    if (l10n.stepSupervisor(step) case final name?) Text(name, style: detail),
                    if (pending && isNext)
                      for (final (_, label) in needs) Text(label, style: detail),
                    if (comment.isNotEmpty)
                      Text(
                        comment,
                        style: detail?.copyWith(color: returned ? AppColors.crimson : null),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (!pending || isNext)
                stepStatusChip(l10n, step.status, onTint: returned)
              else
                for (final (icon, label) in needs)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                    child: Icon(icon, size: 20, color: AppColors.outline, semanticLabel: label),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The status of a step as a round mark; a step not sent yet shows its number.
class _StepMark extends StatelessWidget {
  const _StepMark({required this.step});

  final CaseStep step;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (step.status) {
      StepStatus.approved => (AppColors.primary, AppColors.onPrimary, Icons.check),
      StepStatus.returned => (AppColors.error, AppColors.onError, Icons.undo),
      StepStatus.submitted => (AppColors.tint, AppColors.secondary, Icons.hourglass_empty),
      StepStatus.pending || StepStatus.unknown => (AppColors.surface, AppColors.outline, null),
    };
    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      decoration: ShapeDecoration(
        color: background,
        shape: CircleBorder(
          side: icon == null ? const BorderSide(color: AppColors.fieldBorder) : BorderSide.none,
        ),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: icon == null
            ? ExcludeSemantics(
                child: Text(
                  '${step.order}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: foreground),
                ),
              )
            : Icon(icon, size: 18, color: foreground),
      ),
    );
  }
}

/// How far the case is: one bar for each step, in the colour of its status. The words
/// beside the heading say the same.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.steps});

  final List<CaseStep> steps;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        for (final (index, step) in steps.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Container(
              height: 8,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: switch (step.status) {
                  StepStatus.approved => AppColors.primary,
                  StepStatus.returned => AppColors.error,
                  StepStatus.submitted => AppColors.bookPage,
                  StepStatus.pending || StepStatus.unknown => AppColors.divider,
                },
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
