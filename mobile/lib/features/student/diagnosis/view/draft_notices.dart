import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';

/// Where the answers are, in a line under the step's title (NFR-10): nothing until the
/// student changes something.
class DraftStatusLine extends StatelessWidget {
  const DraftStatusLine({
    super.key,
    required this.state,
    required this.onRetry,
  });

  final DiagnosisWizardState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (icon, text) = switch (state.draftStatus) {
      DraftStatus.unchanged => (null, ''),
      DraftStatus.onPhone => (
        Icons.phone_android_outlined,
        l10n.diagnosisDraftOnPhone,
      ),
      DraftStatus.sending => (
        Icons.cloud_upload_outlined,
        l10n.diagnosisDraftSending,
      ),
      DraftStatus.sent => (Icons.cloud_done_outlined, l10n.diagnosisDraftSent),
      DraftStatus.refused => (
        Icons.error_outline,
        l10n.diagnosisDraftRefused(
          state.syncError?.localizedMessage(l10n) ?? l10n.apiErrorGeneric,
        ),
      ),
      DraftStatus.notOnPhone => (
        Icons.error_outline,
        l10n.diagnosisDraftNotOnPhone,
      ),
    };
    if (icon == null) return const SizedBox.shrink();
    final failed = icon == Icons.error_outline;
    final color = failed ? scheme.error : scheme.onSurfaceVariant;
    return Semantics(
      liveRegion: failed,
      child: Padding(
        key: ValueKey('diagnosis.draft.${state.draftStatus.name}'),
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
            if (state.draftStatus == DraftStatus.refused)
              TextButton(
                key: const ValueKey('diagnosis.draft.retry'),
                onPressed: onRetry,
                child: Text(l10n.widgetsRetry),
              ),
          ],
        ),
      ),
    );
  }
}

/// Says that the server's newer draft took the place of answers that were not sent, until
/// the student has read it.
class ReplacedNotice extends StatelessWidget {
  const ReplacedNotice({super.key, required this.onRead});

  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Notice(
      key: const ValueKey('diagnosis.replaced'),
      icon: Icons.sync_problem_outlined,
      text: l10n.diagnosisReplaced,
      action: TextButton(
        key: const ValueKey('diagnosis.replaced.read'),
        onPressed: onRead,
        child: Text(l10n.diagnosisReplacedRead),
      ),
    );
  }
}

/// The supervisor's [comment] on a returned diagnosis (US-13), on every step. A long one
/// is cut here and opens whole.
class ReturnedNotice extends StatelessWidget {
  const ReturnedNotice({super.key, required this.comment});

  final String comment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Notice(
      key: const ValueKey('diagnosis.returned'),
      icon: Icons.assignment_return_outlined,
      title: l10n.diagnosisReturnedTitle,
      text: comment,
      maxLines: 2,
      action: IconButton(
        key: const ValueKey('diagnosis.returned.open'),
        tooltip: l10n.diagnosisReturnedOpen,
        icon: const Icon(Icons.open_in_full),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.diagnosisReturnedTitle),
            content: SingleChildScrollView(child: Text(comment)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.diagnosisReplacedRead),
              ),
            ],
          ),
        ).ignore(),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.icon,
    required this.text,
    required this.action,
    this.title,
    this.maxLines,
  });

  final IconData icon;
  final String? title;
  final String text;
  final int? maxLines;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onTertiaryContainer;
    return Semantics(
      container: true,
      liveRegion: true,
      child: ColoredBox(
        color: theme.colorScheme.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?)
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                        ),
                      ),
                    Text(
                      text,
                      maxLines: maxLines,
                      overflow: maxLines == null ? null : TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: color),
                    ),
                  ],
                ),
              ),
              action,
            ],
          ),
        ),
      ),
    );
  }
}
