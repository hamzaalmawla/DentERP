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
/// record lists its uploads and sends their media ids with it. It must name the same record
/// each time its screen opens, or the images of a form closed unfinished never come back.
class UploadOwner {
  const UploadOwner(this.kind, this.id, {this.part});

  /// The owner with the stored form [key]; null when it is not one.
  static UploadOwner? parse(String key) {
    try {
      return switch (jsonDecode(key)) {
        {'kind': final String kind, 'id': final int id, 'part': final int part} => UploadOwner(
          kind,
          id,
          part: part,
        ),
        {'kind': final String kind, 'id': final int id} => UploadOwner(kind, id),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }

  final String kind;
  final int id;

  /// The part of the record, as the checklist item of a chair in a round; null for all of it.
  final int? part;

  /// The stored form, in the `owner` column.
  String get key => jsonEncode(<String, Object?>{'kind': kind, 'id': id, 'part': ?part});

  @override
  bool operator ==(Object other) =>
      other is UploadOwner && other.kind == kind && other.id == id && other.part == part;

  @override
  int get hashCode => Object.hash(kind, id, part);

  @override
  String toString() => 'UploadOwner($kind, $id${part == null ? '' : ', $part'})';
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
    this.owner,
  });

  factory UploadItem.fromRow(UploadQueueItem row) => UploadItem(
    id: row.id,
    kind: row.kind,
    patientId: row.patientId,
    state: row.state,
    attempts: row.attempts,
    mediaId: row.serverMediaId,
    owner: UploadOwner.parse(row.owner),
  );

  final int id;
  final UploadKind kind;
  final int patientId;
  final UploadState state;
  final int attempts;

  /// The server's media id, to send with the diagnosis or step; null until uploaded.
  final int? mediaId;

  /// What it belongs to; null when that cannot be read.
  final UploadOwner? owner;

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

/// An image still on the phone, as [UploadQueueRepository.kept] lists it.
class KeptUpload {
  const KeptUpload({required this.item, required this.pickedAt, required this.hasUser});

  final UploadItem item;
  final DateTime pickedAt;

  /// False for an image of schema version 1: nobody knows who picked it.
  final bool hasUser;
}

/// The upload queue on the `upload_queue` drift table: each picked photo or X-ray is
/// compressed into the (encrypted) database and queued with its own idempotency key. [UploadSender]
/// sends the queue.
///
/// Every image belongs to the user who picked it. The images of anybody else, and those of
/// schema version 1 that name no user, are neither shown nor changed here. Only [kept] lists
/// the latter, and only [claim] and [drop] change them: the user asked for it.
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

  /// The logged-in user's images of every record of [kind] that are not submitted yet, in the
  /// order they were picked, again on every change: what a form closed unfinished gets back.
  /// One that was submitted or taken off is not in it.
  Stream<List<UploadItem>> watchUnsent(String kind) {
    final query = _db.select(_db.uploadQueue)
      ..where((t) => t.released.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().asyncMap((rows) async {
      final me = await _userId();
      return [
        for (final row in rows)
          if (me != null && row.userId == me)
            if (UploadItem.fromRow(row) case final item when item.owner?.kind == kind) item,
      ];
    });
  }

  /// Every image [hasUnsent] counts for [userId], and those that name no user, oldest first.
  Future<List<KeptUpload>> kept(int userId) async {
    final query = _db.select(_db.uploadQueue)
      ..where((t) => t.userId.isNull() | (t.userId.equals(userId) & t.released.equals(false)))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return [
      for (final row in await query.get())
        KeptUpload(
          item: UploadItem.fromRow(row),
          pickedAt: row.createdAt,
          hasUser: row.userId != null,
        ),
    ];
  }

  /// The compressed image of item [id], for its user only; null once it is uploaded, or when
  /// it cannot be read.
  Future<Uint8List?> imageOf(int id) async {
    final row = await _mine(id);
    return row == null ? null : readKeptImage(_db, _cipher, row);
  }

  /// Makes item [id], which names no user, the logged-in user's: they said it is theirs. It is
  /// then shown and sent as theirs. Only a phone has such images, where the database is
  /// encrypted as a whole, so the image itself need not be sealed again.
  Future<void> claim(int id) async {
    final me = await _userId();
    if (me == null) return;
    await (_db.update(_db.uploadQueue)..where((t) => t.id.equals(id) & t.userId.isNull())).write(
      UploadQueueCompanion(userId: Value(me), nextAttemptAt: const Value(null)),
    );
    await retry(id);
  }

  /// Deletes item [id] of the logged-in user, or one that names no user, after they were asked:
  /// also one that is uploaded, whose record will never be submitted with it.
  Future<void> drop(int id) async {
    final me = await _userId();
    if (me == null) return;
    final row = await (_db.select(
      _db.uploadQueue,
    )..where((t) => t.id.equals(id) & (t.userId.equals(me) | t.userId.isNull()))).getSingleOrNull();
    if (row != null) await _delete(row);
  }

  /// Puts a failed item back in the queue (the user tapped retry). It keeps its key.
  Future<void> retry(int id) async {
    final row = await _mine(id);
    if (row == null || row.state == UploadState.uploaded) return;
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

/// The image of [row]; null when it is gone or cannot be read.
Future<Uint8List?> readKeptImage(AppDatabase db, LocalCipher cipher, UploadQueueItem row) async {
  final kept = await (db.select(
    db.uploadImages,
  )..where((t) => t.uploadId.equals(row.id))).getSingleOrNull();
  if (kept != null) {
    try {
      return await cipher.open(kept.bytes, imagePlace(row.userId, row.idempotencyKey));
    } on Object {
      return null; // Its key is gone: nobody can read it.
    }
  }
  // A file of an earlier version that could not be moved into the database yet.
  try {
    return await readPlainImage(row.localPath);
  } on Exception {
    return null; // It cannot be read any more.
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
