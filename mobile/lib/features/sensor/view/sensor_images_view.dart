import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_messages.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/sensor_images.dart';
import '../../../shared/widgets/widgets.dart';
import '../viewmodel/sensor_images_view_model.dart';
import 'sensor_image_view.dart';
import 'sensor_picture.dart';

/// The X-ray sensor images of my clinic, newest first (ST-16, SV-16, US-27). Tapping one opens
/// it. A student, or a supervisor from a review, takes one for [patientId], and the screen
/// closes with its media id; without a patient, a supervisor looks at the images and may remove
/// a wrong one.
class SensorImagesView extends ConsumerWidget {
  const SensorImagesView({super.key, this.patientId, bool supervisor = false})
    : supervisor = supervisor || patientId == null;

  final int? patientId;

  /// Whose list this is: only the text of an empty list differs.
  final bool supervisor;

  /// Opens the list; the media id of the image taken for [patientId], or null.
  static Future<int?> pick(
    BuildContext context, {
    required int patientId,
    bool supervisor = false,
  }) => Navigator.of(context).push<int>(
    MaterialPageRoute(
      builder: (_) =>
          SensorImagesView(patientId: patientId, supervisor: supervisor),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sensorImagesViewModelProvider);
    final viewModel = ref.read(sensorImagesViewModelProvider.notifier);
    final clinics = state.clinics;
    final error = state.error;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sensorTitle)),
      body: switch (state) {
        SensorImagesState(images: [], error: final error?) => ErrorState(
          key: const ValueKey('sensor.error'),
          message: error.localizedMessage(l10n),
          onRetry: () => viewModel.retry().ignore(),
        ),
        SensorImagesState(images: [], loading: true) => const LoadingState(),
        SensorImagesState(images: []) => EmptyState(
          key: const ValueKey('sensor.empty'),
          message: supervisor
              ? l10n.sensorEmptySupervisor
              : l10n.sensorEmptyStudent,
          icon: Icons.image_search_outlined,
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null)
              ListTile(
                key: const ValueKey('sensor.notCurrent'),
                leading: const Icon(Icons.cloud_off_outlined),
                title: Text(error.localizedMessage(l10n)),
              ),
            if (clinics.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final id in clinics)
                      ChoiceChip(
                        key: ValueKey('sensor.clinic.$id'),
                        label: Text(state.clinicNames[id]!),
                        selected: id == state.clinicId,
                        onSelected: (chosen) =>
                            viewModel.chooseClinic(chosen ? id : null),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                children: [
                  for (final image in state.shown)
                    _ImageRow(
                      key: ValueKey('sensor.image.${image.id}'),
                      image: image,
                      patientId: patientId,
                    ),
                ],
              ),
            ),
          ],
        ),
      },
    );
  }
}

/// One image: its preview, the name it was exported under and when.
class _ImageRow extends ConsumerWidget {
  const _ImageRow({super.key, required this.image, required this.patientId});

  static const double _size = 88;

  final SensorImage image;
  final int? patientId;

  Future<void> _open(BuildContext context) async {
    final navigator = Navigator.of(context);
    final mediaId = await navigator.push<int>(
      MaterialPageRoute(
        builder: (_) =>
            SensorImageView(imageId: image.id, patientId: patientId),
      ),
    );
    if (mediaId != null && navigator.mounted) navigator.pop(mediaId);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final viewModel = ref.read(sensorImagesViewModelProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.sensorRemoveTitle,
      message: l10n.sensorRemoveMessage,
      confirmLabel: l10n.sensorRemove,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await viewModel.remove(image.id);
    } on ApiError catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.localizedMessage(l10n))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context).ignore(),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Semantics(
              image: true,
              label: l10n.sensorImage,
              child: Container(
                width: _size,
                height: _size,
                color: theme.colorScheme.surfaceContainerHighest,
                child: SensorPicture(
                  url: image.thumbnailUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    image.label.isEmpty ? l10n.sensorNoName : image.label,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    DateFormat.MMMd(l10n.localeName)
                        .add_jm()
                        .format(image.exportedAt.toLocal()),
                  ),
                ],
              ),
            ),
            if (patientId == null)
              IconButton(
                key: ValueKey('sensor.image.${image.id}.remove'),
                tooltip: l10n.sensorRemove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remove(context, ref).ignore(),
              ),
          ],
        ),
      ),
    );
  }
}

/// The button that opens the sensor images: next to the student's camera and gallery, and in a
/// [supervisor]'s review. [onTaken] gets the media id of the image taken for [patientId]; the
/// server has the file already.
class SensorImagesButton extends StatelessWidget {
  const SensorImagesButton({
    super.key,
    required this.enabled,
    required this.patientId,
    required this.onTaken,
    this.supervisor = false,
  });

  final bool supervisor;
  final bool enabled;
  final int patientId;
  final ValueChanged<int> onTaken;

  Future<void> _pick(BuildContext context) async {
    final mediaId = await SensorImagesView.pick(
      context,
      patientId: patientId,
      supervisor: supervisor,
    );
    if (mediaId != null) onTaken(mediaId);
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: enabled ? () => _pick(context).ignore() : null,
    icon: const Icon(Icons.sensors),
    label: Text(AppLocalizations.of(context).sensorChoose),
  );
}
