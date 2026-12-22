import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/role_shell.dart';
import '../notifications/view/notifications_badge.dart';
import '../notifications/view/notifications_tab.dart';
import '../profile/view/profile_view.dart';
import 'chairs/view/maintenance_clinics_view.dart';
import 'chairs/viewmodel/maintenance_clinics_view_model.dart';
import 'rounds/view/maintenance_round_view.dart';
import 'tickets/view/maintenance_tickets_view.dart';
import 'tickets/view/ticket_lookup_view.dart';
import 'tickets/viewmodel/ticket_list_view_model.dart';

/// The Maintenance interface (design section 10): Clinics · Tickets · Notifications ·
/// Profile. Each feature replaces its tab's placeholder here and adds its sub-routes under
/// the tab's path.
abstract final class MaintenanceRoutes {
  static const prefix = '/maintenance/';
  static const home = clinics;
  static const clinics = '/maintenance/clinics';
  static const tickets = '/maintenance/tickets';
  static const notifications = '/maintenance/notifications';
  static const profile = '/maintenance/profile';

  /// The round, from the Clinics top bar.
  static String round() => '$clinics/round';

  /// Ticket [id], as a notification opens it (US-24).
  static String ticket(int id) => '$tickets/$id';

  static final tabs = <RoleTab>[
    RoleTab(
      path: clinics,
      icon: Icons.domain_outlined,
      label: (l) => l.navClinics,
      builder: (context, _) => MaintenanceClinicsView(
        onOpenRound: () => _openRound(context).ignore(),
      ),
      routes: [
        GoRoute(path: 'round', builder: (_, _) => const MaintenanceRoundView()),
      ],
    ),
    RoleTab(
      path: tickets,
      icon: Icons.build_outlined,
      label: (l) => l.navTickets,
      builder: (_, _) => const MaintenanceTicketsView(),
      routes: [
        GoRoute(
          path: ':id',
          redirect: (_, state) => _idOf(state) == null ? tickets : null,
          builder: (_, state) => TicketLookupView(ticketId: _idOf(state)!),
        ),
      ],
    ),
    notificationsRoleTab(notifications).withIconWrapper(_badged),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];

  /// Pushes the round, then loads the clinics and the tickets again once the technician is
  /// back: a round with faults opens tickets and can take chairs out of service.
  static Future<void> _openRound(BuildContext context) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(round());
    if (!context.mounted) return;
    container.invalidate(ticketListViewModelProvider);
    await container
        .read(maintenanceClinicsViewModelProvider.notifier)
        .refresh();
  }

  static int? _idOf(GoRouterState state) =>
      int.tryParse(state.pathParameters['id'] ?? '');

  /// The Notifications tab icon with the unread count (US-24).
  static Widget _badged(Widget icon) => NotificationsBadge(child: icon);
}
