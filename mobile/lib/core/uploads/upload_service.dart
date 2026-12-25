import 'dart:typed_data';

import '../db/tables.dart';
import 'media_picker.dart';
import 'upload_queue.dart';
import 'upload_sender.dart';

/// What a ViewModel calls to attach a photo or X-ray: pick it, queue it, and wake the
/// sender. The ViewModel then watches [UploadQueueRepository.watchOwner] (through
/// `uploadsForOwnerProvider`) for "waiting to upload".
class UploadService {
  const UploadService({required this._picker, required this._queue, required this._sender});

  final MediaPicker _picker;
  final UploadQueueRepository _queue;
  final UploadSender _sender;

  /// The queued item, or null when the user cancelled the picker or is not logged in any
  /// more. It belongs to the user who opened the picker, whoever is logged in when it
  /// closes. Throws
  /// [CameraPermissionDeniedException] or `ImageCompressionException`.
  Future<UploadItem?> pickAndQueue({
    required MediaSource source,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final userId = await _queue.currentUser();
    if (userId == null) return null;
    final path = await _picker.pick(source);
    if (path == null) return null;
    final item = await _queue.enqueue(
      userId: userId,
      sourcePath: path,
      kind: kind,
      patientId: patientId,
      owner: owner,
    );
    _wake();
    return item;
  }

  /// Queues an image the app already has, as one from the X-ray sensor. Null when nobody is
  /// logged in. Throws `ImageCompressionException`.
  Future<UploadItem?> queueBytes({
    required Uint8List bytes,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final userId = await _queue.currentUser();
    if (userId == null) return null;
    final item = await _queue.enqueueBytes(
      userId: userId,
      bytes: bytes,
      kind: kind,
      patientId: patientId,
      owner: owner,
    );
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
