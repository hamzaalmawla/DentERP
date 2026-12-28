import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/student_home.dart';

/// A diagnosis or step a supervisor returned: what it is, the patient, the supervisor's
/// comment and one button to fix it. The whole card opens it too.
class ReturnedCard extends StatelessWidget {
  const ReturnedCard({super.key, required this.item, this.onTap});

  final HomeWorkItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = item.comment.trim();
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(item: item, danger: true),
              if (comment.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                SupervisorNote(text: l10n.studentHomeComment(comment)),
              ],
              if (onTap != null) ...[
                const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.onError,
                  ),
                  onPressed: onTap,
                  icon: const Icon(Icons.undo),
                  label: Text(switch (item.kind) {
                    HomeWorkKind.diagnosis => l10n.studentHomeFixDiagnosis,
                    HomeWorkKind.step => l10n.studentHomeFixStep,
                  }),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A diagnosis or step that waits for approval, as a row of a [GroupedCard].
class WaitingRow extends StatelessWidget {
  const WaitingRow({super.key, required this.item, this.onTap});

  final HomeWorkItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(child: _Heading(item: item)),
          // Mirrored in Arabic.
          if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.outline),
        ],
      ),
    ),
  );
}

/// The tooth, what the item is, and the patient.
class _Heading extends StatelessWidget {
  const _Heading({required this.item, this.danger = false});

  final HomeWorkItem item;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tooth = item.tooth;
    return Row(
      children: [
        LeadTile(
          number: tooth,
          semanticLabel: tooth == null ? null : l10n.studentHomeTooth(tooth),
          icon: item.kind == HomeWorkKind.diagnosis
              ? Icons.assignment_outlined
              : Icons.fact_check_outlined,
          danger: danger,
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (item.kind) {
                  HomeWorkKind.diagnosis => l10n.studentHomeDiagnosis,
                  HomeWorkKind.step => l10n.studentHomeStep(
                    item.stepOrder ?? 0,
                    item.stepName(l10n.localeName),
                  ),
                },
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (item.patientName.isNotEmpty)
                Text(
                  l10n.studentHomePatient(item.patientName, item.patientFileNo),
                  style: text.bodyMedium?.copyWith(color: AppColors.outline),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
