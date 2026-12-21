import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/maintenance.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/maintenance_tickets.dart';
import '../viewmodel/ticket_list_view_model.dart';
import 'ticket_detail_view.dart';
import 'ticket_labels.dart';

/// The Tickets tab (MT-05, US-19): the tickets still to repair, oldest first, or the
/// resolved ones. A ticket opens to its detail.
class MaintenanceTicketsView extends ConsumerWidget {
  const MaintenanceTicketsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(ticketListViewModelProvider);
    final viewModel = ref.read(ticketListViewModelProvider.notifier);
    final value = state.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mtTicketsTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            child: SegmentedButton<TicketFilter>(
              key: const ValueKey('mtTickets.filter'),
              segments: [
                ButtonSegment(
                  value: TicketFilter.unresolved,
                  label: Text(
                    l10n.mtTicketsFilterUnresolved,
                    key: const ValueKey('mtTickets.filter.unresolved'),
                  ),
                ),
                ButtonSegment(
                  value: TicketFilter.resolved,
                  label: Text(
                    l10n.mtTicketsFilterResolved,
                    key: const ValueKey('mtTickets.filter.resolved'),
                  ),
                ),
              ],
              selected: {value?.filter ?? TicketFilter.unresolved},
              onSelectionChanged: (selected) =>
                  viewModel.selectFilter(selected.single).ignore(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncError(:final error) when !state.isLoading => ErrorState(
                key: const ValueKey('mtTickets.error'),
                message: error is ApiError
                    ? error.localizedMessage(l10n)
                    : l10n.mtTicketsLoadFailed,
                onRetry: () => viewModel.refresh().ignore(),
              ),
              _ when value != null && !state.isLoading => RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: _TicketList(state: value),
              ),
              _ => const LoadingState(),
            },
          ),
        ],
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  const _TicketList({required this.state});

  final TicketListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.tickets.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        children: [
          Text(
            state.filter == TicketFilter.resolved
                ? l10n.mtTicketsEmptyResolved
                : l10n.mtTicketsEmptyUnresolved,
            key: const ValueKey('mtTickets.empty'),
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      children: [
        for (final ticket in state.tickets)
          _TicketTile(ticket: ticket, names: state.names),
      ],
    );
  }
}

class _TicketTile extends StatelessWidget {
  const _TicketTile({required this.ticket, required this.names});

  final Ticket ticket;
  final TicketNames names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final place = l10n.ticketPlace(names, ticket.clinicId, ticket.chairId);
    return Card(
      key: ValueKey('mtTickets.ticket.${ticket.id}'),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                TicketDetailView(ticketId: ticket.id, chairId: ticket.chairId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ticketTitle(ticket.id, names.category(ticket.categoryId)),
                style: theme.textTheme.titleSmall,
              ),
              if (place != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                  child: Text(place),
                ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(
                    label: l10n.ticketStatusLabel(ticket.status),
                    tone: ticketTone(ticket.status),
                  ),
                  if (ticket.blocksChair)
                    StatusChip(
                      label: l10n.mtTicketsBlocksChair,
                      tone: StatusTone.warning,
                    ),
                  if (ticket.isExternal)
                    StatusChip(
                      label: l10n.mtTicketsRepairedOutside,
                      tone: StatusTone.info,
                    ),
                  Text(
                    l10n.mtTicketsAge(ticket.ageDays),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
