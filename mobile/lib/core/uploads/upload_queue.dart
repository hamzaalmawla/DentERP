import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../db/app_database.dart';
import 'browser_image_stub.dart' if (dart.library.js_interop) 'browser_image.dart';
import 'image_compressor.dart';
import 'image_temp_folders.dart';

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
  });

  factory UploadItem.fromRow(UploadQueueItem row) => UploadItem(
    id: row.id,
    kind: row.kind,
    patientId: row.patientId,
    state: row.state,
    attempts: row.attempts,
    mediaId: row.serverMediaId,
  );

  final int id;
  final UploadKind kind;
  final int patientId;
  final UploadState state;
  final int attempts;

  /// The server's media id, to send with the diagnosis or step; null until uploaded.
  final int? mediaId;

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
/// compressed into the (encrypted) database and queued with its own idempotency key. [UploadSender]
/// sends the queue.
///
/// Every image belongs to the user who picked it. The images of anybody else, and those of
/// schema version 1 that name no user, are neither shown nor changed here.
class UploadQueueRepository {
  UploadQueueRepository({
    required AppDatabase database,
    required this._userId,
    required this._compressor,
    this._clock = DateTime.now,
    String Function()? newKey,
    ImageTempFolders? folders,
  }) : _db = database,
       _folders = folders ?? ImageTempFolders(),
       _newKey = newKey ?? randomIdempotencyKey;

  final AppDatabase _db;

  /// The user who is logged in now; null when that is not known.
  final Future<int?> Function() _userId;
  final ImageCompressor _compressor;
  final DateTime Function() _clock;
  final String Function() _newKey;
  final ImageTempFolders _folders;

  /// The user who is logged in now, to give to [enqueue]; null when that is not known.
  Future<int?> currentUser() => _userId();

  /// Compresses the image at [sourcePath] into the database and queues it as picked by
  /// [userId], for [patientId] ([noPatientId] for a fault photo) and [owner]. Throws
  /// [ImageCompressionException] when the image cannot be made small enough; nothing is
  /// queued then.
  Future<UploadItem> enqueue({
    required int userId,
    required String sourcePath,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final image = kIsWeb
        ? await compressInBrowser(sourcePath, maxBytes: _compressor.maxBytes)
        : await _compressed(sourcePath);
    return _add(userId: userId, image: image, kind: kind, patientId: patientId, owner: owner);
  }

  Future<UploadItem> _add({
    required int userId,
    required Uint8List image,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    final key = _newKey();
    final id = await _db.transaction(() async {
      final id = await _db
          .into(_db.uploadQueue)
          .insert(
            UploadQueueCompanion.insert(
              userId: Value(userId),
              localPath: '',
              kind: kind,
              patientId: patientId,
              owner: owner.key,
              idempotencyKey: key,
              createdAt: _clock(),
            ),
          );
      await _db
          .into(_db.uploadImages)
          .insert(UploadImagesCompanion.insert(uploadId: Value(id), bytes: image));
      return id;
    });
    return UploadItem.fromRow(
      await (_db.select(_db.uploadQueue)..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  /// The encoder writes files only: the copy is in the app's cache until it is read.
  Future<Uint8List> _compressed(String source) => _folders.use((folder) async {
    final target = File('${folder.path}/image.jpg');
    await _compressor.compress(source: source, target: target.path);
    return target.readAsBytes();
  });

  /// [enqueue] for an image that is not a file, as one from the X-ray sensor. It is on the
  /// phone as a file only while it is compressed.
  Future<UploadItem> enqueueBytes({
    required int userId,
    required Uint8List bytes,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    if (kIsWeb) {
      final image = await compressBytesInBrowser(bytes, maxBytes: _compressor.maxBytes);
      return _add(userId: userId, image: image, kind: kind, patientId: patientId, owner: owner);
    }
    return _folders.use((folder) async {
      final source = File('${folder.path}/source');
      await source.writeAsBytes(bytes, flush: true);
      return enqueue(
        userId: userId,
        sourcePath: source.path,
        kind: kind,
        patientId: patientId,
        owner: owner,
      );
    });
  }

  /// The logged-in user's items of [owner] in the order they were picked, again on every
  /// change. The user is read each time, so a list still open after a change of user turns
  /// empty instead of showing the images of the one before.
  Stream<List<UploadItem>> watchOwner(UploadOwner owner) {
    final query = _db.select(_db.uploadQueue)
      ..where((t) => t.owner.equals(owner.key))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().asyncMap((rows) async {
      final me = await _userId();
      return [
        for (final row in rows)
          if (me != null && row.userId == me) UploadItem.fromRow(row),
      ];
    });
  }

  /// Puts a failed item back in the queue (the user tapped retry). It keeps its key.
  Future<void> retry(int id) async {
    if (await _mine(id) == null) return;
    await (_db.update(_db.uploadQueue)..where((t) => t.id.equals(id))).write(
      const UploadQueueCompanion(state: Value(UploadState.pending), nextAttemptAt: Value(null)),
    );
  }

  /// Removes a picked image the user no longer wants. An uploaded
  /// item stays until the logout, as its media id may already be on a record.
  Future<void> remove(int id) async {
    final row = await _mine(id);
    if (row == null) return;
    if (row.state == UploadState.uploaded) {
      await (_db.update(_db.uploadQueue)..where((t) => t.id.equals(id))).write(
        const UploadQueueCompanion(released: Value(true)),
      );
      return;
    }
    await _delete(row);
  }

  /// Nobody needs the uploaded images [mediaIds] any more: their record was submitted with
  /// them, or the user took them off it. Until this is called they are unsent work, which
  /// logout keeps. The ids are the server's, so the user makes no difference: the answer to
  /// a submission can arrive after a logout.
  Future<void> release(Iterable<int> mediaIds) async {
    if (mediaIds.isEmpty) return;
    await (_db.update(_db.uploadQueue)..where((t) => t.serverMediaId.isIn(mediaIds))).write(
      const UploadQueueCompanion(released: Value(true)),
    );
  }

  /// Whether [userId] has an image here that is not submitted yet: waiting, refused by the
  /// server, or uploaded with its record still open.
  Future<bool> hasUnsent(int userId) async {
    final unsent = _db.select(_db.uploadQueue)
      ..where((t) => t.userId.equals(userId) & t.released.equals(false))
      ..limit(1);
    return (await unsent.get()).isNotEmpty;
  }

  /// Deletes the released images, whoever picked them.
  Future<void> deleteReleased() async {
    final rows = await (_db.select(
      _db.uploadQueue,
    )..where((t) => t.released.equals(true) & t.userId.isNotNull())).get();
    for (final row in rows) {
      await _delete(row);
    }
  }

  Future<void> _delete(UploadQueueItem row) async {
    await _db.transaction(() async {
      await (_db.delete(_db.uploadImages)..where((t) => t.uploadId.equals(row.id))).go();
      await (_db.delete(_db.uploadQueue)..where((t) => t.id.equals(row.id))).go();
    });
    if (row.localPath.isEmpty) return;
    final file = File(row.localPath);
    if (file.existsSync()) await file.delete();
  }

  /// Item [id] when it is the logged-in user's.
  Future<UploadQueueItem?> _mine(int id) async {
    final me = await _userId();
    if (me == null) return null;
    return (_db.select(
      _db.uploadQueue,
    )..where((t) => t.id.equals(id) & t.userId.equals(me))).getSingleOrNull();
  }
}

/// 128 random bits as 32 hex characters (the server takes up to 100).
String randomIdempotencyKey() {
  final random = Random.secure();
  return List<String>.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
