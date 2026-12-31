import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';
import 'maintenance_round.dart';

const _ownerKind = 'maintenance_round';

/// The upload owner of the photo of the failed check [key]: it is there again on its chair when
/// a round closed before it was sent is opened again.
UploadOwner roundPhotoOwner(CheckKey key) =>
    UploadOwner(_ownerKind, key.chairId, part: key.itemId);

/// The failed check [photo] belongs to; null when it is not a photo of a round.
CheckKey? checkOfPhoto(UploadItem photo) => switch (photo.owner) {
  UploadOwner(kind: _ownerKind, :final id, :final part) => (
    chairId: id,
    itemId: part,
  ),
  _ => null,
};

/// The photos of a round's faults, through the app's upload queue: compressed, queued with
/// their own idempotency key and sent on a weak network (design section 10). A fault photo
/// belongs to no patient.
abstract class RoundPhotos {
  /// Opens the camera or the gallery and queues the photo for [key]; null when the user
  /// cancelled. Throws `CameraPermissionDeniedException` or `ImageCompressionException`.
  Future<UploadItem?> pick(MediaSource source, CheckKey key);

  /// The photos that are not on a sent round, of every chair ([checkOfPhoto]), again on every
  /// change of their upload state.
  Stream<List<UploadItem>> watch();

  /// Sends a failed photo again.
  Future<void> retry(int id);

  /// Drops a photo the technician no longer wants (an uploaded one stays in the queue until logout).
  Future<void> remove(int id);

  /// The record was submitted with the uploaded photos [mediaIds]: the phone need not keep
  /// them for the user any more.
  Future<void> release(List<int> mediaIds);
}

/// [RoundPhotos] on the upload queue (P2.3b).
class QueuedRoundPhotos implements RoundPhotos {
  const QueuedRoundPhotos({required this._service, required this._queue});

  final UploadService _service;
  final UploadQueueRepository _queue;

  @override
  Future<UploadItem?> pick(MediaSource source, CheckKey key) =>
      _service.pickAndQueue(
        source: source,
        kind: UploadKind.photo,
        patientId: noPatientId,
        owner: roundPhotoOwner(key),
      );

  @override
  Stream<List<UploadItem>> watch() => _queue.watchUnsent(_ownerKind);

  @override
  Future<void> retry(int id) => _service.retry(id);

  @override
  Future<void> remove(int id) => _queue.remove(id);

  @override
  Future<void> release(List<int> mediaIds) => _queue.release(mediaIds);
}
