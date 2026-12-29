import 'dart:typed_data';

/// How this device gives the bytes of a picked image, small enough to upload: through files on
/// a phone (image_bytes_phone.dart), on a canvas in a browser (image_bytes_browser.dart).
/// From there on the queue is the same everywhere.
abstract interface class ImageBytes {
  /// The compressed image at [source], as the picker names it. Throws
  /// `ImageCompressionException` when it cannot be read or made small enough.
  Future<Uint8List> compress(String source);

  /// [compress] for an image the app has as bytes, as one from the X-ray sensor.
  Future<Uint8List> compressBytes(Uint8List bytes);

  /// Whether the storage of the device can still take [size] bytes; true when it does not say.
  Future<bool> hasRoomFor(int size);
}

/// The image could not be kept until it is sent: the storage is full or refused. Nothing was
/// queued.
class ImageNotKeptException implements Exception {
  const ImageNotKeptException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'ImageNotKeptException(${cause.runtimeType})';
}
