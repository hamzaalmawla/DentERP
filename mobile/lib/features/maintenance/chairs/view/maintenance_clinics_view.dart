import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/home_actions.dart';
import '../model/maintenance_chairs.dart';
import '../viewmodel/maintenance_clinics_view_model.dart';
import 'chair_detail_view.dart';
import 'maintenance_chairs_labels.dart';

/// The technician's home (MT-02): the open tickets by age, then each clinic with its chairs
/// in and out of service. A clinic opens to its chairs; a chair opens its detail. The top
/// bar offers the round only when [onOpenRound] is set.
class MaintenanceClinicsView extends ConsumerWidget {
  const MaintenanceClinicsView({
    super.key,
    this.onOpenRound,
    this.onOpenNotifications,
    this.onOpenProfile,
  });

  /// Opens the round screen (MT-03).
  final VoidCallback? onOpenRound;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(maintenanceClinicsViewModelProvider);
    final viewModel = ref.read(maintenanceClinicsViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mtChairsTitle),
        actions: [
          if (onOpenRound case final open?)
            IconButton(
              key: const ValueKey('mtChairs.round'),
              icon: const Icon(Icons.checklist_outlined),
              tooltip: l10n.mtRoundTitle,
              onPressed: open,
            ),
          HomeActions(onOpenNotifications: onOpenNotifications, onOpenProfile: onOpenProfile),
        ],
      ),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('mtChairs.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.mtChairsLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            children: [
              _TicketAges(state: value),
              if (value.clinics.isEmpty)
                EmptyState(
                  key: const ValueKey('mtChairs.empty'),
                  message: l10n.mtChairsClinicsEmpty,
                  icon: Icons.domain_disabled_outlined,
                ),
              for (final clinic in value.clinics) _ClinicCard(clinic: clinic),
            ],
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _TicketAges extends StatelessWidget {
  const _TicketAges({required this.state});

  final MaintenanceClinicsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('mtChairs.ticketAges'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.mtChairsTicketsByAge, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.mtChairsOpenTickets(state.openTickets),
              key: const ValueKey('mtChairs.openTickets'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final age in TicketAge.values)
                  Chip(
                    key: ValueKey('mtChairs.age.${age.name}'),
                    avatar: CircleAvatar(
                      child: Text('${state.ticketAges[age] ?? 0}'),
                    ),
                    label: Text(l10n.ticketAge(age)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClinicCard extends StatelessWidget {
  const _ClinicCard({required this.clinic});

  final ClinicOverview clinic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = clinic.clinic.id;
    final oldest = clinic.oldestTicketDays;
    return Card(
      key: ValueKey('mtChairs.clinic.$id'),
      child: ExpansionTile(
        key: ValueKey('mtChairs.clinicTile.$id'),
        title: Text(
          l10n.mtChairsClinicLabel(clinic.clinic.number, clinic.clinic.name),
        ),
        subtitle: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            StatusChip(
              key: ValueKey('mtChairs.in.$id'),
              label: l10n.mtChairsInService(clinic.inService),
              tone: StatusTone.success,
            ),
            StatusChip(
              key: ValueKey('mtChairs.out.$id'),
              label: l10n.mtChairsOutOfService(clinic.outOfService),
              tone: clinic.outOfService > 0
                  ? StatusTone.danger
                  : StatusTone.neutral,
            ),
            Text(
              l10n.mtChairsOpenTickets(clinic.openTickets.length),
              key: ValueKey('mtChairs.tickets.$id'),
            ),
            if (oldest != null)
              Text(
                l10n.mtChairsOldestTicket(l10n.mtChairsAgeDays(oldest)),
                key: ValueKey('mtChairs.oldest.$id'),
              ),
          ],
        ),
        childrenPadding: const EdgeInsetsDirectional.only(
          bottom: AppSpacing.sm,
        ),
        children: [
          if (clinic.chairs.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: Text(
                l10n.mtChairsNoChairs,
                key: ValueKey('mtChairs.noChairs.$id'),
              ),
            ),
          for (final chair in clinic.chairs)
            _ChairRow(
              chair: chair,
              openTickets: clinic.openTicketsOf(chair.id),
            ),
        ],
      ),
    );
  }
}

class _ChairRow extends StatelessWidget {
  const _ChairRow({required this.chair, required this.openTickets});

  final Chair chair;
  final int openTickets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: ValueKey('mtChairs.chair.${chair.id}'),
      leading: const Icon(Icons.event_seat_outlined),
      title: Text(l10n.mtChairsChairLabel(chair.number)),
      subtitle: openTickets > 0
          ? Text(l10n.mtChairsOpenTickets(openTickets))
          : null,
      trailing: StatusChip(
        label: l10n.chairStatus(chair.status),
        tone: chairStatusTone(chair.status),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ChairDetailView(chairId: chair.id, chairNumber: chair.number),
        ),
      ),
    );
  }
}
