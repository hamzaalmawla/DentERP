import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/book_pages_border.dart';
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
  static const double toolbarHeight = 66 + BookPagesBorder.depth;

  /// The name of the screen.
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final name = state.displayName;
    if (name == null) return Text(title);
    final text = Theme.of(context).textTheme;
    final role = state.currentRole;
    // The initial of the name itself, not of a title such as "د.".
    final initial = name
        .split(' ')
        .firstWhere((word) => word.isNotEmpty && !word.endsWith('.'), orElse: () => name)
        .characters
        .first;
    return Padding(
      // Over the pages at the bottom of the bar.
      padding: const EdgeInsetsDirectional.only(bottom: BookPagesBorder.depth * .6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.onPrimary,
            foregroundColor: AppColors.secondary,
            child: ExcludeSemantics(
              child: Text(
                initial,
                key: const ValueKey('signedIn.initial'),
                style: text.titleLarge?.copyWith(color: AppColors.secondary),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}
