import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'image_bytes.dart';
import 'image_compressor.dart';
import 'image_temp_folders_browser.dart';

ImageBytes deviceImageBytes(ImageCompressor compressor, ImageTempFolders folders) =>
    BrowserImageBytes(compressor.maxBytes);

/// [ImageBytes] of a browser: the steps of [ImageCompressor] on a canvas. The canvas turns the
/// photo upright and leaves its metadata (location, device) behind.
class BrowserImageBytes implements ImageBytes {
  const BrowserImageBytes(this._maxBytes);

  final int _maxBytes;

  /// Room for the database's own work beside the image.
  static const _spare = 5 * 1024 * 1024;

  @override
  Future<Uint8List> compress(String source) async {
    final canvas = _document.createElement('canvas') as _Canvas;
    try {
      final image = _Image()..src = source;
      try {
        await image.decode().toDart;
      } on Object {
        throw ImageCompressionException(source);
      }
      for (final (maxSide, quality) in ImageCompressor.steps) {
        final (width, height) = canvasSize(image.naturalWidth, image.naturalHeight, maxSide);
        canvas
          ..width = width
          ..height = height;
        // Null when the browser has no memory for a canvas this large: try a smaller one.
        final context = canvas.getContext('2d');
        if (context == null) continue;
        context
          // A JPEG has no transparency; without this a transparent PNG turns black.
          ..fillStyle = '#ffffff'
          ..fillRect(0, 0, width, height)
          ..drawImage(image, 0, 0, width, height);
        final blob = await _jpeg(canvas, quality / 100);
        if (blob != null && blob.size > 0 && blob.size <= _maxBytes) {
          return (await blob.arrayBuffer().toDart).toDart.asUint8List();
        }
      }
      throw ImageCompressionException(source);
    } finally {
      // Safari keeps the memory of a canvas until it is made small.
      canvas
        ..width = 0
        ..height = 0;
      // The browser keeps the picked photo in memory until its address is given back.
      if (source.startsWith('blob:')) _Url.revokeObjectURL(source);
    }
  }

  @override
  Future<Uint8List> compressBytes(Uint8List bytes) =>
      compress(_Url.createObjectURL(_Blob([bytes.toJS].toJS)));

  @override
  Future<bool> hasRoomFor(int size) async {
    final storage = _navigator.storage;
    if (storage == null) return true;
    try {
      // Asks the browser not to clear the storage by itself. It may refuse.
      await storage.persist().toDart;
      final estimate = await storage.estimate().toDart;
      final quota = estimate.quota;
      if (quota == null) return true;
      return quota.toDartDouble - (estimate.usage?.toDartDouble ?? 0) >= size + _spare;
    } on Object {
      return true; // It does not say; writing the image will.
    }
  }

  static Future<_Blob?> _jpeg(_Canvas canvas, double quality) {
    final done = Completer<_Blob?>();
    // A tear-off of complete has a type that cannot go to JavaScript.
    // ignore: unnecessary_lambdas
    canvas.toBlob(((_Blob? blob) => done.complete(blob)).toJS, 'image/jpeg', quality);
    return done.future;
  }
}

// The few parts of the browser used above.

@JS('document')
external _Document get _document;

@JS('navigator')
external _Navigator get _navigator;

extension type _Document(JSObject _) implements JSObject {
  external JSObject createElement(String name);
}

@JS('Image')
extension type _Image._(JSObject _) implements JSObject {
  external factory _Image();
  external set src(String value);
  external int get naturalWidth;
  external int get naturalHeight;
  external JSPromise<JSAny?> decode();
}

extension type _Canvas(JSObject _) implements JSObject {
  external set width(int value);
  external set height(int value);
  external _Context? getContext(String kind);
  external void toBlob(JSFunction callback, String type, double quality);
}

extension type _Context(JSObject _) implements JSObject {
  external set fillStyle(String value);
  external void fillRect(int x, int y, int width, int height);
  external void drawImage(_Image image, int x, int y, int width, int height);
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSUint8Array> parts);
  external int get size;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

@JS('URL')
extension type _Url._(JSObject _) implements JSObject {
  external static String createObjectURL(_Blob blob);
  external static void revokeObjectURL(String url);
}

extension type _Navigator(JSObject _) implements JSObject {
  external _Storage? get storage;
}

extension type _Storage(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> persist();
  external JSPromise<_Estimate> estimate();
}

extension type _Estimate(JSObject _) implements JSObject {
  external JSNumber? get quota;
  external JSNumber? get usage;
}
