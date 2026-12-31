import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/session/model/auth_session.dart';
import '../../features/auth/session/view/role_names.dart';
import '../../features/auth/session/viewmodel/auth_session_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/models/enums.dart';
import '../../shared/widgets/widgets.dart';
import '../theme/app_tokens.dart';
import 'active_role.dart';
import 'placeholder_tab.dart';
import 'redirect.dart';

/// For a user with several app roles: choose the interface to work in, then open that
/// role's home.
class RolePickerView extends ConsumerWidget {
  const RolePickerView({super.key});

  static IconData _icon(Role role) => switch (role) {
    Role.supervisor => Icons.fact_check_outlined,
    Role.technician => Icons.build_outlined,
    _ => Icons.school_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider);
    final roles = session is AuthLoggedIn ? appRolesOf(session.roles) : const <Role>[];
    final active = ref.watch(activeAppRoleProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routerPickRoleTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        children: [
          Text(l10n.routerPickRoleExplanation),
          const SizedBox(height: AppSpacing.md),
          for (final role in roles)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              child: Material(
                color: AppColors.fill,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                clipBehavior: Clip.antiAlias,
                child: ItemRow(
                  key: ValueKey('roles.${role.json}'),
                  leading: LeadTile(icon: _icon(role)),
                  title: roleName(l10n, role),
                  value: role == active ? const Icon(Icons.check, color: AppColors.primary) : null,
                  onTap: () {
                    ref.read(activeAppRoleProvider.notifier).select(role);
                    // The picker stays open while a role is active (to switch), so leave it here.
                    context.go(homeOf(role));
                  },
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          const LogoutTile(),
        ],
      ),
    );
  }
}
