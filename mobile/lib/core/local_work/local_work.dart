import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/tables.dart' show UploadState;

/// Something that keeps a user's work on the phone until the server has it: the upload
/// queue, the diagnosis drafts. A phone can be shared, so the login and logout ask each of
/// them what to keep and what to send (ST-15, NFR-10).
abstract class LocalWork {
  /// Whether something [userId] made is not submitted yet. It stays on the phone for them
  /// after a logout.
  Future<bool> hasUnsent(int userId);

  /// What [hasUnsent] counts, one by one, for the user to finish or delete (P2.2h), and what
  /// names no user, which it does not count. Another user's is never in it.
  Future<List<KeptWork>> kept(int userId);

  /// Deletes the copies nobody needs any more, whoever made them. What [hasUnsent] counts
  /// always stays.
  Future<void> deleteFinished();

  /// Goes on sending what waits for the user who has just logged in.
  Future<void> resume();
}

/// What a [KeptWork] is.
enum KeptKind { photo, xray, answers }

/// The record a [KeptWork] is for, which says where it can be finished.
enum KeptPlace { caseStep, diagnosis, round, repair, faultReport, other }

/// One thing kept on the phone until the server has it: an image, or the answers of a
/// diagnosis.
class KeptWork {
  const KeptWork({
    required this.key,
    required this.kind,
    required this.place,
    required this.since,
    required this.delete,
    this.state,
    this.canFinish = true,
    this.patientName,
    this.ticketId,
    this.preview,
    this.claim,
  });

  /// Different for each, also between the features.
  final String key;
  final KeptKind kind;
  final KeptPlace place;

  /// When it was picked or last changed.
  final DateTime since;

  /// How far an image is; null for answers.
  final UploadState? state;

  /// False when no screen can open it again: it can only be deleted.
  final bool canFinish;
  final String? patientName;

  /// The ticket of a repair.
  final int? ticketId;

  /// Takes it off the phone for good. The screen asks first.
  final Future<void> Function() delete;

  /// The picture, while the phone still has it; null for work that has none.
  final Future<Uint8List?> Function()? preview;

  /// Makes it the logged-in user's. Only for work that names no user (schema version 1).
  final Future<void> Function()? claim;

  bool get namesNoUser => claim != null;
}

/// Everything that keeps work on the phone. The app plugs its features in here
/// (`localWorkOverride` in `app.dart`), so the login does not know them.
final localWorkProvider = Provider<List<LocalWork>>((ref) => const []);
