import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';

/// The upload owner of a fault report's photo. A report has no record before it is sent, so
/// every one has the same: the photo of a report closed unfinished comes back with the next.
const faultPhotosOwner = UploadOwner('fault_report', 0);

/// The photos of a fault report, through the app's upload queue: compressed, queued with
/// their own idempotency key and sent on a weak network (design section 10). A fault photo
/// belongs to no patient.
abstract class FaultPhotos {
  /// Opens the camera or the gallery and queues the photo for [owner]; null when the user
  /// cancelled. Throws `CameraPermissionDeniedException` or `ImageCompressionException`.
  Future<UploadItem?> pick(MediaSource source, UploadOwner owner);

  /// The photos of [owner] that are not on a sent report, again on every change of their upload
  /// state.
  Stream<List<UploadItem>> watch(UploadOwner owner);

  /// Sends a failed photo again.
  Future<void> retry(int id);

  /// Drops a photo the user no longer wants (an uploaded one stays in the queue until logout).
  Future<void> remove(int id);

  /// The record was submitted with the uploaded photos [mediaIds]: the phone need not keep
  /// them for the user any more.
  Future<void> release(List<int> mediaIds);
}

/// [FaultPhotos] on the upload queue (P2.3b).
class QueuedFaultPhotos implements FaultPhotos {
  const QueuedFaultPhotos({required this._service, required this._queue});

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
  Stream<List<UploadItem>> watch(UploadOwner owner) => _queue
      .watchUnsent(owner.kind)
      .map((items) => [...items.where((item) => item.owner == owner)]);

  @override
  Future<void> retry(int id) => _service.retry(id);

  @override
  Future<void> remove(int id) => _queue.remove(id);

  @override
  Future<void> release(List<int> mediaIds) => _queue.release(mediaIds);
}
