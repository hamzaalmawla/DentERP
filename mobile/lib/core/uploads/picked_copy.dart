import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Deletes the copy of the picked image that the picker left at [path], which is readable and
/// full size. Only a file inside the app's own temporary folders ([roots]; the phone's when not
/// given) is deleted: anything else could be the gallery's original. It never throws, and what
/// it cannot delete the system clears with the cache.
Future<void> deletePickedCopy(String path, {List<Directory>? roots}) async {
  try {
    final copy = File(await File(path).resolveSymbolicLinks());
    for (final root in roots ?? await _temporaryFolders()) {
      if (!root.existsSync()) continue;
      final inside = await root.resolveSymbolicLinks();
      if (!copy.path.startsWith('$inside${Platform.pathSeparator}')) continue;
      await copy.delete();
      // Android's picker makes a folder for each image from the gallery.
      final folder = copy.parent;
      if (folder.path != inside && folder.listSync().isEmpty) await folder.delete();
      return;
    }
  } on Object {
    // It is gone already, or cannot be deleted now.
  }
}

/// Where the picker puts its copies: the cache on Android, the temporary folder on iOS.
Future<List<Directory>> _temporaryFolders() async => [
  await getTemporaryDirectory(),
  Directory.systemTemp,
];
