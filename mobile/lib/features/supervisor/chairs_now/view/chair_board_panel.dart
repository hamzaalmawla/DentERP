import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/chair_board.dart';
import '../viewmodel/chair_board_view_model.dart';
import 'chair_state_style.dart';
import 'seat_students_view.dart';

/// The chair table of one clinic now: the session, the counts per state, one card per
/// chair (state, students, since when) with "Seat here" on a free chair and "Free chair"
/// on a busy one, and the "Seat students" button. Pull to refresh; the view model loads
/// it again every 15 seconds.
class ChairBoardPanel extends ConsumerWidget {
  const ChairBoardPanel({super.key, required this.clinicId});

  final int clinicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = chairBoardViewModelProvider(clinicId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return switch (state) {
      AsyncError(:final error) => ErrorState(
        key: const ValueKey('chairsNow.error'),
        message: error is ApiError
            ? error.localizedMessage(l10n)
            : l10n.chairsNowLoadFailed,
        onRetry: () => viewModel.refresh().ignore(),
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: viewModel.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                children: [
                  _Header(state: value),
                  if (value.board.chairs.isEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                      child: Text(
                        l10n.chairsNowNoChairs,
                        key: const ValueKey('chairsNow.noChairs'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final chair in value.board.chairs)
                    _ChairCard(
                      key: ValueKey('chairsNow.chair.${chair.id}'),
                      chair: chair,
                      board: value.board,
                      working: value.working,
                      onSeat: () => _seat(context, chairId: chair.id),
                      onFree: () => _free(context, viewModel, chair),
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: FilledButton.icon(
                key: const ValueKey('chairsNow.seat'),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.chairsNowSeatStudents),
                onPressed: value.canSeat ? () => _seat(context) : null,
              ),
            ),
          ),
        ],
      ),
      _ => const LoadingState(),
    };
  }

  Future<void> _seat(BuildContext context, {int? chairId}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final chairName = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => SeatStudentsView(clinicId: clinicId, chairId: chairId),
      ),
    );
    if (chairName == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.chairsNowSeated(chairName))),
    );
  }

  static Future<void> _free(
    BuildContext context,
    ChairBoardViewModel viewModel,
    ChairNow chair,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.chairsNowFreeTitle(chair.displayName),
      message: l10n.chairsNowFreeMessage(
        _names(l10n.localeName, chair.students),
      ),
      confirmLabel: l10n.chairsNowFreeConfirm,
    );
    if (!confirmed) return;
    final error = await viewModel.free(chair.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error?.localizedMessage(l10n) ??
              l10n.chairsNowFreed(chair.displayName),
        ),
      ),
    );
  }
}

String _names(String locale, List<BoardStudent> students) =>
    students.map((s) => pickName(locale, s.nameAr, s.nameEn)).join(' · ');

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final ChairBoardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final board = state.board;
    final locale = l10n.localeName;
    final counts = board.counts;
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (board.closed)
            Row(
              key: const ValueKey('chairsNow.closed'),
              children: [
                const Icon(Icons.bedtime_outlined),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.chairsNowClosed,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            )
          else
            Text(
              l10n.chairsNowSession(
                pickName(
                  locale,
                  board.clinic.sessionNameAr,
                  board.clinic.sessionNameEn,
                ),
              ),
              key: const ValueKey('chairsNow.session'),
              style: theme.textTheme.titleMedium,
            ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final shown in ChairShown.values)
                if (counts[shown] case final count?)
                  StatusChip(
                    key: ValueKey('chairsNow.count.${shown.name}'),
                    label: l10n.chairsNowStateCount(shown.label(l10n), count),
                    tone: shown.tone,
                  ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.refreshFailed)
            Row(
              key: const ValueKey('chairsNow.refreshFailed'),
              children: [
                Icon(Icons.sync_problem, color: theme.colorScheme.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.chairsNowRefreshFailed(
                      clockTime(locale, state.updatedAt),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              l10n.chairsNowUpdated(clockTime(locale, state.updatedAt)),
              key: const ValueKey('chairsNow.updated'),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _ChairCard extends StatelessWidget {
  const _ChairCard({
    super.key,
    required this.chair,
    required this.board,
    required this.working,
    required this.onSeat,
    required this.onFree,
  });

  final ChairNow chair;
  final ChairBoard board;
  final int? working;
  final VoidCallback onSeat;
  final VoidCallback onFree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final shown = board.shownOf(chair);
    final busyHere = working == chair.id;
    final lines = <String>[
      if (chair.students.isNotEmpty) _names(locale, chair.students),
      if (chair.seatedAt case final at?)
        switch (pickName(locale, chair.seatedByNameAr, chair.seatedByNameEn)) {
          '' => l10n.chairsNowSinceTime(clockTime(locale, at)),
          final name => l10n.chairsNowSince(clockTime(locale, at), name),
        },
      if (shown == ChairShown.outOfService) ...[
        if (pickName(locale, chair.faultNameAr, chair.faultNameEn)
            case final fault when fault.isNotEmpty)
          fault
        else if (chair.statusReason.trim().isNotEmpty)
          chair.statusReason.trim(),
        if (chair.statusSince case final since?)
          l10n.chairsNowOutSince(shortDate(locale, since)),
      ],
      if (shown == ChairShown.reserved) l10n.chairsNowReservedHint,
    ];
    return Card(
      margin: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChairStateIcon(shown: shown),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chair.displayName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      StatusChip(
                        key: ValueKey(
                          'chairsNow.state.${chair.id}.${shown.name}',
                        ),
                        label: shown.label(l10n),
                        tone: shown.tone,
                      ),
                    ],
                  ),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: AppSpacing.xs,
                      ),
                      child: Text(line),
                    ),
                  if (busyHere)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(top: AppSpacing.sm),
                      child: LinearProgressIndicator(),
                    )
                  else if (chair.state == ChairState.busy)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: OutlinedButton.icon(
                        key: ValueKey('chairsNow.free.${chair.id}'),
                        icon: const Icon(Icons.logout),
                        label: Text(l10n.chairsNowFree),
                        onPressed: working == null ? onFree : null,
                      ),
                    )
                  else if (board.seatBlock(chair.id) == SeatBlock.none)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        key: ValueKey('chairsNow.seatHere.${chair.id}'),
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        label: Text(l10n.chairsNowSeatHere),
                        onPressed: working == null ? onSeat : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
