import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/maintenance.dart';
import 'maintenance_tickets_providers.dart';

/// Finds a ticket known only by its id, as a notification names it (US-24): its detail
/// also needs its chair. The value is null when the technician has no such ticket.
class TicketLookupViewModel extends AsyncNotifier<Ticket?> {
  TicketLookupViewModel(this.ticketId);

  final int ticketId;

  @override
  Future<Ticket?> build() =>
      ref.read(maintenanceTicketsRepositoryProvider).find(ticketId);

  /// Looks again (retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final ticketLookupViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<TicketLookupViewModel, Ticket?, int>(
      TicketLookupViewModel.new,
      retry: noMaintenanceTicketsRetry,
    );
