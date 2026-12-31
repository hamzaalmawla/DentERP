import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';

/// Says on a form that its photo is from a time it was closed before it was sent (P2.2h).
class RestoredPhotoNote extends StatelessWidget {
  const RestoredPhotoNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
    padding: const EdgeInsetsDirectional.all(AppSpacing.sm + AppSpacing.xs),
    decoration: BoxDecoration(
      color: AppColors.warningTint,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.history, color: AppColors.onWarningTint),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            AppLocalizations.of(context).uploadsRestored,
            style: const TextStyle(color: AppColors.onWarningTint),
          ),
        ),
      ],
    ),
  );
}
