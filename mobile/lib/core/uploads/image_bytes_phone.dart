import 'dart:io';
import 'dart:typed_data';

import 'image_bytes.dart';
import 'image_compressor.dart';
import 'image_temp_folders.dart';

ImageBytes deviceImageBytes(ImageCompressor compressor, ImageTempFolders folders) =>
    PhoneImageBytes(compressor, folders);

/// [ImageBytes] of a phone. The encoder works on files only: each is in the app's cache until
/// it is read.
class PhoneImageBytes implements ImageBytes {
  const PhoneImageBytes(this._compressor, this._folders);

  final ImageCompressor _compressor;
  final ImageTempFolders _folders;

  @override
  Future<Uint8List> compress(String source) => _folders.use((folder) async {
    final target = File('${folder.path}/image.jpg');
    await _compressor.compress(source: source, target: target.path);
    return target.readAsBytes();
  });

  @override
  Future<Uint8List> compressBytes(Uint8List bytes) => _folders.use((folder) async {
    final source = File('${folder.path}/source');
    await source.writeAsBytes(bytes, flush: true);
    return compress(source.path);
  });

  /// A full phone fails when the image is written, and says so there.
  @override
  Future<bool> hasRoomFor(int size) async => true;
}
