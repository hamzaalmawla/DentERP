import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../models/patients.dart';

/// The red banner listing a patient's medical alerts (design section 10), shown on every
/// patient screen. Draws nothing when there are no alerts.
class PatientAlertBanner extends StatelessWidget {
  const PatientAlertBanner({super.key, required this.alerts});

  final List<MedicalAlert> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          child: Container(
            width: double.infinity,
            color: scheme.error,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: scheme.onError),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).widgetsPatientAlertsTitle,
                        style: text.titleSmall?.copyWith(color: scheme.onError),
                      ),
                    ),
                  ],
                ),
                for (final alert in alerts)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: AppSpacing.xs,
                    ),
                    child: Text(
                      alert.details.isEmpty
                          ? alert.question
                          : '${alert.question}: ${alert.details}',
                      style: text.bodyLarge?.copyWith(
                        color: scheme.onError,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
