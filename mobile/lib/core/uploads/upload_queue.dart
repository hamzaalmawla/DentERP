import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/plain_images.dart' if (dart.library.js_interop) '../db/plain_images_browser.dart';
import '../vault/device_vault.dart' if (dart.library.js_interop) '../vault/browser_vault.dart';
import '../vault/local_cipher.dart';
import 'image_bytes.dart';
import 'image_bytes_phone.dart' if (dart.library.js_interop) 'image_bytes_browser.dart';
import 'image_compressor.dart';
import 'image_temp_folders.dart' if (dart.library.js_interop) 'image_temp_folders_browser.dart';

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
    required ImageCompressor compressor,
    this._clock = DateTime.now,
    String Function()? newKey,
    ImageTempFolders? folders,
    ImageBytes? images,
    LocalCipher? cipher,
  }) : _db = database,
       _cipher = cipher ?? deviceCipher(),
       _images = images ?? deviceImageBytes(compressor, folders ?? ImageTempFolders()),
       _newKey = newKey ?? randomIdempotencyKey;

  final AppDatabase _db;

  /// The user who is logged in now; null when that is not known.
  final Future<int?> Function() _userId;
  final ImageBytes _images;
  final LocalCipher _cipher;
  final DateTime Function() _clock;
  final String Function() _newKey;

  /// The user who is logged in now, to give to [enqueue]; null when that is not known.
  Future<int?> currentUser() => _userId();

  /// Compresses the image at [sourcePath] into the database and queues it as picked by
  /// [userId], for [patientId] ([noPatientId] for a fault photo) and [owner]. Throws
  /// [ImageCompressionException] when the image cannot be made small enough, and
  /// [ImageNotKeptException] when the storage is full; nothing is queued then.
  Future<UploadItem> enqueue({
    required int userId,
    required String sourcePath,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async => _add(
    userId: userId,
    image: await _images.compress(sourcePath),
    kind: kind,
    patientId: patientId,
    owner: owner,
  );

  Future<UploadItem> _add({
    required int userId,
    required Uint8List image,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async {
    if (!await _images.hasRoomFor(image.length)) throw const ImageNotKeptException();
    try {
      return await _insert(userId, image, kind, patientId, owner);
    } on Object catch (error) {
      throw ImageNotKeptException(error);
    }
  }

  Future<UploadItem> _insert(
    int userId,
    Uint8List image,
    UploadKind kind,
    int patientId,
    UploadOwner owner,
  ) async {
    final key = _newKey();
    final sealed = await _cipher.seal(image, imagePlace(userId, key));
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
          .insert(UploadImagesCompanion.insert(uploadId: Value(id), bytes: sealed));
      return id;
    });
    return UploadItem.fromRow(
      await (_db.select(_db.uploadQueue)..where((t) => t.id.equals(id))).getSingle(),
    );
  }

  /// [enqueue] for an image that is not a file, as one from the X-ray sensor.
  Future<UploadItem> enqueueBytes({
    required int userId,
    required Uint8List bytes,
    required UploadKind kind,
    required int patientId,
    required UploadOwner owner,
  }) async => _add(
    userId: userId,
    image: await _images.compressBytes(bytes),
    kind: kind,
    patientId: patientId,
    owner: owner,
  );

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
    await deletePlainImage(row.localPath);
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

/// Where the image of a row belongs, for [LocalCipher]: its user and its own key.
String imagePlace(int? userId, String idempotencyKey) => 'upload_images/$userId/$idempotencyKey';

/// 128 random bits as 32 hex characters (the server takes up to 100).
String randomIdempotencyKey() {
  final random = Random.secure();
  return List<String>.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
