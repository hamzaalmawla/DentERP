import 'dart:typed_data';

import '../db/tables.dart';
import 'image_bytes.dart';
import 'media_picker.dart';
import 'upload_queue.dart';
import 'upload_sender.dart';

/// What a ViewModel calls to attach a photo or X-ray: pick it, queue it, and wake the
/// sender. The ViewModel then watches [UploadQueueRepository.watchOwner] (through
/// `uploadsForOwnerProvider`) for "waiting to upload".
class UploadService {
  const UploadService({
    required this._picker,
    required this._queue,
    required this._sender,
    this._onNotKept,
    this._openPickerFirst = false,
  });

  final MediaPicker _picker;
  final UploadQueueRepository _queue;
  final UploadSender _sender;

  /// Tells the user that an image was not kept because the storage is full: the message is the
  /// app's, above every screen, so no form has to know it.
  final void Function()? _onNotKept;

  /// In a browser: Safari opens the camera or the gallery only inside the tap itself, and says
  /// nothing when it does not. Reading who is logged in first would be too late.
  final bool _openPickerFirst;

  /// The queued item, or null when the user cancelled the picker, is not logged in any more,
  /// or the image could not be kept ([_onNotKept] was told). It belongs to the user who opened
  /// the picker, whoever is logged in when it closes. Throws [CameraPermissionDeniedException]
  /// or `ImageCompressionException`.
  Future<UploadItem?> pickAndQueue({
    required MediaSource source,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    // Nothing may be awaited before this with [_openPickerFirst].
    final opener = _queue.currentUser()..ignore();
    if (!_openPickerFirst && await opener == null) return null;
    final path = await _picker.pick(source);
    if (path == null) return null;
    try {
      final userId = await opener;
      if (userId == null) return null;
      return await _queued(
        () => _queue.enqueue(
          userId: userId,
          sourcePath: path,
          kind: kind,
          patientId: patientId,
          owner: owner,
        ),
      );
    } finally {
      // Queued or not, nothing in the app opens the picker's readable full-size copy again.
      await _picker.deleteCopy(path);
    }
  }

  /// Queues an image the app already has, as one from the X-ray sensor. Null when nobody is
  /// logged in or it could not be kept. Throws `ImageCompressionException`.
  Future<UploadItem?> queueBytes({
    required Uint8List bytes,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final userId = await _queue.currentUser();
    if (userId == null) return null;
    return _queued(
      () => _queue.enqueueBytes(
        userId: userId,
        bytes: bytes,
        kind: kind,
        patientId: patientId,
        owner: owner,
      ),
    );
  }

  Future<UploadItem?> _queued(Future<UploadItem> Function() add) async {
    final UploadItem item;
    try {
      item = await add();
    } on ImageNotKeptException {
      _onNotKept?.call();
      return null;
    }
    _wake();
    return item;
  }

  /// Puts a failed item back in the queue and sends it.
  Future<void> retry(int id) async {
    await _queue.retry(id);
    _wake();
  }

  void _wake() => _sender.wake().ignore();
}
