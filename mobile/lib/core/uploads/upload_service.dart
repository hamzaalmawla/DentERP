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

  /// The queued item, or null when the user cancelled the picker. Throws
  /// [CameraPermissionDeniedException] or `ImageCompressionException`.
  Future<UploadItem?> pickAndQueue({
    required MediaSource source,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final path = await _picker.pick(source);
    if (path == null) return null;
    final item = await _queue.enqueue(
      sourcePath: path,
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
