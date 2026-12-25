import 'dart:typed_data';

import '../../../../core/db/tables.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_service.dart';

/// The photos and X-rays of a step, through the app's upload queue (ST-11): compressed,
/// queued with their own idempotency key and sent again when the network returns. They
/// belong to the step, so they are still there when its screen, or the app, is reopened.
abstract class StepPhotos {
  /// Opens the camera or the gallery and queues the image for step [stepId]; null when the
  /// user cancelled. Throws `CameraPermissionDeniedException` or
  /// `ImageCompressionException`.
  Future<UploadItem?> pick({
    required int stepId,
    required int patientId,
    required UploadKind kind,
    required MediaSource source,
  });

  /// Queues an image of the X-ray sensor for step [stepId] (ST-16). Null when nobody is
  /// logged in. Throws `ImageCompressionException`.
  Future<UploadItem?> attachXray(
    Uint8List bytes, {
    required int stepId,
    required int patientId,
  });

  /// The images queued for step [stepId], again on every change of their upload state.
  Stream<List<UploadItem>> watch(int stepId);

  /// Sends a failed image again.
  Future<void> retry(int id);

  /// Drops an image not uploaded yet (an uploaded one stays in the queue until logout).
  Future<void> remove(int id);

  /// The step was submitted with the uploaded images [mediaIds]: the phone need not keep
  /// them for the user any more.
  Future<void> release(List<int> mediaIds);
}

/// [StepPhotos] on the upload queue (P2.3b).
class QueuedStepPhotos implements StepPhotos {
  const QueuedStepPhotos({required this._service, required this._queue});

  final UploadService _service;
  final UploadQueueRepository _queue;

  static UploadOwner _owner(int stepId) => UploadOwner('step', stepId);

  @override
  Future<UploadItem?> pick({
    required int stepId,
    required int patientId,
    required UploadKind kind,
    required MediaSource source,
  }) => _service.pickAndQueue(
    source: source,
    kind: kind,
    patientId: patientId,
    owner: _owner(stepId),
  );

  @override
  Future<UploadItem?> attachXray(
    Uint8List bytes, {
    required int stepId,
    required int patientId,
  }) => _service.queueBytes(
    bytes: bytes,
    kind: UploadKind.xray,
    patientId: patientId,
    owner: _owner(stepId),
  );

  @override
  Stream<List<UploadItem>> watch(int stepId) =>
      _queue.watchOwner(_owner(stepId));

  @override
  Future<void> retry(int id) => _service.retry(id);

  @override
  Future<void> remove(int id) => _queue.remove(id);

  @override
  Future<void> release(List<int> mediaIds) => _queue.release(mediaIds);
}
