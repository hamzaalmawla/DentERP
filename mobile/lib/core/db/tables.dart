import 'package:drift/drift.dart';

/// What an upload queue item carries (design section 10, build prompt P2.3).
enum UploadKind { photo, xray }

/// Where an upload queue item is in its life: waiting to be sent, being sent,
/// sent (the server gave a media id), or failed for good (for example a 4xx that a
/// retry cannot fix). Retries after a network error go back to [pending].
enum UploadState { pending, uploading, uploaded, failed }

/// The diagnosis form saved locally on every change (P2.4 item 4), synced to the
/// server draft when online.
@DataClassName('DiagnosisDraft')
class DiagnosisDrafts extends Table {
  @override
  String get tableName => 'diagnosis_drafts';

  IntColumn get id => integer().autoIncrement()();

  /// Whose draft it is: shown to and sent for this student only. Null for a draft from
  /// version 1 that names none; nobody sees it.
  IntColumn get studentId => integer().nullable()();

  /// Server id of the patient the diagnosis is for.
  IntColumn get patientId => integer()();

  /// Server id of the diagnosis once the server draft exists; null before the first sync.
  IntColumn get serverDiagnosisId => integer().nullable()();

  /// The whole wizard state as JSON.
  TextColumn get payload => text()();

  DateTimeColumn get updatedAt => dateTime()();

  /// True when [payload] matches what the server has.
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
}

/// Photos and X-rays waiting to be sent to POST /media/ (P2.3 item 2).
@DataClassName('UploadQueueItem')
class UploadQueue extends Table {
  @override
  String get tableName => 'upload_queue';

  IntColumn get id => integer().autoIncrement()();

  /// Who picked the image: it is shown to and sent as this user only. Null for a row from
  /// version 1, which had no user: it is never sent, shown, counted or deleted.
  IntColumn get userId => integer().nullable()();

  /// The image file of a version before 3, until it is moved to [UploadImages]; else empty.
  TextColumn get localPath => text()();

  TextColumn get kind => textEnum<UploadKind>()();

  IntColumn get patientId => integer()();

  /// What the upload belongs to (for example a diagnosis or a case step) as JSON.
  TextColumn get owner => text()();

  /// Sent as the Idempotency-Key header; the same key on every retry.
  TextColumn get idempotencyKey => text().unique()();

  TextColumn get state => textEnum<UploadState>().withDefault(Constant(UploadState.pending.name))();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// When the background sender may try again (back-off); null means now.
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  /// The media id the server gave; null until uploaded.
  IntColumn get serverMediaId => integer().nullable()();

  /// True once nobody needs the row any more: its record was submitted with the image, or
  /// the user took the image off. Logout deletes it. Until then it is unsent work, even
  /// when uploaded, because only this row knows the media id.
  BoolColumn get released => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
}

/// The compressed image of each [UploadQueue] row until it is uploaded, apart from the row so
/// that a list of uploads does not read the images.
@DataClassName('UploadImage')
class UploadImages extends Table {
  @override
  String get tableName => 'upload_images';

  /// The id of the [UploadQueue] row.
  IntColumn get uploadId => integer()();

  BlobColumn get bytes => blob()();

  @override
  Set<Column<Object>> get primaryKey => {uploadId};
}

/// GET /lookups/ responses, refreshed at most once a day or when the version changes.
@DataClassName('CachedLookup')
class CachedLookups extends Table {
  @override
  String get tableName => 'cached_lookups';

  TextColumn get key => text()();

  /// The server's ETag or version number; null when the server sent none.
  TextColumn get version => text().nullable()();

  TextColumn get payload => text()();

  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
