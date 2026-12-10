import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/api/api_error_messages.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';

/// A failed load: an icon, the localized message and, when [onRetry] is given, a retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry});

  /// Builds the message from an API error code through the one error-message map.
  static Widget fromError(ApiError error, {Key? key, VoidCallback? onRetry}) {
    return Builder(
      key: key,
      builder: (context) => ErrorState(
        message: error.localizedMessage(AppLocalizations.of(context)),
        onRetry: onRetry,
      ),
    );
  }

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context).widgetsRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
