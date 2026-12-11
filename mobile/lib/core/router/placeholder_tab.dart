import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/session/model/auth_session.dart';
import '../../features/auth/session/viewmodel/auth_session_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'active_role.dart';
import 'app_routes.dart';

/// The screen of a tab whose feature is not built yet.
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(message: AppLocalizations.of(context).routerComingSoon),
    );
  }
}

/// The profile tab until P2.2c: switch role (when there are several) and log out.
class PlaceholderProfileTab extends ConsumerWidget {
  const PlaceholderProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider);
    final several = session is AuthLoggedIn && appRolesOf(session.roles).length > 1;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        children: [
          if (several)
            ListTile(
              key: const ValueKey('profile.switchRole'),
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.routerSwitchRole),
              onTap: () => context.go(AppRoutes.rolePicker),
            ),
          const LogoutTile(key: ValueKey('profile.logout')),
        ],
      ),
    );
  }
}

/// Log out after a confirmation.
class LogoutTile extends ConsumerWidget {
  const LogoutTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.logout),
      title: Text(l10n.sessionLogout),
      onTap: () async {
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.sessionLogout,
          message: l10n.sessionLogoutConfirm,
          confirmLabel: l10n.sessionLogout,
        );
        if (confirmed) await ref.read(authSessionProvider.notifier).logout();
      },
    );
  }
}
