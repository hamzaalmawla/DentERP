import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/clinic_grid.dart';
import '../viewmodel/clinic_day_view_model.dart';
import 'move_student_sheet.dart';

/// The grid of one clinic and day: chairs down, sessions across, the students of each
/// chair with their attendance, and the bar that saves the unsaved marks in one request.
class ClinicDayPanel extends ConsumerWidget {
  const ClinicDayPanel({super.key, required this.clinicId, required this.day});

  final int clinicId;
  final DateTime day;

  ClinicDayKey get _key => (clinicId: clinicId, day: day);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = clinicDayViewModelProvider(_key);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return switch (state) {
      AsyncError(:final error) => ErrorState(
        key: const ValueKey('clinicToday.error'),
        message: error is ApiError
            ? error.localizedMessage(l10n)
            : l10n.clinicTodayLoadFailed,
        onRetry: () => viewModel.refresh().ignore(),
      ),
      AsyncData(:final value) when !value.grid.hasSetup => EmptyState(
        key: const ValueKey('clinicToday.noSetup'),
        message: l10n.clinicTodayNoSetup,
        icon: Icons.event_seat_outlined,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: viewModel.refresh,
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                children: [
                  if (value.grid.isEmpty)
                    _Notice(
                      key: const ValueKey('clinicToday.noStudents'),
                      text: l10n.clinicTodayNoStudents,
                    ),
                  if (!value.tense.canMarkAttendance)
                    _Notice(
                      key: const ValueKey('clinicToday.futureNotice'),
                      text: l10n.clinicTodayFutureNotice,
                    ),
                  if (!value.tense.canMove)
                    _Notice(
                      key: const ValueKey('clinicToday.pastNotice'),
                      text: l10n.clinicTodayPastNotice,
                    ),
                  _Grid(
                    state: value,
                    onMark: viewModel.mark,
                    onAllPresent: viewModel.markSession,
                    onMove: (student) =>
                        _move(context, viewModel, value, student),
                  ),
                ],
              ),
            ),
          ),
          if (value.tense.canMarkAttendance && !value.grid.isEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: FilledButton.icon(
                  key: const ValueKey('clinicToday.save'),
                  icon: value.saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.how_to_reg_outlined),
                  label: Text(l10n.clinicTodaySave(value.marks.length)),
                  onPressed: value.marks.isEmpty || value.saving
                      ? null
                      : () => _save(context, viewModel),
                ),
              ),
            ),
        ],
      ),
      _ => const LoadingState(),
    };
  }

  static Future<void> _save(
    BuildContext context,
    ClinicDayViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await viewModel.save();
    messenger.showSnackBar(
      SnackBar(
        content: Text(error?.localizedMessage(l10n) ?? l10n.clinicTodaySaved),
      ),
    );
  }

  static Future<void> _move(
    BuildContext context,
    ClinicDayViewModel viewModel,
    ClinicDayState state,
    DayStudent student,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final chairId = await showMoveStudentSheet(
      context,
      grid: state.grid,
      student: student,
    );
    if (chairId == null) return;
    final chair = state.grid.chair(chairId);
    final error = await viewModel.move(student.assignmentId, chairId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error?.localizedMessage(l10n) ??
              l10n.clinicTodayMoved(chair?.displayName ?? '$chairId'),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.outline),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// The table: one header row of sessions, then one row per chair.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.state,
    required this.onMark,
    required this.onAllPresent,
    required this.onMove,
  });

  static const _chairWidth = 88.0;
  static const _sessionWidth = 168.0;

  final ClinicDayState state;
  final void Function(int assignmentId, bool present) onMark;
  final void Function(int sessionId) onAllPresent;
  final void Function(DayStudent student) onMove;

  @override
  Widget build(BuildContext context) {
    final grid = state.grid;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = _chairWidth + _sessionWidth * grid.sessions.length;
        final fits = needed <= constraints.maxWidth;
        final table = Table(
          border: TableBorder.all(color: scheme.outlineVariant),
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          columnWidths: {
            0: const FixedColumnWidth(_chairWidth),
            for (var i = 1; i <= grid.sessions.length; i++)
              i: fits
                  ? const FlexColumnWidth()
                  : const FixedColumnWidth(_sessionWidth),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(color: scheme.surfaceContainerHighest),
              children: [
                _HeaderCell(
                  child: Text(AppLocalizations.of(context).clinicTodayChair),
                ),
                for (final session in grid.sessions)
                  _SessionHeader(
                    session: session,
                    enabled:
                        state.canMark && grid.studentsIn(session.id).isNotEmpty,
                    onAllPresent: () => onAllPresent(session.id),
                  ),
              ],
            ),
            for (final chair in grid.chairs)
              TableRow(
                decoration: chair.inService
                    ? null
                    : BoxDecoration(
                        color: scheme.onSurface.withValues(alpha: 0.06),
                      ),
                children: [
                  _ChairCell(chair: chair),
                  for (final session in grid.sessions)
                    _SlotCell(
                      state: state,
                      cells: grid.cellsAt(session.id, chair.id),
                      onMark: onMark,
                      onMove: onMove,
                    ),
                ],
              ),
          ],
        );
        return fits
            ? table
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: needed, child: table),
              );
      },
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
    child: DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.titleSmall,
      child: child,
    ),
  );
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({
    required this.session,
    required this.enabled,
    required this.onAllPresent,
  });

  final PlanSession session;
  final bool enabled;
  final VoidCallback onAllPresent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _HeaderCell(
      child: Column(
        key: ValueKey('clinicToday.session.${session.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(pickName(l10n.localeName, session.nameAr, session.nameEn)),
          Text(
            l10n.clinicTodaySessionTime(
              shortTime(session.startTime),
              shortTime(session.endTime),
            ),
            style: theme.textTheme.bodySmall,
          ),
          TextButton(
            key: ValueKey('clinicToday.allPresent.${session.id}'),
            onPressed: enabled ? onAllPresent : null,
            child: Text(l10n.clinicTodayAllPresent),
          ),
        ],
      ),
    );
  }
}

class _ChairCell extends StatelessWidget {
  const _ChairCell({required this.chair});

  final PlanChair chair;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      child: Column(
        key: ValueKey('clinicToday.chair.${chair.id}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chair.displayName,
            style: theme.textTheme.titleSmall?.copyWith(
              color: chair.inService ? null : theme.disabledColor,
            ),
          ),
          if (!chair.inService) ...[
            const SizedBox(height: AppSpacing.xs),
            StatusChip(
              key: ValueKey('clinicToday.chair.${chair.id}.outOfService'),
              label: l10n.clinicTodayOutOfService,
              tone: StatusTone.danger,
            ),
          ],
        ],
      ),
    );
  }
}

class _SlotCell extends StatelessWidget {
  const _SlotCell({
    required this.state,
    required this.cells,
    required this.onMark,
    required this.onMove,
  });

  final ClinicDayState state;
  final List<DayCell> cells;
  final void Function(int assignmentId, bool present) onMark;
  final void Function(DayStudent student) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filled = cells.where((c) => c.students.isNotEmpty).toList();
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
      child: filled.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
              child: Text(
                l10n.clinicTodayFree,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final cell in filled) ...[
                  Text(
                    state.grid.course(cell.courseId)?.code ?? '',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  for (final student in cell.students)
                    _StudentEntry(
                      state: state,
                      student: student,
                      onMark: onMark,
                      onMove: onMove,
                    ),
                ],
              ],
            ),
    );
  }
}

class _StudentEntry extends StatelessWidget {
  const _StudentEntry({
    required this.state,
    required this.student,
    required this.onMark,
    required this.onMove,
  });

  final ClinicDayState state;
  final DayStudent student;
  final void Function(int assignmentId, bool present) onMark;
  final void Function(DayStudent student) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final id = student.assignmentId;
    final present = state.presentOf(student);
    final unsaved = state.marks.containsKey(id);
    final name = pickName(l10n.localeName, student.nameAr, student.nameEn);
    return Column(
      key: ValueKey('clinicToday.student.$id'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty ? l10n.clinicTodayStudentNo(student.studentId) : name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: unsaved
              ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)
              : null,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: ValueKey('clinicToday.present.$id'),
              tooltip: l10n.clinicTodayPresent,
              isSelected: present == true,
              color: scheme.outline,
              selectedIcon: Icon(Icons.check_circle, color: scheme.primary),
              icon: const Icon(Icons.check_circle_outline),
              onPressed: state.canMark ? () => onMark(id, true) : null,
            ),
            IconButton(
              key: ValueKey('clinicToday.absent.$id'),
              tooltip: l10n.clinicTodayAbsent,
              isSelected: present == false,
              color: scheme.outline,
              selectedIcon: Icon(Icons.cancel, color: scheme.error),
              icon: const Icon(Icons.highlight_off),
              onPressed: state.canMark ? () => onMark(id, false) : null,
            ),
            IconButton(
              key: ValueKey('clinicToday.move.$id'),
              tooltip: l10n.clinicTodayMove,
              icon: state.moving == id
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.swap_horiz),
              onPressed: state.canMove ? () => onMove(student) : null,
            ),
          ],
        ),
      ],
    );
  }
}
