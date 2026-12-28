import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_messages.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/sensor_images_view_model.dart';
import 'sensor_picture.dart';

/// One sensor image in full. "Attach as X-ray" takes it for [patientId] and closes the screen
/// with the media id. The screen closes by itself when the image leaves the list, as when the
/// chair is freed (BR-16).
class SensorImageView extends ConsumerStatefulWidget {
  const SensorImageView({super.key, required this.imageId, this.patientId});

  final int imageId;

  /// Null: only look at the image.
  final int? patientId;

  @override
  ConsumerState<SensorImageView> createState() => _SensorImageViewState();
}

class _SensorImageViewState extends ConsumerState<SensorImageView> {
  bool _attaching = false;

  Future<void> _attach(int patientId) async {
    if (_attaching) return;
    setState(() => _attaching = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final media = await ref
          .read(sensorImagesViewModelProvider.notifier)
          .attach(widget.imageId, patientId: patientId);
      if (mounted) Navigator.of(context).pop(media.id);
    } on ApiError catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.localizedMessage(l10n))),
      );
      if (!mounted) return;
      setState(() => _attaching = false);
      _closeWhenGone();
    }
  }

  void _closeWhenGone() {
    // The answer to "attach" decides first.
    if (_attaching) return;
    final images = ref.read(sensorImagesViewModelProvider);
    if (images.find(widget.imageId) != null) return;
    final route = ModalRoute.of(context);
    if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(sensorImagesViewModelProvider, (_, _) => _closeWhenGone());
    final image = ref.watch(
      sensorImagesViewModelProvider.select((s) => s.find(widget.imageId)),
    );
    final label = image?.label ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(label.isEmpty ? l10n.sensorNoName : label)),
      body: image == null
          ? null
          : InteractiveViewer(
              maxScale: 6,
              child: Center(child: SensorPicture(url: image.url)),
            ),
      bottomNavigationBar: switch (widget.patientId) {
        null => null,
        final patientId => SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: FilledButton.icon(
              key: const ValueKey('sensor.attach'),
              icon: _attaching
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.attach_file),
              label: Text(l10n.sensorAttach),
              onPressed: _attaching ? null : () => _attach(patientId).ignore(),
            ),
          ),
        ),
      },
    );
  }
}
