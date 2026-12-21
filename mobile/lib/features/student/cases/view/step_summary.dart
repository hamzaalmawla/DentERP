import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import 'case_labels.dart';

/// A step's name, status, required images, grade, supervisor and the supervisor's comment
/// (ST-08), in the case's list and at the top of the step's own screen.
class StepSummary extends StatelessWidget {
  const StepSummary({super.key, required this.step});

  final CaseStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // What the template asks for matters only until the step is sent.
    final toSend = step.status == StepStatus.pending;
    final decided = [
      ?l10n.stepGrade(step),
      if (step.supervisorId case final id?) l10n.casesSupervisor(id),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.stepTitle(step), style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            stepStatusChip(l10n, step.status),
            if (toSend && step.photoRequired)
              StatusChip(label: l10n.casesNeedsPhoto),
            if (toSend && step.xrayRequired)
              StatusChip(label: l10n.casesNeedsXray),
          ],
        ),
        for (final line in decided)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            child: Text(line),
          ),
        if (step.comment.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.casesSupervisorComment,
                  style: theme.textTheme.labelLarge,
                ),
                Text(step.comment),
              ],
            ),
          ),
      ],
    );
  }
}
