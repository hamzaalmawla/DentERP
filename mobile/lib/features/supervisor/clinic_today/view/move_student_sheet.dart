import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../model/clinic_grid.dart';

/// Asks which chair [student] moves to for their session. Answers the chair ID, or null
/// when the supervisor closes the sheet. Chairs out of service, held by another course or
/// full are shown disabled.
Future<int?> showMoveStudentSheet(
  BuildContext context, {
  required ClinicGrid grid,
  required DayStudent student,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => MoveStudentSheet(grid: grid, student: student),
);

/// The chairs a student may move to, by number.
class MoveStudentSheet extends StatelessWidget {
  const MoveStudentSheet({
    super.key,
    required this.grid,
    required this.student,
  });

  final ClinicGrid grid;
  final DayStudent student;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = l10n.localeName;
    final slot = grid.slotOf(student.assignmentId);
    final session = slot == null ? null : grid.session(slot.sessionId);
    final targets = grid.moveTargets(student.assignmentId);
    final name = pickName(language, student.nameAr, student.nameEn);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
              ),
              child: Text(
                l10n.clinicTodayMoveTitle(
                  name.isEmpty
                      ? l10n.clinicTodayStudentNo(student.studentId)
                      : name,
                ),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (session != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(
                  l10n.clinicTodayMoveSession(
                    pickName(language, session.nameAr, session.nameEn),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (targets.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Text(
                  l10n.clinicTodayNoTargets,
                  key: const ValueKey('clinicToday.noTargets'),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final target in targets)
                      ListTile(
                        key: ValueKey('clinicToday.moveTo.${target.chair.id}'),
                        enabled: target.enabled,
                        leading: Icon(
                          target.block == MoveBlock.outOfService
                              ? Icons.build_outlined
                              : Icons.event_seat_outlined,
                        ),
                        title: Text(target.chair.displayName),
                        subtitle: Text(_reason(l10n, language, target)),
                        onTap: () => Navigator.of(context).pop(target.chair.id),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _reason(
    AppLocalizations l10n,
    String language,
    MoveTarget target,
  ) => switch (target.block) {
    MoveBlock.outOfService => l10n.clinicTodayOutOfService,
    MoveBlock.taken => l10n.clinicTodayTargetTaken(
      target.takenBy == null
          ? ''
          : '${target.takenBy!.code} ${pickName(language, target.takenBy!.nameAr, target.takenBy!.nameEn)}'
                .trim(),
    ),
    MoveBlock.full => l10n.clinicTodayTargetFull,
    MoveBlock.none =>
      target.count == 0
          ? l10n.clinicTodayFree
          : l10n.clinicTodayTargetSeats(target.count, target.capacity),
  };
}
