import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../api/api_client.dart';
import '../api/api_error.dart';
import '../db/app_database.dart';
import 'upload_queue.dart';

/// Sends the upload queue to POST /media/ while the app runs: at start, after each
/// [UploadQueueRepository.enqueue] ([wake]), when the connection comes back, and when a
/// back-off ends. Every try of an item sends the item's own Idempotency-Key, so a retry
/// after a lost answer stores nothing twice on the server.
///
/// An answer the server will give again (400, 404, 409, 413, 415: a bad file, a patient
/// out of scope, a reused key) marks the item failed; anything else (no connection, a
/// timeout, a 5xx) is tried again after a back-off. After a success the local copy is
/// deleted and the item keeps the media id.
class UploadSender {
  UploadSender({required AppDatabase database, required this._api, this._clock = DateTime.now})
    : _db = database;

  final AppDatabase _db;
  final ApiClient _api;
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

  /// Sends every item that is due; with [now] (the connection came back) every waiting
  /// item is due, without waiting for its back-off. Calls while a run is going make it run
  /// once more.
  Future<void> wake({bool now = false}) async {
    if (_disposed) return;
    if (now) {
      await (_db.update(_db.uploadQueue)..where((t) => t.state.equalsValue(UploadState.pending)))
          .write(const UploadQueueCompanion(nextAttemptAt: Value(null)));
    }
    return _run();
  }

  Future<void> _run() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final run = _drain().whenComplete(() => _running = null);
    _running = run;
    return run;
  }

  Future<void> _drain() async {
    do {
      _again = false;
      for (final item in await _due()) {
        if (_disposed) return;
        await _send(item);
      }
    } while (_again && !_disposed);
    await _scheduleNext();
  }

  Future<List<UploadQueueItem>> _due() {
    final now = _clock();
    final query = _db.select(_db.uploadQueue)
      ..where(
        (t) =>
            t.state.equalsValue(UploadState.pending) &
            (t.nextAttemptAt.isNull() | t.nextAttemptAt.isSmallerOrEqualValue(now)),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  Future<void> _send(UploadQueueItem item) async {
    final attempts = item.attempts + 1;
    await _write(
      item.id,
      UploadQueueCompanion(state: const Value(UploadState.uploading), attempts: Value(attempts)),
    );
    try {
      final body = await _api.postFile(
        'media/',
        filePath: item.localPath,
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
      final file = File(item.localPath);
      if (file.existsSync()) await file.delete();
    } on ApiError catch (error) {
      await _write(
        item.id,
        _isFinal(error)
            ? const UploadQueueCompanion(state: Value(UploadState.failed))
            : UploadQueueCompanion(
                state: const Value(UploadState.pending),
                nextAttemptAt: Value(_clock().add(backoff(attempts))),
              ),
      );
    } on FileSystemException {
      // The local copy is gone (storage cleared): nothing left to send.
      await _write(item.id, const UploadQueueCompanion(state: Value(UploadState.failed)));
    }
  }

  static bool _isFinal(ApiError error) =>
      const {400, 404, 409, 413, 415}.contains(error.statusCode);

  /// Wakes again when the earliest back-off ends.
  Future<void> _scheduleNext() async {
    _timer?.cancel();
    if (_disposed) return;
    final next =
        await (_db.selectOnly(_db.uploadQueue)
              ..addColumns([_db.uploadQueue.nextAttemptAt.min()])
              ..where(_db.uploadQueue.state.equalsValue(UploadState.pending)))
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
