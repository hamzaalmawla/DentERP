import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';

/// The photos of a repair, through the app's upload queue: compressed, queued with their
/// own idempotency key and sent on a weak network (design section 10). A repair photo
/// belongs to no patient.
abstract class TicketPhotos {
  /// Opens the camera or the gallery and queues the photo for [owner]; null when the user
  /// cancelled. Throws `CameraPermissionDeniedException` or `ImageCompressionException`.
  Future<UploadItem?> pick(MediaSource source, UploadOwner owner);

  /// The photos of [owner] that are not on a sent repair, again on every change of their upload
  /// state.
  Stream<List<UploadItem>> watch(UploadOwner owner);

  /// Sends a failed photo again.
  Future<void> retry(int id);

  /// Drops a photo the technician no longer wants (an uploaded one stays in the queue until logout).
  Future<void> remove(int id);

  /// The record was submitted with the uploaded photos [mediaIds]: the phone need not keep
  /// them for the user any more.
  Future<void> release(List<int> mediaIds);
}

/// The upload owner of the repair photos of ticket [ticketId]: they are there again when a
/// ticket closed before it was resolved is opened again.
UploadOwner repairPhotosOwner(int ticketId) =>
    UploadOwner('maintenance_repair', ticketId);

/// [TicketPhotos] on the upload queue (P2.3b).
class QueuedTicketPhotos implements TicketPhotos {
  const QueuedTicketPhotos({required this._service, required this._queue});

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
