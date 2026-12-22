import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something that keeps a user's work on the phone until the server has it: the upload
/// queue, the diagnosis drafts. A phone can be shared, so the login and logout ask each of
/// them what to keep and what to send (ST-15, NFR-10).
abstract class LocalWork {
  /// Whether something [userId] made is not submitted yet. It stays on the phone for them
  /// after a logout.
  Future<bool> hasUnsent(int userId);

  /// Deletes the copies nobody needs any more, whoever made them. What [hasUnsent] counts
  /// always stays.
  Future<void> deleteFinished();

  /// Goes on sending what waits for the user who has just logged in.
  Future<void> resume();
}

/// Everything that keeps work on the phone. The app plugs its features in here
/// (`localWorkOverride` in `app.dart`), so the login does not know them.
final localWorkProvider = Provider<List<LocalWork>>((ref) => const []);
