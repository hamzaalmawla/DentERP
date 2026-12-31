import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';

/// An encoder whose output size follows a phone photo: [fullSize] bytes at side 2560 and
/// quality 100, shrinking with the square of the side and with quality. It writes a real
/// file of that size, except over 4 MB, where it writes a small stand-in (the size returned
/// is still the full one) to keep the tests fast.
class FakeEncoder implements ImageEncoder {
  FakeEncoder(this.fullSize);

  final int fullSize;
  final List<(int, int)> calls = [];

  @override
  Future<int> encode({
    required String source,
    required String target,
    required int maxSide,
    required int quality,
  }) async {
    if (!File(source).existsSync()) throw ImageCompressionException(source);
    calls.add((maxSide, quality));
    final scale = (maxSide / 2560) * (maxSide / 2560) * (quality / 100);
    final size = (fullSize * scale).round();
    await File(target).writeAsBytes(List<int>.filled(size > 4 << 20 ? 16 : size, 1));
    return size;
  }
}

/// A picker that returns [path] (null: the user cancelled).
class FakePicker implements MediaPicker {
  FakePicker(this.path);

  String? path;
  final List<MediaSource> sources = [];

  /// The copies the app said it is done with.
  final List<String> deleted = [];

  @override
  Future<void> deleteCopy(String path) async {
    deleted.add(path);
    await onDelete?.call();
  }

  /// What the test checks while the app deletes the copy.
  Future<void> Function()? onDelete;

  /// What happens while the picker is open.
  Future<void> Function()? onPick;

  @override
  Future<String?> pick(MediaSource source) async {
    sources.add(source);
    await onPick?.call();
    return path;
  }
}

/// A real picture of one pixel (PNG).
final Uint8List tinyImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// A photo as the picker leaves it, in [folder].
File pickedPhoto(Directory folder, [String name = 'IMG_0001.jpg']) =>
    File('${folder.path}/$name')..writeAsBytesSync(List<int>.filled(4096, 3));

/// The image of upload [id] in [db]; null once it is gone.
Future<Uint8List?> imageIn(AppDatabase db, int id) async => (await (db.select(
  db.uploadImages,
)..where((t) => t.uploadId.equals(id))).getSingleOrNull())?.bytes;
