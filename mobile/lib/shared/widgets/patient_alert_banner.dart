import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../models/patients.dart';

/// The red line with a patient's medical alerts (design section 10), on every patient
/// screen. It names them on one line; a tap shows them in full. Draws nothing without
/// alerts.
class PatientAlertBanner extends StatelessWidget {
  const PatientAlertBanner({super.key, required this.alerts});

  final List<MedicalAlert> alerts;

  static String _inFull(MedicalAlert alert) =>
      alert.details.isEmpty ? alert.question : '${alert.question}: ${alert.details}';

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final names = alerts.map(_inFull).join(l10n.localeName == 'ar' ? '، ' : ', ');
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: AppColors.error,
        child: InkWell(
          onTap: () => _show(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.onError),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      names,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      semanticsLabel: '${l10n.widgetsPatientAlertsTitle}: $names',
                      style: text.bodyLarge?.copyWith(
                        color: AppColors.onError,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.expand_more, color: AppColors.onError),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocalizations.of(context).widgetsPatientAlertsTitle,
                style: text.titleLarge?.copyWith(color: AppColors.error),
              ),
              for (final alert in alerts)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
                  child: Text(_inFull(alert), style: text.titleMedium),
                ),
            ],
          ),
        ),
      );
    },
  ).ignore();
}
