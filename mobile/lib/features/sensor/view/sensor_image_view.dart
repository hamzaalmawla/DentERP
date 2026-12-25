import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../viewmodel/sensor_images_view_model.dart';
import 'sensor_labels.dart';

/// One sensor image in full. "Attach as X-ray" closes the screen with its bytes. It closes by
/// itself when the image leaves the list, as when the chair is freed (BR-16).
class SensorImageView extends ConsumerStatefulWidget {
  const SensorImageView({
    super.key,
    required this.exportId,
    required this.canAttach,
  });

  final String exportId;
  final bool canAttach;

  @override
  ConsumerState<SensorImageView> createState() => _SensorImageViewState();
}

class _SensorImageViewState extends ConsumerState<SensorImageView> {
  Uint8List? _bytes;
  BridgeErrorCode? _error;

  @override
  void initState() {
    super.initState();
    _load().ignore();
  }

  Future<void> _load() async {
    Uint8List? bytes;
    BridgeErrorCode? error;
    try {
      bytes = await ref
          .read(sensorImagesViewModelProvider.notifier)
          .open(widget.exportId);
      if (bytes == null) error = BridgeErrorCode.imageGone;
    } on BridgeException catch (e) {
      error = e.code;
    }
    if (mounted) {
      setState(() {
        _bytes = bytes;
        _error = error;
      });
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(
      sensorImagesViewModelProvider.select(
        (s) => s.find(widget.exportId) == null,
      ),
      (_, gone) {
        if (!gone) return;
        final route = ModalRoute.of(context);
        if (route != null && route.isActive) {
          Navigator.of(context).removeRoute(route);
        }
      },
    );
    final name = ref.watch(
      sensorImagesViewModelProvider.select(
        (s) => s.find(widget.exportId)?.$1.patientName ?? '',
      ),
    );
    final bytes = _bytes;
    return Scaffold(
      appBar: AppBar(title: Text(name.isEmpty ? l10n.sensorNoName : name)),
      body: switch (_error) {
        final error? => ErrorState(
          key: const ValueKey('sensor.openError'),
          message: sensorErrorLabel(l10n, error),
          onRetry: _retry,
        ),
        null when bytes == null => const LoadingState(),
        _ => InteractiveViewer(
          maxScale: 6,
          child: Center(child: SensorPicture(bytes: bytes!)),
        ),
      },
      bottomNavigationBar: widget.canAttach && bytes != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: FilledButton.icon(
                  key: const ValueKey('sensor.attach'),
                  icon: const Icon(Icons.attach_file),
                  label: Text(l10n.sensorAttach),
                  onPressed: () => Navigator.of(context).pop(bytes),
                ),
              ),
            )
          : null,
    );
  }
}

/// A sensor image from memory. Flutter's image cache lets go of it with the widget, so a
/// patient's X-ray is not kept there after the chair is freed.
class SensorPicture extends StatefulWidget {
  const SensorPicture({
    super.key,
    required this.bytes,
    this.fit = BoxFit.contain,
  });

  final Uint8List bytes;
  final BoxFit fit;

  @override
  State<SensorPicture> createState() => _SensorPictureState();
}

class _SensorPictureState extends State<SensorPicture> {
  late MemoryImage _image = MemoryImage(widget.bytes);

  @override
  void didUpdateWidget(SensorPicture old) {
    super.didUpdateWidget(old);
    if (identical(old.bytes, widget.bytes)) return;
    _image.evict().ignore();
    _image = MemoryImage(widget.bytes);
  }

  @override
  void dispose() {
    _image.evict().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image(
    image: _image,
    fit: widget.fit,
    errorBuilder: (_, _, _) =>
        const Center(child: Icon(Icons.broken_image_outlined)),
  );
}
