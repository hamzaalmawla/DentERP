import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../viewmodel/step_review_providers.dart';

/// The step's photos and X-rays, large enough to judge at a glance: one fills the width,
/// several stand in a row that scrolls. A tap opens one full screen.
class StepPhotoStrip extends StatelessWidget {
  const StepPhotoStrip({super.key, required this.mediaIds});

  final List<int> mediaIds;

  static const double height = 208;

  /// The part of the width each of several photos takes, so the next one is seen.
  static const double _share = .62;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth * (mediaIds.length == 1 ? 1 : _share);
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: mediaIds.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (_, i) => SizedBox(
            width: width,
            child: _Photo(mediaId: mediaIds[i], number: i + 1),
          ),
        );
      },
    ),
  );
}

class _Photo extends ConsumerWidget {
  const _Photo({required this.mediaId, required this.number});

  final int mediaId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(stepPhotoLinksProvider(mediaId));
    final scheme = Theme.of(context).colorScheme;
    final Widget content = switch (links) {
      // The small image shows at once, and the sharp one covers it when it is here.
      AsyncData(:final value) => Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            value.thumbnailUrl ?? value.url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
          ),
          if (value.thumbnailUrl != null)
            Image.network(
              value.url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
        ],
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          child: ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: content,
          ),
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
