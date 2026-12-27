import 'package:material_ui/material_ui.dart';

/// A sensor image from its signed link. It is held in memory only, and Flutter's image cache
/// lets go of it with the widget, so a patient's X-ray is not kept after the chair is freed.
///
/// Every answer of the server has new links to the same images. The first one is kept while it
/// shows the image; a new one is used only when loading failed, as after the link expired.
class SensorPicture extends StatefulWidget {
  const SensorPicture({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
  });

  final String url;
  final BoxFit fit;

  @override
  State<SensorPicture> createState() => _SensorPictureState();
}

class _SensorPictureState extends State<SensorPicture> {
  late NetworkImage _image = NetworkImage(widget.url);
  bool _failed = false;

  @override
  void didUpdateWidget(SensorPicture old) {
    super.didUpdateWidget(old);
    if (!_failed || widget.url == _image.url) return;
    _image.evict().ignore();
    _image = NetworkImage(widget.url);
    _failed = false;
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
    frameBuilder: (_, child, frame, _) => frame == null
        ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
        : child,
    errorBuilder: (_, _, _) {
      _failed = true;
      return const Center(child: Icon(Icons.broken_image_outlined));
    },
  );
}
