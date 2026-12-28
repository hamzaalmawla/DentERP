import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/maintenance.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/maintenance_chairs.dart';
import '../viewmodel/chair_detail_view_model.dart';
import 'maintenance_chairs_labels.dart';

/// Chair detail (MT-07, MT-08): the chair's status with the button that sets it in or out
/// of service (a reason is required), then its tickets with every move and its rounds.
class ChairDetailView extends ConsumerWidget {
  const ChairDetailView({
    super.key,
    required this.chairId,
    required this.chairNumber,
  });

  final int chairId;
  final int chairNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = chairDetailViewModelProvider(chairId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mtChairsChairLabel(chairNumber))),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('mtChair.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.mtChairsDetailLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            children: [
              _StatusCard(
                state: value,
                onChange: () => _changeStatus(context, viewModel, value),
              ),
              _Heading(l10n.mtChairsTicketsHeading),
              if (value.detail.tickets.isEmpty)
                _None(l10n.mtChairsNoTickets, valueKey: 'mtChair.noTickets'),
              for (final ticket in value.detail.tickets)
                _TicketCard(ticket: ticket, detail: value.detail),
              _Heading(l10n.mtChairsRoundsHeading),
              if (value.detail.rounds.isEmpty)
                _None(l10n.mtChairsNoRounds, valueKey: 'mtChair.noRounds'),
              for (final round in value.detail.rounds)
                _RoundCard(round: round, detail: value.detail),
            ],
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    ChairDetailViewModel viewModel,
    ChairDetailState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final target = nextChairStatus(state.detail.status);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: target == ChairStatus.inService
            ? l10n.mtChairsPutBack
            : l10n.mtChairsTakeOut,
      ),
    );
    if (reason == null) return;
    final outcome = await viewModel.changeStatus(reason);
    final message = switch (outcome) {
      ChairStatusChanged(:final result) =>
        result.status == ChairStatus.inService
            ? l10n.mtChairsNowInService(chairNumber)
            : l10n.mtChairsNowOutOfService(chairNumber),
      ChairStatusFailed(:final error) => error.localizedMessage(l10n),
      ChairStatusInvalid(problem: ChairReasonProblem.empty) =>
        l10n.mtChairsReasonRequired,
      ChairStatusInvalid(problem: ChairReasonProblem.tooLong) =>
        l10n.mtChairsReasonTooLong(chairReasonMaxLength),
      ChairStatusNotAllowed() || ChairStatusBusy() => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state, required this.onChange});

  final ChairDetailState state;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = state.detail;
    final blocking = detail.blockingTicket;
    final toService = nextChairStatus(detail.status) == ChairStatus.inService;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(
              key: const ValueKey('mtChair.status'),
              label: l10n.chairStatus(detail.status),
              tone: chairStatusTone(detail.status),
            ),
            if (blocking != null && detail.status == ChairStatus.outOfService)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: Text(
                  l10n.mtChairsBlocked(blocking.id),
                  key: const ValueKey('mtChair.blocked'),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('mtChair.change'),
                icon: state.saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        toService
                            ? Icons.check_circle_outline
                            : Icons.block_outlined,
                      ),
                label: Text(
                  toService ? l10n.mtChairsPutBack : l10n.mtChairsTakeOut,
                ),
                onPressed: detail.canChangeStatus && !state.saving
                    ? onChange
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for the reason of a status change; pops it, or null when cancelled. Save with no
/// reason shows "write the reason" and stays open.
class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title});

  final String title;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  ChairReasonProblem? _problem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final problem = chairReasonProblem(_controller.text);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('mtChair.reason'),
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        maxLength: chairReasonMaxLength,
        decoration: InputDecoration(
          labelText: l10n.mtChairsReasonLabel,
          errorText: switch (_problem) {
            ChairReasonProblem.empty => l10n.mtChairsReasonRequired,
            ChairReasonProblem.tooLong => l10n.mtChairsReasonTooLong(
              chairReasonMaxLength,
            ),
            null => null,
          },
        ),
        onChanged: (_) {
          if (_problem != null) setState(() => _problem = null);
        },
      ),
      actions: [
        TextButton(
          key: const ValueKey('mtChair.cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.widgetsCancel),
        ),
        FilledButton(
          key: const ValueKey('mtChair.save'),
          onPressed: _save,
          child: Text(l10n.mtChairsSave),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.xs,
    ),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _None extends StatelessWidget {
  const _None(this.text, {required this.valueKey});

  final String text;
  final String valueKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
    child: Text(text, key: ValueKey(valueKey)),
  );
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.detail});

  final TicketWithEvents ticket;
  final ChairDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final category = detail.categoryName(ticket.categoryId);
    return Card(
      key: ValueKey('mtChair.ticket.${ticket.id}'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  category == null
                      ? l10n.mtChairsTicketNumber(ticket.id)
                      : l10n.mtChairsTicketTitle(ticket.id, category),
                  style: theme.textTheme.titleSmall,
                ),
                StatusChip(
                  label: l10n.ticketStatus(ticket.status),
                  tone: ticketStatusTone(ticket.status),
                ),
                if (ticket.blocksChair)
                  StatusChip(
                    label: l10n.mtChairsBlocksChair,
                    tone: StatusTone.warning,
                  ),
              ],
            ),
            if (ticket.description.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Text(ticket.description),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
              child: Text(
                l10n.mtChairsTicketOpened(
                  l10n.day(ticket.openedAt),
                  l10n.mtChairsAgeDays(ticket.ageDays),
                ),
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (ticket.resolution.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Text(l10n.mtChairsTicketResolution(ticket.resolution)),
              ),
            for (final event in ticket.events)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: AppSpacing.xs,
                  start: AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mtChairsEvent(
                        l10n.moment(event.at),
                        l10n.ticketStatus(event.toStatus),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (event.note.isNotEmpty)
                      Text(event.note, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundCard extends StatelessWidget {
  const _RoundCard({required this.round, required this.detail});

  final HistoryRound round;
  final ChairDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failed = failedChecks(round);
    return Card(
      key: ValueKey('mtChair.round.${round.roundId}'),
      child: ListTile(
        leading: Icon(
          failed.isEmpty ? Icons.check_circle_outline : Icons.error_outline,
          color: failed.isEmpty ? null : Theme.of(context).colorScheme.error,
        ),
        title: Text(
          l10n.mtChairsRoundTitle(
            l10n.roundKind(round.kind),
            l10n.calendarDay(round.day),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (round.late) Text(l10n.mtChairsRoundLate),
            if (failed.isEmpty) Text(l10n.mtChairsRoundAllOk),
            for (final check in failed)
              Text(switch (detail.itemName(check.itemId)) {
                final item? => l10n.mtChairsCheckFailed(item, check.note),
                null => check.note,
              }),
          ],
        ),
      ),
    );
  }
}
