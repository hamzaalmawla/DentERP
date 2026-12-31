import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/session/view/role_names.dart';
import '../viewmodel/profile_view_model.dart';

/// The title of a role's home screen: who is logged in, and the role they work in. Phones
/// are shared in the clinic, so the user sees at once whose account is open.
///
/// While the profile loads, or when it cannot be loaded, it is the plain [title].
class SignedInTitle extends ConsumerWidget {
  const SignedInTitle({super.key, required this.title});

  /// The height the app bar needs for the name over the role.
  static const double toolbarHeight = 72;

  /// The name of the screen.
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final name = state.displayName;
    if (name == null) return Text(title);
    final text = Theme.of(context).textTheme;
    final role = state.currentRole;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          key: const ValueKey('signedIn.name'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleLarge?.copyWith(color: AppColors.onPrimary),
        ),
        if (role != null)
          Text(
            roleName(AppLocalizations.of(context), role),
            key: const ValueKey('signedIn.role'),
            style: text.bodyMedium?.copyWith(color: AppColors.onPrimary, height: 1.3),
          ),
      ],
    );
  }
}
