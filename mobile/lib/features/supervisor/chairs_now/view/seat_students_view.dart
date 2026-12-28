import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/chair_board.dart';
import '../viewmodel/chair_board_view_model.dart';
import '../viewmodel/seat_students_view_model.dart';
import 'chair_state_style.dart';

/// Seat students (SV-15, US-26): pick one to three students (those planned for the session
/// first, or search by name or university ID), then a free chair; busy and out-of-service
/// chairs cannot be picked. With [chairId] the chair is chosen already. Pops the chair's
/// name once the students are seated.
class SeatStudentsView extends ConsumerWidget {
  const SeatStudentsView({super.key, required this.clinicId, this.chairId});

  final int clinicId;
  final int? chairId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = seatStudentsViewModelProvider(clinicId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final board = ref.watch(chairBoardViewModelProvider(clinicId)).value;
    final preset = chairId == null ? null : board?.board.chair(chairId!);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          preset == null
              ? l10n.chairsNowSeatTitle
              : l10n.chairsNowSeatTitleAt(preset.displayName),
        ),
      ),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('chairsNow.students.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.chairsNowStudentsLoadFailed,
          onRetry: () => viewModel.reload().ignore(),
        ),
        AsyncData(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: TextField(
                key: const ValueKey('chairsNow.search'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.chairsNowSearchHint,
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.search,
                onChanged: (q) => viewModel.search(q).ignore(),
              ),
            ),
            if (value.searching) const LinearProgressIndicator(),
            if (value.searchFailed)
              Padding(
                key: const ValueKey('chairsNow.searchFailed'),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                ),
                child: Text(
                  l10n.chairsNowSearchFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: value.results.isEmpty
                  ? EmptyState(
                      key: const ValueKey('chairsNow.noStudents'),
                      message: l10n.chairsNowNoStudents,
                      icon: Icons.person_search_outlined,
                    )
                  : ListView(
                      children: [
                        for (final student in value.results)
                          _StudentTile(
                            student: student,
                            selected: value.isSelected(student.id),
                            board: board?.board,
                            onTap: () => _toggle(context, viewModel, student),
                          ),
                      ],
                    ),
            ),
            for (final student in value.notEnrolled)
              _Warning(
                key: ValueKey('chairsNow.notEnrolled.${student.id}'),
                text: l10n.chairsNowNotEnrolled(
                  pickName(l10n.localeName, student.nameAr, student.nameEn),
                ),
              ),
            if (value.limitPassed case final limit?)
              _Warning(
                key: const ValueKey('chairsNow.limitPassed'),
                text: l10n.chairsNowLimitPassed(limit),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.chairsNowSelectedCount(value.selected.length),
                        key: const ValueKey('chairsNow.selectedCount'),
                      ),
                    ),
                    if (chairId case final id?)
                      FilledButton.icon(
                        key: const ValueKey('chairsNow.seatAt'),
                        icon: const Icon(Icons.event_seat),
                        label: Text(
                          l10n.chairsNowSeatAt(preset?.displayName ?? '$id'),
                        ),
                        onPressed: value.canContinue && board?.working == null
                            ? () => _seat(context, viewModel, id)
                            : null,
                      )
                    else
                      FilledButton.icon(
                        key: const ValueKey('chairsNow.chooseChair'),
                        icon: const Icon(Icons.event_seat_outlined),
                        label: Text(l10n.chairsNowChooseChair),
                        onPressed:
                            value.canContinue &&
                                board != null &&
                                board.working == null
                            ? () => _choose(context, viewModel, board.board)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        _ => const LoadingState(),
      },
    );
  }

  static void _toggle(
    BuildContext context,
    SeatStudentsViewModel viewModel,
    SeatableStudent student,
  ) {
    final l10n = AppLocalizations.of(context);
    final result = viewModel.toggle(student);
    if (result == SeatToggle.full) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.chairsNowAtMostThree)));
    }
  }

  static Future<void> _choose(
    BuildContext context,
    SeatStudentsViewModel viewModel,
    ChairBoard board,
  ) async {
    final chairId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ChairPicker(board: board),
    );
    if (chairId == null || !context.mounted) return;
    await _seat(context, viewModel, chairId);
  }

  static Future<void> _seat(
    BuildContext context,
    SeatStudentsViewModel viewModel,
    int chairId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await viewModel.seatAt(chairId);
    if (error == null) {
      navigator.pop(_chairName(viewModel, chairId));
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error.localizedMessage(l10n))));
  }

  static String _chairName(SeatStudentsViewModel viewModel, int chairId) =>
      viewModel.chairName(chairId) ?? '$chairId';
}

/// Something the supervisor should know before seating; it does not stop them.
class _Warning extends StatelessWidget {
  const _Warning({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.md,
      end: AppSpacing.md,
      top: AppSpacing.sm,
    ),
    child: Row(
      children: [
        Icon(
          Icons.warning_amber_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.student,
    required this.selected,
    required this.board,
    required this.onTap,
  });

  final SeatableStudent student;
  final bool selected;
  final ChairBoard? board;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    String chairName(int id) => board?.chair(id)?.displayName ?? '$id';
    final seated = student.chairId;
    final planned = student.plannedChairId;
    final details = <String>[
      if (student.universityId case final id? when id.isNotEmpty) id,
      if (seated != null)
        board?.chair(seated) == null
            ? l10n.chairsNowSeatedElsewhere
            : l10n.chairsNowSeatedAt(chairName(seated))
      else if (planned != null)
        l10n.chairsNowPlannedFor(chairName(planned)),
    ];
    return CheckboxListTile(
      key: ValueKey('chairsNow.student.${student.id}'),
      value: selected,
      onChanged: seated != null && !selected ? null : (_) => onTap(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(pickName(locale, student.nameAr, student.nameEn)),
      subtitle: details.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final line in details) Text(line)],
            ),
    );
  }
}

/// The clinic's chairs: only the free ones can be picked; the others show why not.
class _ChairPicker extends StatelessWidget {
  const _ChairPicker({required this.board});

  final ChairBoard board;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text(
                board.freeChairs.isEmpty
                    ? l10n.chairsNowNoFreeChair
                    : l10n.chairsNowPickChairTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final chair in board.chairs)
              ListTile(
                key: ValueKey('chairsNow.pick.${chair.id}'),
                enabled: board.seatBlock(chair.id) == SeatBlock.none,
                leading: ChairStateIcon(shown: board.shownOf(chair)),
                title: Text(chair.displayName),
                subtitle: Text(board.shownOf(chair).label(l10n)),
                onTap: () => Navigator.of(context).pop(chair.id),
              ),
          ],
        ),
      ),
    );
  }
}
