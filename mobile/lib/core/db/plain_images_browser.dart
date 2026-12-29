import 'dart:typed_data';

/// A browser never had the image files of plain_images.dart.
typedef PlainImageFolder = Object;

Future<PlainImageFolder> Function()? get plainImageFolder => null;

Future<Uint8List?> readPlainImage(String path, [PlainImageFolder? folder]) async => null;

Future<void> deletePlainImage(String path) async {}

Future<void> deletePlainImages(PlainImageFolder folder) async {}
