import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';

/// The photos of a round's faults, through the app's upload queue: compressed, queued with
/// their own idempotency key and sent on a weak network (design section 10). A fault photo
/// belongs to no patient.
abstract class RoundPhotos {
  /// Opens the camera or the gallery and queues the photo for [owner]; null when the user
  /// cancelled. Throws `CameraPermissionDeniedException` or `ImageCompressionException`.
  Future<UploadItem?> pick(MediaSource source, UploadOwner owner);

  /// The photos of [owner], again on every change of their upload state.
  Stream<List<UploadItem>> watch(UploadOwner owner);

  /// Sends a failed photo again.
  Future<void> retry(int id);

  /// Drops a photo the technician no longer wants (an uploaded one stays in the queue).
  Future<void> remove(int id);
}

/// [RoundPhotos] on the upload queue (P2.3b).
class QueuedRoundPhotos implements RoundPhotos {
  const QueuedRoundPhotos({required this._service, required this._queue});

  final UploadService _service;
  final UploadQueueRepository _queue;

  @override
  Future<UploadItem?> pick(MediaSource source, UploadOwner owner) =>
      _service.pickAndQueue(
        source: source,
        kind: UploadKind.photo,
        patientId: noPatientId,
        owner: owner,
      );

  @override
  Stream<List<UploadItem>> watch(UploadOwner owner) => _queue.watchOwner(owner);

  @override
  Future<void> retry(int id) => _service.retry(id);

  @override
  Future<void> remove(int id) => _queue.remove(id);
}
