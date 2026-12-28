import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../viewmodel/step_review_providers.dart';

/// The step's photos and X-rays as a row of thumbnails; a tap opens one full screen.
class StepPhotoStrip extends StatelessWidget {
  const StepPhotoStrip({super.key, required this.mediaIds});

  final List<int> mediaIds;

  static const double size = 112;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: size,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: mediaIds.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
      itemBuilder: (_, i) =>
          _PhotoThumbnail(mediaId: mediaIds[i], number: i + 1),
    ),
  );
}

class _PhotoThumbnail extends ConsumerWidget {
  const _PhotoThumbnail({required this.mediaId, required this.number});

  final int mediaId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(stepPhotoLinksProvider(mediaId));
    final scheme = Theme.of(context).colorScheme;
    final Widget content = switch (links) {
      AsyncData(:final value) => Image.network(
        value.thumbnailUrl ?? value.url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
      ),
      AsyncError() => const Icon(Icons.broken_image_outlined),
      _ => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    };
    return Semantics(
      button: true,
      label: l10n.stepReviewPhotoLabel(number),
      child: InkWell(
        key: ValueKey('stepReview.photo.$mediaId'),
        onTap: switch (links) {
          AsyncData() => () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) =>
                  StepPhotoFullScreen(mediaId: mediaId, number: number),
            ),
          ),
          AsyncError() => () => ref.invalidate(stepPhotoLinksProvider(mediaId)),
          _ => null,
        },
        child: Container(
          width: StepPhotoStrip.size,
          height: StepPhotoStrip.size,
          color: scheme.surfaceContainerHighest,
          child: content,
        ),
      ),
    );
  }
}

/// One photo full screen on black, with pinch to zoom.
class StepPhotoFullScreen extends ConsumerWidget {
  const StepPhotoFullScreen({
    super.key,
    required this.mediaId,
    required this.number,
  });

  final int mediaId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(stepPhotoLinksProvider(mediaId));
    const broken = Center(
      child: Icon(Icons.broken_image_outlined, color: Colors.white, size: 64),
    );
    return Scaffold(
      key: const ValueKey('stepReview.photoFull'),
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const Border(),
        title: Text(l10n.stepReviewPhotoLabel(number)),
      ),
      body: switch (links) {
        AsyncData(:final value) => InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: Image.network(
              value.url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => broken,
            ),
          ),
        ),
        AsyncError() => broken,
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
