import 'dart:typed_data';

import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';

/// The X-rays of a diagnosis, through the app's upload queue: compressed, queued with
/// their own idempotency key and sent on a weak network (design section 10).
abstract class DiagnosisXrays {
  /// Opens the camera or the gallery and queues the X-ray of patient [patientId] for
  /// diagnosis [diagnosisId]; null when the student cancelled. Throws
  /// `CameraPermissionDeniedException` or `ImageCompressionException`.
  Future<UploadItem?> pick(
    MediaSource source, {
    required int diagnosisId,
    required int patientId,
  });

  /// Queues an image of the X-ray sensor (ST-16). Null when nobody is logged in. Throws
  /// `ImageCompressionException`.
  Future<UploadItem?> attach(
    Uint8List bytes, {
    required int diagnosisId,
    required int patientId,
  });

  /// The queued X-rays of the diagnosis, again on every change of their upload state.
  Stream<List<UploadItem>> watch(int diagnosisId);

  /// Sends a failed X-ray again.
  Future<void> retry(int id);

  /// Drops an X-ray that has not uploaded.
  Future<void> remove(int id);

  /// The diagnosis was submitted with the uploaded X-rays [mediaIds], or the student took
  /// them off: the phone need not keep them for the student any more.
  Future<void> release(List<int> mediaIds);
}

/// [DiagnosisXrays] on the upload queue (P2.3b).
class QueuedDiagnosisXrays implements DiagnosisXrays {
  const QueuedDiagnosisXrays({required this._service, required this._queue});

  final UploadService _service;
  final UploadQueueRepository _queue;

  /// The queue's owner of a diagnosis' X-rays.
  static UploadOwner owner(int diagnosisId) =>
      UploadOwner('diagnosis', diagnosisId);

  @override
  Future<UploadItem?> pick(
    MediaSource source, {
    required int diagnosisId,
    required int patientId,
  }) => _service.pickAndQueue(
    source: source,
    kind: UploadKind.xray,
    patientId: patientId,
    owner: owner(diagnosisId),
  );

  @override
  Future<UploadItem?> attach(
    Uint8List bytes, {
    required int diagnosisId,
    required int patientId,
  }) => _service.queueBytes(
    bytes: bytes,
    kind: UploadKind.xray,
    patientId: patientId,
    owner: owner(diagnosisId),
  );

  @override
  Stream<List<UploadItem>> watch(int diagnosisId) =>
      _queue.watchOwner(owner(diagnosisId));

  @override
  Future<void> retry(int id) => _service.retry(id);

  @override
  Future<void> remove(int id) => _queue.remove(id);

  @override
  Future<void> release(List<int> mediaIds) => _queue.release(mediaIds);
}
