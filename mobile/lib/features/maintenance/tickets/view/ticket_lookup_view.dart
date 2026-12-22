import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/ticket_lookup_view_model.dart';
import 'ticket_detail_view.dart';

/// The ticket of a notification (US-24), known only by its id: its detail once it is
/// found, a message when the technician has no such ticket, or the failure with a retry.
class TicketLookupView extends ConsumerWidget {
  const TicketLookupView({super.key, required this.ticketId});

  final int ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = ticketLookupViewModelProvider(ticketId);
    final state = ref.watch(provider);
    if (state.value case final ticket?) {
      return TicketDetailView(ticketId: ticket.id, chairId: ticket.chairId);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mtTicketsNumber(ticketId))),
      body: switch (state) {
        _ when state.isLoading => const LoadingState(),
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('mtTicketLookup.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.mtTicketsDetailLoadFailed,
          onRetry: () => ref.read(provider.notifier).refresh().ignore(),
        ),
        _ => EmptyState(
          key: const ValueKey('mtTicketLookup.notAvailable'),
          message: l10n.mtTicketsNotAvailable,
        ),
      },
    );
  }
}
