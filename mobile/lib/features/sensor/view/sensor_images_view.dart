import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../core/api/api_error_messages.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../viewmodel/sensor_images_view_model.dart';
import '../viewmodel/sensor_providers.dart';
import 'sensor_image_view.dart';
import 'sensor_labels.dart';

/// The X-ray sensor images of my clinic, newest first (ST-16, SV-16, US-27). Tapping one opens
/// it. With [canAttach] the user picks one and the screen closes with its bytes; without it, a
/// supervisor looks at the images and may take a wrong row off the list.
class SensorImagesView extends ConsumerWidget {
  const SensorImagesView({super.key, required this.canAttach});

  final bool canAttach;

  /// Opens the list; the image the user picked, ready to upload, or null.
  static Future<Uint8List?> pick(BuildContext context) => Navigator.of(context)
      .push<Uint8List>(
        MaterialPageRoute(
          builder: (_) => const SensorImagesView(canAttach: true),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sensorImagesViewModelProvider);
    final viewModel = ref.read(sensorImagesViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sensorTitle)),
      body: switch (state) {
        SensorImagesState(:final checkError?) => ErrorState(
          key: const ValueKey('sensor.checkError'),
          message: checkError.localizedMessage(l10n),
          onRetry: () => viewModel.refresh().ignore(),
        ),
        SensorImagesState(checking: true, bridges: []) => const LoadingState(),
        SensorImagesState(selected: null) => EmptyState(
          key: const ValueKey('sensor.none'),
          message: canAttach ? l10n.sensorNotSeated : l10n.sensorNoClinic,
          icon: Icons.sensors_off_outlined,
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.bridges.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final bridge in state.bridges)
                      ChoiceChip(
                        key: ValueKey('sensor.clinic.${bridge.clinicId}'),
                        label: Text(sensorClinicName(l10n, bridge)),
                        selected: bridge == state.selected,
                        onSelected: (_) => viewModel.select(bridge).ignore(),
                      ),
                  ],
                ),
              ),
            _ConnectionBar(state: state),
            Expanded(child: _images(context, state, viewModel)),
          ],
        ),
      },
    );
  }

  Widget _images(
    BuildContext context,
    SensorImagesState state,
    SensorImagesViewModel viewModel,
  ) {
    final l10n = AppLocalizations.of(context);
    if (state.entries.isNotEmpty) {
      return ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        children: [
          for (final entry in state.entries)
            _Entry(
              entry: entry,
              canAttach: canAttach,
              canRemove: !canAttach && state.isLive,
            ),
        ],
      );
    }
    final error =
        state.connectError ??
        switch (state.connection) {
          _ when state.connecting => null,
          // The connection keeps trying by itself.
          BridgeConnectionState.reconnecting => BridgeErrorCode.unreachable,
          BridgeConnectionState.unpaired => BridgeErrorCode.notPaired,
          _ => null,
        };
    if (error != null) {
      return ErrorState(
        key: const ValueKey('sensor.connectError'),
        message: sensorErrorLabel(l10n, error),
        onRetry: () => viewModel.reconnect().ignore(),
      );
    }
    if (!state.isLive) return const LoadingState();
    return EmptyState(
      key: const ValueKey('sensor.empty'),
      message: l10n.sensorEmpty,
      icon: Icons.image_search_outlined,
    );
  }
}

/// Says when the list does not follow the clinic's PC now.
class _ConnectionBar extends StatelessWidget {
  const _ConnectionBar({required this.state});

  final SensorImagesState state;

  @override
  Widget build(BuildContext context) {
    // Without images the body itself says it.
    if (state.isLive || state.entries.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const ValueKey('sensor.reconnecting'),
      leading: const Icon(Icons.wifi_off_outlined),
      title: Text(switch (state.connectError) {
        final error? => sensorErrorLabel(l10n, error),
        null => l10n.sensorReconnecting,
      }),
    );
  }
}

/// The images exported under one patient name.
class _Entry extends ConsumerWidget {
  const _Entry({
    required this.entry,
    required this.canAttach,
    required this.canRemove,
  });

  final WaitEntry entry;
  final bool canAttach;
  final bool canRemove;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final viewModel = ref.read(sensorImagesViewModelProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.sensorRemoveTitle,
      message: l10n.sensorRemoveMessage(entry.images.length),
      confirmLabel: l10n.sensorRemove,
      destructive: true,
    );
    if (!confirmed) return;
    if (await viewModel.remove(entry) case final error?) {
      messenger.showSnackBar(
        SnackBar(content: Text(sensorErrorLabel(l10n, error))),
      );
    }
  }

  Future<void> _open(BuildContext context, WaitImage image) async {
    final navigator = Navigator.of(context);
    final picked = await navigator.push<Uint8List>(
      MaterialPageRoute(
        builder: (_) =>
            SensorImageView(exportId: image.exportId, canAttach: canAttach),
      ),
    );
    if (picked != null && navigator.mounted) navigator.pop(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addedAt = entry.addedAt;
    return Column(
      key: ValueKey('sensor.entry.${entry.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(
            entry.patientName.isEmpty ? l10n.sensorNoName : entry.patientName,
          ),
          subtitle: addedAt == null
              ? null
              : Text(
                  DateFormat.MMMd(l10n.localeName)
                      .add_jm()
                      .format(addedAt.toLocal()),
                ),
          trailing: canRemove
              ? IconButton(
                  key: ValueKey('sensor.entry.${entry.id}.remove'),
                  tooltip: l10n.sensorRemove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remove(context, ref).ignore(),
                )
              : null,
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final image in entry.images)
              _Preview(
                image: image,
                onTap: () => _open(context, image).ignore(),
              ),
          ],
        ),
        const Divider(height: AppSpacing.lg),
      ],
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.image, required this.onTap});

  static const double _size = 104;

  final WaitImage image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(sensorPreviewProvider(image.exportId));
    const placeholder = Center(child: Icon(Icons.image_outlined));
    return Semantics(
      button: true,
      label: l10n.sensorImage,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: InkWell(
          key: ValueKey('sensor.image.${image.exportId}'),
          onTap: onTap,
          child: SizedBox.square(
            dimension: _size,
            child: switch (preview) {
              AsyncValue(:final value?) => SensorPicture(
                bytes: value,
                fit: BoxFit.cover,
              ),
              AsyncError() => placeholder,
              _ => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// The button that opens the sensor images next to the camera and the gallery; nothing where
/// the app cannot reach the clinic's PC (iPhone PWA). [onPicked] gets the chosen image.
class SensorImagesButton extends ConsumerWidget {
  const SensorImagesButton({
    super.key,
    required this.enabled,
    required this.onPicked,
  });

  final bool enabled;
  final Future<void> Function(Uint8List bytes) onPicked;

  Future<void> _pick(BuildContext context) async {
    final bytes = await SensorImagesView.pick(context);
    if (bytes != null) await onPicked(bytes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(sensorSupportedProvider)) return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: enabled ? () => _pick(context).ignore() : null,
      icon: const Icon(Icons.sensors),
      label: Text(AppLocalizations.of(context).sensorChoose),
    );
  }
}
