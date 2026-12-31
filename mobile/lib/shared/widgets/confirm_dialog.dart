import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Asks the user to confirm an action that cannot be undone. Pops `true` on confirm,
/// `false` on cancel. [otherLabel] is a third button, which cancels and does [onOther].
/// [destructive] draws the confirm button in the error colour.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel,
    this.destructive = false,
    this.otherLabel,
    this.onOther,
  });

  final String title;
  final String message;
  final String? confirmLabel;
  final bool destructive;
  final String? otherLabel;
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      // Large text on a small phone: the text scrolls and the buttons stay in reach.
      scrollable: true,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.widgetsCancel),
        ),
        if (otherLabel case final label?)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
              onOther?.call();
            },
            child: Text(label),
          ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? l10n.widgetsConfirm),
        ),
      ],
    );
  }
}

/// Shows a [ConfirmDialog]; `true` only when the user confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
  String? otherLabel,
  VoidCallback? onOther,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      destructive: destructive,
      otherLabel: otherLabel,
      onOther: onOther,
    ),
  );
  return result ?? false;
}
