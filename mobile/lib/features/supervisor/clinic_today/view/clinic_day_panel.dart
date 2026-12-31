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
        message: error is ApiError ? error.localizedMessage(l10n) : l10n.clinicTodayLoadFailed,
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
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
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
                  _Sessions(
                    state: value,
                    onMark: viewModel.mark,
                    onAllPresent: viewModel.markSession,
                    onMove: (student) => _move(context, viewModel, value, student),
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

  static Future<void> _save(BuildContext context, ClinicDayViewModel viewModel) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await viewModel.save();
    messenger.showSnackBar(
      SnackBar(content: Text(error?.localizedMessage(l10n) ?? l10n.clinicTodaySaved)),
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
    final chairId = await showMoveStudentSheet(context, grid: state.grid, student: student);
    if (chairId == null) return;
    final chair = state.grid.chair(chairId);
    final error = await viewModel.move(student.assignmentId, chairId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error?.localizedMessage(l10n) ?? l10n.clinicTodayMoved(chair?.displayName ?? '$chairId'),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
    child: InfoBox(text: text, icon: Icons.info_outline),
  );
}

/// One session of the day at a time: its chairs with their students, then the free chairs in
/// one line.
class _Sessions extends StatefulWidget {
  const _Sessions({
    required this.state,
    required this.onMark,
    required this.onAllPresent,
    required this.onMove,
  });

  final ClinicDayState state;
  final void Function(int assignmentId, bool present) onMark;
  final void Function(int sessionId) onAllPresent;
  final void Function(DayStudent student) onMove;

  @override
  State<_Sessions> createState() => _SessionsState();
}

class _SessionsState extends State<_Sessions> {
  /// The supervisor's choice; until then the first session with students.
  int? _chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.outline);
    final state = widget.state;
    final grid = state.grid;
    final session =
        grid.sessions.where((s) => s.id == _chosen).firstOrNull ??
        grid.sessions.where((s) => grid.studentsIn(s.id).isNotEmpty).firstOrNull ??
        grid.sessions.first;
    bool used(PlanChair chair) =>
        grid.cellsAt(session.id, chair.id).any((cell) => cell.students.isNotEmpty);
    final free = [
      for (final chair in grid.chairs)
        if (chair.inService && !used(chair)) chair.displayName,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A clinic day has up to five sessions, too many for one row of a phone.
        if (grid.sessions.length > 3)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                for (final s in grid.sessions)
                  ChoiceChip(
                    key: ValueKey('clinicToday.session.${s.id}'),
                    label: Text(pickName(l10n.localeName, s.nameAr, s.nameEn)),
                    showCheckmark: false,
                    selected: s.id == session.id,
                    onSelected: (_) => setState(() => _chosen = s.id),
                  ),
              ],
            ),
          )
        else if (grid.sessions.length > 1)
          SegmentedButton<int>(
            segments: [
              for (final s in grid.sessions)
                ButtonSegment(
                  value: s.id,
                  label: Text(
                    pickName(l10n.localeName, s.nameAr, s.nameEn),
                    key: ValueKey('clinicToday.session.${s.id}'),
                  ),
                ),
            ],
            selected: {session.id},
            showSelectedIcon: false,
            onSelectionChanged: (chosen) => setState(() => _chosen = chosen.first),
          )
        else
          Text(
            pickName(l10n.localeName, session.nameAr, session.nameEn),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.clinicTodaySessionTime(
                  shortTime(session.startTime),
                  shortTime(session.endTime),
                ),
                style: muted,
              ),
            ),
            TextButton.icon(
              key: ValueKey('clinicToday.allPresent.${session.id}'),
              icon: const Icon(Icons.done_all),
              label: Text(l10n.clinicTodayAllPresent),
              onPressed: state.canMark && grid.studentsIn(session.id).isNotEmpty
                  ? () => widget.onAllPresent(session.id)
                  : null,
            ),
          ],
        ),
        for (final chair in grid.chairs)
          if (!chair.inService || used(chair))
            _ChairGroup(
              chair: chair,
              cells: grid.cellsAt(session.id, chair.id),
              state: state,
              onMark: widget.onMark,
              onMove: widget.onMove,
            ),
        if (free.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
            child: Text(
              l10n.clinicTodayFreeChairs(free.join(l10n.localeName == 'ar' ? '، ' : ', ')),
              key: const ValueKey('clinicToday.free'),
              style: muted,
            ),
          ),
      ],
    );
  }
}

/// A chair with its course and its students in the session.
class _ChairGroup extends StatelessWidget {
  const _ChairGroup({
    required this.chair,
    required this.cells,
    required this.state,
    required this.onMark,
    required this.onMove,
  });

  final PlanChair chair;
  final List<DayCell> cells;
  final ClinicDayState state;
  final void Function(int assignmentId, bool present) onMark;
  final void Function(DayStudent student) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final filled = [
      for (final cell in cells)
        if (cell.students.isNotEmpty) cell,
    ];
    return Card(
      key: ValueKey('clinicToday.chair.${chair.id}'),
      margin: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(chair.displayName, style: text.titleMedium),
                if (!chair.inService)
                  StatusChip(
                    key: ValueKey('clinicToday.chair.${chair.id}.outOfService'),
                    label: l10n.clinicTodayOutOfService,
                    tone: StatusTone.danger,
                  ),
              ],
            ),
            for (final cell in filled) ...[
              if (state.grid.course(cell.courseId) case final course?)
                Text(course.code, style: text.bodySmall?.copyWith(color: AppColors.outline)),
              for (final student in cell.students)
                _StudentEntry(state: state, student: student, onMark: onMark, onMove: onMove),
            ],
          ],
        ),
      ),
    );
  }
}

/// A student with one tap for present, one for absent, and one to move them.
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
    final id = student.assignmentId;
    final present = state.presentOf(student);
    final unsaved = state.marks.containsKey(id);
    final name = pickName(l10n.localeName, student.nameAr, student.nameEn);
    return Row(
      key: ValueKey('clinicToday.student.$id'),
      children: [
        Expanded(
          child: Text(
            name.isEmpty ? l10n.clinicTodayStudentNo(student.studentId) : name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: unsaved ? AppColors.primary : null,
              fontWeight: unsaved ? FontWeight.w600 : null,
            ),
          ),
        ),
        IconButton(
          key: ValueKey('clinicToday.present.$id'),
          tooltip: l10n.clinicTodayPresent,
          isSelected: present ?? false,
          color: AppColors.outline,
          selectedIcon: const Icon(Icons.check_circle, color: AppColors.onSuccessTint),
          icon: const Icon(Icons.check_circle_outline),
          iconSize: 30,
          onPressed: state.canMark ? () => onMark(id, true) : null,
        ),
        IconButton(
          key: ValueKey('clinicToday.absent.$id'),
          tooltip: l10n.clinicTodayAbsent,
          isSelected: present == false,
          color: AppColors.outline,
          selectedIcon: const Icon(Icons.cancel, color: AppColors.error),
          icon: const Icon(Icons.highlight_off),
          iconSize: 30,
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
    );
  }
}
