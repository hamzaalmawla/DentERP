import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/maintenance_chairs.dart';
import 'maintenance_chairs_providers.dart';

/// The technician's home (MT-02): each clinic with its chairs in and out of service, and
/// the open tickets by age.
class MaintenanceClinicsState {
  MaintenanceClinicsState({required this.clinics, required this.ticketAges})
    : openTickets = ticketAges.values.fold(0, (sum, n) => sum + n);

  final List<ClinicOverview> clinics;

  /// How many open tickets fall in each age, every age present.
  final Map<TicketAge, int> ticketAges;

  /// Every open ticket, in every clinic.
  final int openTickets;
}

/// Loads the clinics with their chairs and the open tickets together.
class MaintenanceClinicsViewModel
    extends AsyncNotifier<MaintenanceClinicsState> {
  @override
  Future<MaintenanceClinicsState> build() async {
    final repository = ref.read(maintenanceChairsRepositoryProvider);
    final clinicsCall = repository.clinics();
    final ticketsCall = repository.openTickets();
    // Both at once; the first failure is shown (an ApiError has a localized message).
    await Future.wait([clinicsCall, ticketsCall]);
    final clinics = await clinicsCall;
    final tickets = await ticketsCall;
    return MaintenanceClinicsState(
      clinics: List.unmodifiable(clinicOverviews(clinics, tickets)),
      ticketAges: Map.unmodifiable(ticketsByAge(tickets)),
    );
  }

  /// Loads everything again (pull to refresh, retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final maintenanceClinicsViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      MaintenanceClinicsViewModel,
      MaintenanceClinicsState
    >(MaintenanceClinicsViewModel.new, retry: noMaintenanceChairsRetry);
