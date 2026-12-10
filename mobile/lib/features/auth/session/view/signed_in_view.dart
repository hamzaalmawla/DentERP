import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/auth_session_controller.dart';
import 'role_names.dart';

/// The screen after login until the role shells exist (P2.2b): who is logged in, and
/// log out after a confirmation.
class SignedInView extends ConsumerWidget {
  const SignedInView({super.key, required this.roles});

  final List<Role> roles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    Future<void> logout() async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.sessionLogout,
        message: l10n.sessionLogoutConfirm,
        confirmLabel: l10n.sessionLogout,
      );
      if (confirmed) await ref.read(authSessionProvider.notifier).logout();
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.sessionSignedIn, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final role in roles)
                    StatusChip(label: roleName(l10n, role), tone: StatusTone.info),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                key: const ValueKey('session.logout'),
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: Text(l10n.sessionLogout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
