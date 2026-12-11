import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// The largest upload the server takes by default (system setting `photo_max_mb`).
const int defaultMaxUploadBytes = 2 * 1024 * 1024;

/// Writes [source] as a JPEG at [target], scaled down (never up) so its shorter side is
/// about [maxSide], at [quality] (1–100), without its metadata (location, device).
/// Returns the size written in bytes.
abstract class ImageEncoder {
  Future<int> encode({
    required String source,
    required String target,
    required int maxSide,
    required int quality,
  });
}

/// [ImageEncoder] on flutter_image_compress (runs on the device only).
class FlutterImageEncoder implements ImageEncoder {
  const FlutterImageEncoder();

  @override
  Future<int> encode({
    required String source,
    required String target,
    required int maxSide,
    required int quality,
  }) async {
    final file = await FlutterImageCompress.compressAndGetFile(
      source,
      target,
      minWidth: maxSide,
      minHeight: maxSide,
      quality: quality,
      keepExif: false,
    );
    if (file == null) throw ImageCompressionException(source);
    return file.length();
  }
}

/// The image could not be read, or not made small enough.
class ImageCompressionException implements Exception {
  const ImageCompressionException(this.source);

  final String source;

  @override
  String toString() => 'ImageCompressionException($source)';
}

/// Makes a photo or X-ray small enough to upload: tries a sharper JPEG first and steps
/// down in size and quality until the file is at most [maxBytes].
class ImageCompressor {
  const ImageCompressor({required this._encoder, this.maxBytes = defaultMaxUploadBytes});

  final ImageEncoder _encoder;
  final int maxBytes;

  /// The (side, quality) steps, sharpest first. 2560 px keeps a tooth photo or an X-ray
  /// readable when zoomed; the last step is small enough for any phone photo.
  static const steps = <(int, int)>[
    (2560, 85),
    (2560, 75),
    (2048, 75),
    (2048, 65),
    (1600, 65),
    (1280, 60),
    (1024, 55),
  ];

  /// Writes the compressed copy of [source] at [target] and returns its size. Throws
  /// [ImageCompressionException] when even the smallest step is over [maxBytes].
  Future<int> compress({required String source, required String target}) async {
    for (final (maxSide, quality) in steps) {
      final size = await _encoder.encode(
        source: source,
        target: target,
        maxSide: maxSide,
        quality: quality,
      );
      if (size <= maxBytes) return size;
    }
    final leftover = File(target);
    if (leftover.existsSync()) leftover.deleteSync();
    throw ImageCompressionException(source);
  }
}
