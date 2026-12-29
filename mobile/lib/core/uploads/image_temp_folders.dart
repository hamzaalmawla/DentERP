import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;

/// The temporary folders where an image is a readable file while it is compressed (the
/// encoder works on files only). Each is deleted right after; [deleteLeftovers] deletes
/// those of an app that was killed before it could.
///
/// A folder's name carries the run of the app that made it, so a clean-up never takes one
/// that is in use, whenever the two overlap.
class ImageTempFolders {
  /// [root] and [run] are the phone's temporary folder and this run of the app.
  ImageTempFolders({Directory? root, String? run, Future<void> Function(Directory)? delete})
    : _root = root ?? (kIsWeb ? Directory('') : Directory.systemTemp),
      _run = run ?? _thisRun,
      // On a computer (the tests) other running processes use the same temporary folder.
      _isOurs = root != null || (!kIsWeb && (Platform.isAndroid || Platform.isIOS)),
      _delete = delete ?? ((folder) => folder.delete(recursive: true));

  static const _prefix = 'spu_upload_';
  static final _thisRun = List.generate(
    4,
    (_) => Random.secure().nextInt(1 << 16).toRadixString(16).padLeft(4, '0'),
  ).join();

  /// The folders of the version before: `image_` and the six characters the system adds.
  static final _oldName = RegExp(r'^image_[A-Za-z0-9]{6}$');
  static const _oldFiles = {'source', 'image.jpg'};

  final Directory _root;
  final String _run;
  final bool _isOurs;
  final Future<void> Function(Directory) _delete;

  Future<Directory> create() => _root.createTemp('$_prefix${_run}_');

  /// Runs [action] with a folder of its own, which is deleted after it.
  Future<T> use<T>(Future<T> Function(Directory folder) action) async {
    final folder = await create();
    try {
      return await action(folder);
    } finally {
      await _tryDelete(folder);
    }
  }

  /// At app start: deletes the folders that earlier runs left. It never throws for a folder
  /// it cannot read or delete; the next start tries again.
  Future<void> deleteLeftovers() async {
    if (!_isOurs) return;
    try {
      await for (final entry in _root.list(followLinks: false)) {
        if (entry is Directory && await _isLeftover(entry)) await _tryDelete(entry);
      }
    } on FileSystemException {
      // The temporary folder cannot be read now.
    }
  }

  Future<bool> _isLeftover(Directory folder) async {
    final name = _nameOf(folder);
    if (name.startsWith(_prefix)) return !name.startsWith('$_prefix${_run}_');
    if (!_oldName.hasMatch(name)) return false;
    try {
      final files = await folder.list(followLinks: false).toList();
      return files.isNotEmpty &&
          files.every((file) => file is File && _oldFiles.contains(_nameOf(file)));
    } on FileSystemException {
      return false;
    }
  }

  Future<void> _tryDelete(Directory folder) async {
    try {
      await _delete(folder);
    } on FileSystemException {
      // Still in the temporary folder: the next start deletes it.
    }
  }

  static String _nameOf(FileSystemEntity entry) =>
      entry.path.split(Platform.pathSeparator).last.split('/').last;
}
