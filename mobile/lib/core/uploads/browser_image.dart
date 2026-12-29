import 'dart:async';
import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

// Already in pubspec.lock through Flutter's own plugins; T-45R33J6D30Y0T adds it with an ADR.
// ignore: depend_on_referenced_packages
import 'package:web/web.dart' as web;

import 'image_compressor.dart';

/// The browser's [ImageCompressor]: the same steps, on a canvas. Drawing leaves the photo's
/// metadata (location, device) behind and turns it upright.
Future<Uint8List> compressInBrowser(String url, {required int maxBytes}) async {
  final image = web.HTMLImageElement()..src = url;
  try {
    await image.decode().toDart;
  } on Object {
    throw ImageCompressionException(url);
  }
  final canvas = web.HTMLCanvasElement();
  try {
    for (final (maxSide, quality) in ImageCompressor.steps) {
      final shorter = min(image.naturalWidth, image.naturalHeight);
      final scale = min(1, maxSide / shorter);
      canvas
        ..width = (image.naturalWidth * scale).round()
        ..height = (image.naturalHeight * scale).round();
      final context = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
      if (context == null) break;
      context.drawImage(image, 0, 0, canvas.width, canvas.height);
      final blob = await _jpeg(canvas, quality / 100);
      if (blob != null && blob.size > 0 && blob.size <= maxBytes) {
        return (await blob.arrayBuffer().toDart).toDart.asUint8List();
      }
    }
  } finally {
    // Safari keeps the memory of a canvas until it is made small.
    canvas
      ..width = 0
      ..height = 0;
  }
  throw ImageCompressionException(url);
}

/// [compressInBrowser] for an image that has no address, as one from the X-ray sensor.
Future<Uint8List> compressBytesInBrowser(Uint8List bytes, {required int maxBytes}) async {
  final url = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS));
  try {
    return await compressInBrowser(url, maxBytes: maxBytes);
  } finally {
    web.URL.revokeObjectURL(url);
  }
}

Future<web.Blob?> _jpeg(web.HTMLCanvasElement canvas, double quality) {
  final done = Completer<web.Blob?>();
  // A tear-off of complete has a type that does not go to JavaScript.
  // ignore: unnecessary_lambdas
  canvas.toBlob(((web.Blob? blob) => done.complete(blob)).toJS, 'image/jpeg', quality.toJS);
  return done.future;
}
