import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';
import '../model/maintenance_tickets.dart';
import 'maintenance_tickets_providers.dart';

/// The ticket list: the tickets of [filter] in its order, with the names to show them.
class TicketListState {
  const TicketListState({
    required this.filter,
    required this.tickets,
    required this.names,
  });

  final TicketFilter filter;
  final List<Ticket> tickets;
  final TicketNames names;

  TicketListState withFilter(TicketFilter next) =>
      TicketListState(filter: next, tickets: const [], names: names);
}

/// The Tickets tab (MT-05, US-19): the unresolved tickets oldest first, or the resolved
/// ones. Refresh keeps the filter.
class TicketListViewModel extends AsyncNotifier<TicketListState> {
  @override
  Future<TicketListState> build() async {
    final filter = state.value?.filter ?? TicketFilter.unresolved;
    final repository = ref.read(maintenanceTicketsRepositoryProvider);
    final ticketsCall = repository.tickets(filter);
    final clinicsCall = repository.clinics();
    // Both at once; the first failure (an ApiError) is shown.
    await Future.wait<Object?>([ticketsCall, clinicsCall]);
    // The category names; the list shows without them when the lookups cannot be loaded.
    Lookups? lookups;
    try {
      lookups = await ref.read(lookupsProvider.future);
    } on Object {
      lookups = null;
    }
    return TicketListState(
      filter: filter,
      tickets: List.unmodifiable(sortTickets(await ticketsCall, filter)),
      names: TicketNames(
        clinics: await clinicsCall,
        categories: lookups?.faultCategories ?? const [],
      ),
    );
  }

  /// Shows the tickets of [filter].
  Future<void> selectFilter(TicketFilter filter) async {
    final s = state.value;
    if (s == null || s.filter == filter) return;
    state = AsyncData(s.withFilter(filter));
    await refresh();
  }

  /// Loads the list again (pull to refresh, retry, after an action).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final ticketListViewModelProvider =
    AsyncNotifierProvider.autoDispose<TicketListViewModel, TicketListState>(
      TicketListViewModel.new,
      retry: noMaintenanceTicketsRetry,
    );
