import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import 'case_labels.dart';

/// One step of a case in its checklist (ST-08): a mark for its status, its name, and the
/// one thing to know about it: the grade and the supervisor, the comment, that it waits,
/// or the image it needs. [isNext] is the one to do now.
class StepRow extends StatelessWidget {
  const StepRow({super.key, required this.step, required this.isNext, this.onTap});

  final CaseStep step;
  final bool isNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = step.comment.trim();
    final decided = [?l10n.stepGrade(step), ?l10n.stepSupervisor(step)];
    const red = TextStyle(color: AppColors.error);
    return CheckRow(
      number: step.order,
      state: switch (step.status) {
        StepStatus.approved => CheckState.done,
        StepStatus.returned => CheckState.returned,
        StepStatus.submitted => CheckState.waiting,
        StepStatus.pending || StepStatus.unknown => isNext ? CheckState.next : CheckState.todo,
      },
      title: l10n.stepName(step),
      semanticTitle: l10n.stepTitle(step),
      lines: [
        if (step.status == StepStatus.approved)
          Text(decided.isEmpty ? l10n.casesStepApproved : decided.join(' · ')),
        if (step.status == StepStatus.returned) Text(l10n.casesStepReturned, style: red),
        if (step.status == StepStatus.submitted) Text(l10n.casesStepSubmitted),
        if (comment.isNotEmpty)
          Text(comment, style: step.status == StepStatus.returned ? red : null),
        if (step.status == StepStatus.pending) ...[
          if (step.photoRequired) Text(l10n.casesNeedsPhoto),
          if (step.xrayRequired) Text(l10n.casesNeedsXray),
        ],
      ],
      onTap: onTap,
    );
  }
}
