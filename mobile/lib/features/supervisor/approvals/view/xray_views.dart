import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../viewmodel/diagnosis_review_view_model.dart';

/// The diagnosis's X-rays as a row of thumbnails; a tap opens one full screen.
class XrayStrip extends StatelessWidget {
  const XrayStrip({super.key, required this.mediaIds});

  final List<int> mediaIds;

  static const double size = 96;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: size,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: mediaIds.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
      itemBuilder: (_, i) =>
          _XrayThumbnail(mediaId: mediaIds[i], number: i + 1),
    ),
  );
}

class _XrayThumbnail extends ConsumerWidget {
  const _XrayThumbnail({required this.mediaId, required this.number});

  final int mediaId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(xrayLinksProvider(mediaId));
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
      label: l10n.approvalsXrayLabel(number),
      child: InkWell(
        key: ValueKey('review.xray.$mediaId'),
        onTap: switch (links) {
          AsyncData() => () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => XrayFullScreen(mediaId: mediaId, number: number),
            ),
          ),
          AsyncError() => () => ref.invalidate(xrayLinksProvider(mediaId)),
          _ => null,
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          child: Container(
            width: XrayStrip.size,
            height: XrayStrip.size,
            color: scheme.surfaceContainerHighest,
            child: content,
          ),
        ),
      ),
    );
  }
}

/// One X-ray full screen on black, with pinch to zoom.
class XrayFullScreen extends ConsumerWidget {
  const XrayFullScreen({
    super.key,
    required this.mediaId,
    required this.number,
  });

  final int mediaId;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(xrayLinksProvider(mediaId));
    return Scaffold(
      key: const ValueKey('review.xrayFull'),
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const Border(),
        title: Text(l10n.approvalsXrayLabel(number)),
      ),
      body: switch (links) {
        AsyncData(:final value) => InteractiveViewer(
          maxScale: 6,
          child: Center(
            child: Image.network(
              value.url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white,
                size: 64,
              ),
            ),
          ),
        ),
        AsyncError() => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Colors.white,
            size: 64,
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
