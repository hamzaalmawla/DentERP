import 'dart:async';

import 'package:drift/drift.dart';

import '../api/api_client.dart';
import '../api/api_error.dart';
import '../db/app_database.dart';
import '../db/plain_images.dart' if (dart.library.js_interop) '../db/plain_images_browser.dart';
import '../vault/device_vault.dart' if (dart.library.js_interop) '../vault/browser_vault.dart';
import '../vault/local_cipher.dart';
import 'upload_queue.dart';

/// Sends the upload queue to POST /media/ while the app runs: at start, after each
/// [UploadQueueRepository.enqueue] ([wake]), when the connection comes back, and when a
/// back-off ends. Every try of an item sends the item's own Idempotency-Key, so a retry
/// after a lost answer stores nothing twice on the server.
///
/// Only the images of the user who is logged in are sent, each as that user and nobody else:
/// the user is read again before every image, and the request is bound to them. Everybody
/// else's wait until they log in again. A row that names no user is never sent.
///
/// An answer the server will give again (400, 404, 409, 413, 415: a bad file, a patient
/// out of scope, a reused key) marks the item failed; anything else (no connection, a
/// timeout, a 5xx) is tried again after a back-off. After a success the local copy is
/// deleted and the item keeps the media id.
class UploadSender {
  UploadSender({
    required AppDatabase database,
    required this._api,
    required this._userId,
    this._clock = DateTime.now,
    LocalCipher? cipher,
  }) : _db = database,
       _cipher = cipher ?? deviceCipher();

  final AppDatabase _db;
  final ApiClient _api;
  final LocalCipher _cipher;

  /// The user who is logged in now; null when that is not known.
  final Future<int?> Function() _userId;
  final DateTime Function() _clock;

  Future<void>? _running;
  bool _again = false;
  Timer? _timer;
  bool _disposed = false;

  /// The wait before try number [attempts] + 1: 10 s, 20 s, 40 s… at most 30 minutes.
  static Duration backoff(int attempts) {
    final seconds = 10 * (1 << (attempts - 1).clamp(0, 20));
    return Duration(seconds: seconds.clamp(10, 30 * 60));
  }

  /// At app start: an item left "uploading" by a closed app is pending again, then the
  /// queue is sent.
  Future<void> start() async {
    await (_db.update(_db.uploadQueue)..where((t) => t.state.equalsValue(UploadState.uploading)))
        .write(const UploadQueueCompanion(state: Value(UploadState.pending)));
    await wake();
  }

  /// Sends every item of the logged-in user that is due; with [now] (the connection came
  /// back, or they have just logged in) every waiting item is due, without waiting for its
  /// back-off. Calls while a run is going make it run once more.
  Future<void> wake({bool now = false}) async {
    if (_disposed) return;
    final me = now ? await _userId() : null;
    if (me != null) {
      await (_db.update(_db.uploadQueue)
            ..where((t) => t.state.equalsValue(UploadState.pending) & t.userId.equals(me)))
          .write(const UploadQueueCompanion(nextAttemptAt: Value(null)));
    }
    return _run();
  }

  Future<void> _run() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _drain();
  }

  Future<void> _drain() async {
    try {
      do {
        _again = false;
        await _sendDue();
        if (!_again) await _scheduleNext();
        // A wake up to here (another user logging in, say) runs once more.
      } while (_again && !_disposed);
    } finally {
      _running = null;
    }
  }

  Future<void> _sendDue() async {
    final me = await _userId();
    if (me == null) return;
    for (final item in await _due(me)) {
      if (_disposed) return;
      if (await _userId() != me) {
        // Another user now, whose own images may wait.
        _again = true;
        return;
      }
      await _send(item, me);
    }
  }

  Future<List<UploadQueueItem>> _due(int me) {
    final now = _clock();
    final query = _db.select(_db.uploadQueue)
      ..where(
        (t) =>
            t.userId.equals(me) &
            t.state.equalsValue(UploadState.pending) &
            (t.nextAttemptAt.isNull() | t.nextAttemptAt.isSmallerOrEqualValue(now)),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// The image of [item]; null when it is gone.
  Future<Uint8List?> _imageOf(UploadQueueItem item) async {
    final kept = await (_db.select(
      _db.uploadImages,
    )..where((t) => t.uploadId.equals(item.id))).getSingleOrNull();
    if (kept != null) {
      try {
        return await _cipher.open(kept.bytes, imagePlace(item.userId, item.idempotencyKey));
      } on Object {
        return null; // Its key is gone: nobody can read it.
      }
    }
    // A file of an earlier version that could not be moved into the database yet.
    try {
      return await readPlainImage(item.localPath);
    } on Exception {
      return null; // It cannot be read any more.
    }
  }

  Future<void> _send(UploadQueueItem item, int me) async {
    final attempts = item.attempts + 1;
    await _write(
      item.id,
      UploadQueueCompanion(state: const Value(UploadState.uploading), attempts: Value(attempts)),
    );
    try {
      final image = await _imageOf(item);
      if (image == null) {
        // The local copy is gone (storage cleared): nothing left to send.
        await _write(item.id, const UploadQueueCompanion(state: Value(UploadState.failed)));
        return;
      }
      final body = await _api.postFile(
        'media/',
        bytes: image,
        fileName: '${item.idempotencyKey}.jpg',
        onlyAsUser: me,
        fields: <String, Object?>{
          'kind': item.kind.name,
          // A fault photo has no patient: the field is left out (null fields are not sent).
          'patient_id': item.patientId == noPatientId ? null : item.patientId,
        },
        headers: <String, Object?>{'Idempotency-Key': item.idempotencyKey},
      );
      final mediaId = body is Map ? body['id'] : null;
      if (mediaId is! int) throw const ApiError(code: ApiError.unknown);
      await _write(
        item.id,
        UploadQueueCompanion(
          state: const Value(UploadState.uploaded),
          serverMediaId: Value(mediaId),
          nextAttemptAt: const Value(null),
        ),
      );
      await (_db.delete(_db.uploadImages)..where((t) => t.uploadId.equals(item.id))).go();
      try {
        await deletePlainImage(item.localPath);
      } on Exception {
        // The image is on the server; the file goes at the next start.
      }
    } on ApiError catch (error) {
      await _write(
        item.id,
        switch (error) {
          // The user logged out just before it left: it waits for them, as if never tried.
          ApiError(code: ApiError.cancelled) => UploadQueueCompanion(
            state: const Value(UploadState.pending),
            attempts: Value(item.attempts),
          ),
          _ when _isFinal(error) => const UploadQueueCompanion(state: Value(UploadState.failed)),
          _ => UploadQueueCompanion(
            state: const Value(UploadState.pending),
            nextAttemptAt: Value(_clock().add(backoff(attempts))),
          ),
        },
      );
    }
  }

  static bool _isFinal(ApiError error) =>
      const {400, 404, 409, 413, 415}.contains(error.statusCode);

  /// Wakes again when the logged-in user's earliest back-off ends.
  Future<void> _scheduleNext() async {
    _timer?.cancel();
    if (_disposed) return;
    final me = await _userId();
    if (me == null || _disposed) return;
    final next =
        await (_db.selectOnly(_db.uploadQueue)
              ..addColumns([_db.uploadQueue.nextAttemptAt.min()])
              ..where(
                _db.uploadQueue.state.equalsValue(UploadState.pending) &
                    _db.uploadQueue.userId.equals(me),
              ))
            .map((row) => row.read(_db.uploadQueue.nextAttemptAt.min()))
            .getSingleOrNull();
    if (next == null) return;
    final wait = next.difference(_clock());
    _timer = Timer(wait.isNegative ? Duration.zero : wait, wake);
  }

  Future<void> _write(int id, UploadQueueCompanion values) =>
      (_db.update(_db.uploadQueue)..where((t) => t.id.equals(id))).write(values);

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }
}
