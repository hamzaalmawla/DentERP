import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_messages.dart';
import '../../../core/l10n/language_names.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/auth.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/session/view/logout_dialog.dart';
import '../../auth/session/view/role_names.dart';
import '../../unsent/view/unsent_view.dart';
import '../viewmodel/profile_view_model.dart';

/// The Profile tab of every app role (ST-15).
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(profileViewModelProvider);
    final viewModel = ref.read(profileViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
        children: [
          switch (state.profile) {
            AsyncData(:final value) => _Header(profile: value, name: state.displayName!),
            AsyncError(:final error) => ErrorState(
              key: const ValueKey('profile.error'),
              message: error is ApiError
                  ? error.localizedMessage(l10n)
                  : l10n.profileLoadFailed,
              onRetry: viewModel.retry,
            ),
            _ => const Padding(
              padding: EdgeInsetsDirectional.all(AppSpacing.lg),
              child: LoadingState(),
            ),
          },
          if (state.roles.isNotEmpty)
            ListTile(
              key: const ValueKey('profile.roles'),
              leading: const Icon(Icons.badge_outlined),
              title: Text(l10n.profileRoles),
              subtitle: Text(state.roles.map((role) => roleName(l10n, role)).join(' · ')),
            ),
          if (state.activeRole case final active? when state.canSwitchRole)
            ListTile(
              key: const ValueKey('profile.switchRole'),
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.routerSwitchRole),
              subtitle: Text(l10n.profileActiveRole(roleName(l10n, active))),
              onTap: () => context.go(AppRoutes.rolePicker),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(l10n.profileLanguage, style: Theme.of(context).textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
            child: SegmentedButton<String>(
              key: const ValueKey('profile.language'),
              segments: [
                for (final locale in appLocales)
                  ButtonSegment(
                    value: locale.languageCode,
                    label: Text(languageName(l10n, locale)),
                  ),
              ],
              selected: {state.locale.languageCode},
              onSelectionChanged: (selection) =>
                  viewModel.setLanguage(Locale(selection.first)).ignore(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          ListTile(
            key: const ValueKey('profile.unsent'),
            leading: const Icon(Icons.cloud_upload_outlined),
            title: Text(l10n.unsentTitle),
            subtitle: Text(l10n.unsentProfileHint),
            onTap: () => openUnsent(context).ignore(),
          ),
          ListTile(
            key: const ValueKey('profile.logout'),
            leading: const Icon(Icons.logout),
            title: Text(l10n.sessionLogout),
            onTap: () async {
              final unsent = await viewModel.hasUnsentWork();
              if (!context.mounted) return;
              if (await confirmLogout(context, unsent: unsent)) await viewModel.logout();
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile, required this.name});

  final Profile profile;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = [
      l10n.profileUsername(profile.username),
      if (profile.universityId case final id? when id.isNotEmpty) l10n.profileUniversityId(id),
    ];
    return ListTile(
      key: const ValueKey('profile.header'),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: const Icon(Icons.person),
      ),
      title: Text(name, style: theme.textTheme.titleLarge),
      subtitle: Text(details.join('\n')),
      isThreeLine: details.length > 1,
    );
  }
}
