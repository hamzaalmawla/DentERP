import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'image_compressor.dart';

/// The `patientId` of an image that belongs to no patient: a chair fault photo (SV-13,
/// MT-03). [UploadSender] leaves `patient_id` out of POST /media/ for it.
const int noPatientId = 0;

/// What an upload belongs to, for example `UploadOwner('step', 12)`: the screen of that
/// record lists its uploads and sends their media ids with it.
class UploadOwner {
  const UploadOwner(this.kind, this.id);

  final String kind;
  final int id;

  /// The stored form, in the `owner` column.
  String get key => jsonEncode(<String, Object?>{'kind': kind, 'id': id});

  @override
  bool operator ==(Object other) => other is UploadOwner && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'UploadOwner($kind, $id)';
}

/// One upload as screens see it. A screen shows "waiting to upload" while
/// [isWaiting], and sends a step for approval only when every item [isUploaded].
class UploadItem {
  const UploadItem({
    required this.id,
    required this.kind,
    required this.patientId,
    required this.state,
    required this.attempts,
    required this.mediaId,
    required this.localPath,
  });

  factory UploadItem.fromRow(UploadQueueItem row) => UploadItem(
    id: row.id,
    kind: row.kind,
    patientId: row.patientId,
    state: row.state,
    attempts: row.attempts,
    mediaId: row.serverMediaId,
    localPath: row.localPath,
  );

  final int id;
  final UploadKind kind;
  final int patientId;
  final UploadState state;
  final int attempts;

  /// The server's media id, to send with the diagnosis or step; null until uploaded.
  final int? mediaId;

  /// The compressed copy on the phone, for a preview; deleted once uploaded.
  final String localPath;

  bool get isWaiting => state == UploadState.pending || state == UploadState.uploading;
  bool get isUploaded => state == UploadState.uploaded;
  bool get isFailed => state == UploadState.failed;

  @override
  bool operator ==(Object other) =>
      other is UploadItem &&
      other.id == id &&
      other.state == state &&
      other.attempts == attempts &&
      other.mediaId == mediaId;

  @override
  int get hashCode => Object.hash(id, state, attempts, mediaId);
}

/// The upload queue on the `upload_queue` drift table: each picked photo or X-ray is
/// compressed into app storage and queued with its own idempotency key. [UploadSender]
/// sends the queue.
class UploadQueueRepository {
  UploadQueueRepository({
    required AppDatabase database,
    required this._compressor,
    required this._storageDirectory,
    this._clock = DateTime.now,
    String Function()? newKey,
  }) : _db = database,
       _newKey = newKey ?? randomIdempotencyKey;

  final AppDatabase _db;
  final ImageCompressor _compressor;
  final Future<Directory> Function() _storageDirectory;
  final DateTime Function() _clock;
  final String Function() _newKey;

  /// Compresses the image at [sourcePath] into app storage and queues it for
  /// [patientId] ([noPatientId] for a fault photo) and [owner]. Throws
  /// [ImageCompressionException] when the image cannot be made small enough; nothing is
  /// queued then.
  Future<UploadItem> enqueue({
    required String sourcePath,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final key = _newKey();
    final folder = Directory('${(await _storageDirectory()).path}/uploads');
    await folder.create(recursive: true);
    final target = '${folder.path}/$key.jpg';
    await _compressor.compress(source: sourcePath, target: target);

    final id = await _db
        .into(_db.uploadQueue)
        .insert(
          UploadQueueCompanion.insert(
            localPath: target,
            kind: kind,
            patientId: patientId,
            owner: owner.key,
            idempotencyKey: key,
            createdAt: _clock(),
          ),
        );
    return UploadItem.fromRow(await _row(id));
  }

  /// The items of [owner] in the order they were picked, again on every change.
  Stream<List<UploadItem>> watchOwner(UploadOwner owner) {
    final query = _db.select(_db.uploadQueue)
      ..where((t) => t.owner.equals(owner.key))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().map((rows) => rows.map(UploadItem.fromRow).toList(growable: false));
  }

  /// One item, again on every change.
  Stream<UploadItem> watchItem(int id) => (_db.select(
    _db.uploadQueue,
  )..where((t) => t.id.equals(id))).watchSingle().map(UploadItem.fromRow);

  /// Puts a failed item back in the queue (the user tapped retry). It keeps its key.
  Future<void> retry(int id) => (_db.update(_db.uploadQueue)..where((t) => t.id.equals(id))).write(
    const UploadQueueCompanion(state: Value(UploadState.pending), nextAttemptAt: Value(null)),
  );

  /// Removes a picked image the user no longer wants, with its local file. An uploaded
  /// item stays: its media id may already be on a record.
  Future<void> remove(int id) async {
    final row = await _row(id);
    if (row.state == UploadState.uploaded) return;
    await (_db.delete(_db.uploadQueue)..where((t) => t.id.equals(id))).go();
    final file = File(row.localPath);
    if (file.existsSync()) await file.delete();
  }

  Future<UploadQueueItem> _row(int id) =>
      (_db.select(_db.uploadQueue)..where((t) => t.id.equals(id))).getSingle();
}

/// 128 random bits as 32 hex characters (the server takes up to 100).
String randomIdempotencyKey() {
  final random = Random.secure();
  return List<String>.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
