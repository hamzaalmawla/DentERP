import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/patients_providers.dart';
import 'patient_labels.dart';
import 'patient_screen.dart';

/// One photo or X-ray of the patient record (ST-04) on black, with pinch to zoom and the
/// patient's red banner (US-12). Its signed link is asked for when this screen opens.
class PatientMediaView extends ConsumerWidget {
  const PatientMediaView({super.key, required this.media, required this.alerts});

  final Media media;
  final List<MedicalAlert> alerts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = patientMediaLinksProvider(media.id);
    void retry() => ref.invalidate(provider);
    return PatientScreen(
      title: l10n.mediaKindName(media.kind),
      alerts: alerts,
      body: switch (ref.watch(provider)) {
        AsyncValue(isLoading: true) => const LoadingState(),
        AsyncValue(:final value?) => Image.network(
          value.url,
          fit: BoxFit.contain,
          semanticLabel: l10n.mediaKindName(media.kind),
          frameBuilder: (_, image, frame, wasSynchronouslyLoaded) =>
              frame == null && !wasSynchronouslyLoaded
              ? const LoadingState()
              : ColoredBox(
                  color: Colors.black,
                  child: InteractiveViewer(maxScale: 6, child: SizedBox.expand(child: image)),
                ),
          // Also when the link is over its ten minutes: retrying asks for a new one.
          errorBuilder: (_, _, _) =>
              ErrorState(message: l10n.patientsMediaLoadFailed, onRetry: retry),
        ),
        AsyncValue(:final error) => ErrorState(
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.patientsMediaLoadFailed,
          onRetry: retry,
        ),
      },
    );
  }
}
