import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/student_home.dart';

/// A diagnosis or step of mine on the home: returned to fix, with the supervisor's comment,
/// or waiting for the supervisor.
class WorkItemRow extends StatelessWidget {
  const WorkItemRow({super.key, required this.item, required this.returned, this.onTap});

  final HomeWorkItem item;
  final bool returned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final step = item.stepName(l10n.localeName);
    final comment = item.comment.trim();
    final about = [
      if (item.patientName.isNotEmpty) item.patientName,
      if (item.tooth case final tooth?) l10n.studentHomeTooth(tooth),
    ].join(' · ');
    return ItemRow(
      leading: LeadTile(icon: returned ? Icons.undo : Icons.hourglass_empty, danger: returned),
      title: switch (item.kind) {
        HomeWorkKind.diagnosis =>
          returned ? l10n.studentHomeFixDiagnosis : l10n.studentHomeDiagnosis,
        HomeWorkKind.step => returned ? l10n.studentHomeFixStep(step) : step,
      },
      lines: [
        if (about.isNotEmpty) Text(about),
        if (returned && comment.isNotEmpty)
          Text(
            comment,
            semanticsLabel: l10n.studentHomeComment(comment),
            style: const TextStyle(color: AppColors.error),
          ),
      ],
      onTap: onTap,
    );
  }
}
