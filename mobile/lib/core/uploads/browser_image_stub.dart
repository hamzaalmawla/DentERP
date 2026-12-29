import 'dart:typed_data';

/// Only a browser has these; a phone compresses files (ImageCompressor).
Future<Uint8List> compressInBrowser(String url, {required int maxBytes}) =>
    throw UnsupportedError('Only in a browser.');

Future<Uint8List> compressBytesInBrowser(Uint8List bytes, {required int maxBytes}) =>
    throw UnsupportedError('Only in a browser.');
