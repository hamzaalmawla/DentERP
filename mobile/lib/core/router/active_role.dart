import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/session/model/auth_session.dart';
import '../../features/auth/session/viewmodel/auth_session_controller.dart';
import '../../shared/models/enums.dart';
import '../api/api_providers.dart';

/// The roles that have an interface in the app, in the order the role picker lists them.
const appInterfaceRoles = <Role>[Role.student, Role.supervisor, Role.technician];

/// The app roles among [roles].
List<Role> appRolesOf(List<Role> roles) =>
    appInterfaceRoles.where(roles.contains).toList(growable: false);

/// The interface the user works in: the role chosen in the role picker, or the only app
/// role. Null while logged out, or while a user with several app roles has not chosen.
/// Choosing also sets the `X-Active-Role` header; a user with one role sends none.
class ActiveAppRole extends Notifier<Role?> {
  @override
  Role? build() {
    ref.listen<AuthSession>(authSessionProvider, (_, next) {
      final chosen = state;
      if (next is! AuthLoggedIn) {
        select(null);
      } else if (chosen != null) {
        // The server may have changed the roles since: a role taken away is not used any more.
        select(appRolesOf(next.roles).contains(chosen) ? chosen : null);
      }
    });
    return null;
  }

  void select(Role? role) {
    state = role;
    final session = ref.read(authSessionProvider);
    final several = session is AuthLoggedIn && appRolesOf(session.roles).length > 1;
    ref.read(apiActiveRoleProvider.notifier).select(several ? role?.json : null);
  }
}

final activeAppRoleProvider = NotifierProvider<ActiveAppRole, Role?>(ActiveAppRole.new);
