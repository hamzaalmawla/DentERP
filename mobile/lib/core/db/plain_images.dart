import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Where versions before 3 of the database kept the waiting images as files. A browser never
/// had them (plain_images_browser.dart).
typedef PlainImageFolder = Directory;

/// The folder of the app on this phone.
Future<PlainImageFolder> Function()? get plainImageFolder =>
    () async => Directory('${(await getApplicationSupportDirectory()).path}/uploads');

/// The image at [path], or the one with the same name in [folder]: the rows hold the whole
/// path, and on iOS an update of the app can change the part before the folder.
Future<Uint8List?> readPlainImage(String path, [PlainImageFolder? folder]) async {
  if (path.isEmpty) return null;
  final file = File(path);
  if (file.existsSync()) return file.readAsBytes();
  if (folder == null) return null;
  final moved = File('${folder.path}/${file.uri.pathSegments.last}');
  return moved.existsSync() ? moved.readAsBytes() : null;
}

/// Deletes the file at [path], if there is one.
Future<void> deletePlainImage(String path) async {
  if (path.isEmpty) return;
  final file = File(path);
  if (file.existsSync()) await file.delete();
}

Future<void> deletePlainImages(PlainImageFolder folder) async {
  if (folder.existsSync()) await folder.delete(recursive: true);
}
