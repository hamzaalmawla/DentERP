import 'package:go_router/go_router.dart';

import '../../../shared/models/enums.dart';
import '../../../shared/models/notifications.dart';
import '../../maintenance/maintenance_routes.dart';
import '../../student/student_routes.dart';
import '../../supervisor/supervisor_routes.dart';

/// What a notification is about, written `kind:id` by the backend (design section 9):
/// `case:123`, `diagnosis:7`, `referral:4`, `patient:6`, `ticket:3`, `chair:11`.
class TargetRef {
  const TargetRef(this.kind, this.objectId);

  /// The target in the API's `Notification.target`, or null when it has none.
  static TargetRef? fromApi(NotificationTarget? target) =>
      target == null ? null : TargetRef(target.kind, target.objectId);

  /// Reads `case:123` (a push message's `target`); null for an empty or malformed value.
  static TargetRef? parse(String? value) {
    final parts = (value ?? '').trim().split(':');
    if (parts.length != 2 || parts[0].isEmpty) return null;
    final id = int.tryParse(parts[1]);
    if (id == null || id < 0 || parts[1].startsWith('-')) return null;
    return TargetRef(parts[0], id);
  }

  final String kind;
  final int objectId;

  /// The `kind:id` form, as in a push message.
  String get encoded => '$kind:$objectId';

  @override
  bool operator ==(Object other) =>
      other is TargetRef && other.kind == kind && other.objectId == objectId;

  @override
  int get hashCode => Object.hash(kind, objectId);

  @override
  String toString() => encoded;
}

/// The screen of each target kind in each interface, under the tab that owns it, so the
/// tab's navigation stack and its back button work. The screens themselves come with their
/// features (P2.4 to P2.9); until one exists, [NotificationOpener] stays on the list.
final Map<Role, Map<String, String Function(int id)>> _targetLocations = {
  Role.student: {
    'diagnosis': (id) => '${StudentRoutes.patients}/diagnoses/$id',
    'case': (id) => '${StudentRoutes.workCards}/cases/$id',
    'referral': (id) => '${StudentRoutes.patients}/referrals/$id',
    'patient': (id) => '${StudentRoutes.patients}/$id',
    // A broken chair: the student's chair and session of each day.
    'chair': (_) => StudentRoutes.schedule,
  },
  Role.supervisor: {
    'diagnosis': (id) => '${SupervisorRoutes.approvals}/diagnoses/$id',
    'case': (id) => '${SupervisorRoutes.approvals}/cases/$id',
    'referral': (id) => '${SupervisorRoutes.referrals}/$id',
    'patient': (id) => '${SupervisorRoutes.referrals}/patients/$id',
    'ticket': (id) => '${SupervisorRoutes.clinicToday}/tickets/$id',
    // A broken chair: where the supervisor moves its students.
    'chair': (_) => SupervisorRoutes.clinicToday,
  },
  Role.technician: {'ticket': (id) => '${MaintenanceRoutes.tickets}/$id'},
};

/// The location that opens [target] in the interface of [role]; null when that interface
/// has no screen for it (or there is no target or role).
String? notificationTargetLocation(Role? role, TargetRef? target) {
  if (role == null || target == null) return null;
  return _targetLocations[role]?[target.kind]?.call(target.objectId);
}

/// The Notifications tab of [role]'s interface; null for a role without an interface.
String? notificationsTabOf(Role? role) => switch (role) {
  Role.student => StudentRoutes.notifications,
  Role.supervisor => SupervisorRoutes.notifications,
  Role.technician => MaintenanceRoutes.notifications,
  _ => null,
};

/// The router as the notifications feature uses it (port).
abstract interface class NotificationNavigator {
  /// Whether the app has a screen at [location].
  bool canOpen(String location);

  void go(String location);
}

/// Opens a notification's target in the active interface: its screen when the app has one,
/// otherwise the Notifications tab. A target that arrives before the interface is known
/// (a push that started the app) waits for it.
class NotificationOpener {
  NotificationOpener(this._navigator);

  final NotificationNavigator _navigator;
  Role? _role;
  bool _waiting = false;
  String? _pending;

  /// The active interface changed (null while logged out or choosing a role).
  void roleChanged(Role? role) {
    _role = role;
    if (role != null && _waiting) {
      _waiting = false;
      final target = _pending;
      _pending = null;
      open(target);
    }
  }

  /// Opens the target written `kind:id`, or the Notifications tab when there is none.
  void open(String? target) {
    final role = _role;
    if (role == null) {
      _waiting = true;
      _pending = target;
      return;
    }
    final location = notificationTargetLocation(role, TargetRef.parse(target));
    if (location != null && _navigator.canOpen(location)) {
      _navigator.go(location);
      return;
    }
    final tab = notificationsTabOf(role);
    if (tab != null && _navigator.canOpen(tab)) _navigator.go(tab);
  }
}

/// [NotificationNavigator] over the app's go_router (adapter).
class GoRouterNotificationNavigator implements NotificationNavigator {
  GoRouterNotificationNavigator(this._router);

  final GoRouter _router;

  @override
  bool canOpen(String location) {
    final match = _router.configuration.findMatch(Uri.parse(location));
    return !match.isError && match.isNotEmpty;
  }

  @override
  void go(String location) => _router.go(location);
}
