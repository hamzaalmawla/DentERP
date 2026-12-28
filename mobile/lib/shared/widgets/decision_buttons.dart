import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// A supervisor's two answers to work that waits for them: return it to the student, in
/// crimson, or approve it, the wider button. A button without a callback is disabled.
class DecisionButtons extends StatelessWidget {
  const DecisionButtons({
    super.key,
    required this.returnKey,
    required this.returnLabel,
    required this.onReturn,
    required this.approveKey,
    required this.approveLabel,
    required this.onApprove,
    this.busy = false,
  });

  final Key returnKey;
  final String returnLabel;
  final VoidCallback? onReturn;
  final Key approveKey;
  final String approveLabel;
  final VoidCallback? onApprove;

  /// The answer is on its way to the server.
  final bool busy;

  static const _padding = EdgeInsetsDirectional.symmetric(
    horizontal: AppSpacing.sm,
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 5,
        child: OutlinedButton.icon(
          key: returnKey,
          style: OutlinedButton.styleFrom(
            padding: _padding,
            foregroundColor: AppColors.error,
            side: onReturn == null
                ? null
                : const BorderSide(color: AppColors.error),
          ),
          icon: const Icon(Icons.undo),
          label: Text(returnLabel),
          onPressed: onReturn,
        ),
      ),
      const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
      Expanded(
        flex: 7,
        child: FilledButton.icon(
          key: approveKey,
          style: FilledButton.styleFrom(padding: _padding),
          icon: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(approveLabel),
          onPressed: onApprove,
        ),
      ),
    ],
  );
}
