import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/session/view/logout_dialog.dart';
import '../../features/auth/session/viewmodel/auth_session_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';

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
        final session = ref.read(authSessionProvider.notifier);
        final unsent = await session.hasUnsentWork();
        if (!context.mounted) return;
        if (await confirmLogout(context, unsent: unsent)) await session.logout();
      },
    );
  }
}
