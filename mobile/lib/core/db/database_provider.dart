import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'database_key.dart';
import 'encrypted_database.dart';

export 'encrypted_database.dart' show LocalDataProblem;

/// The app's [AppDatabase], closed when the provider is disposed.
///
/// Tests override it with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.encrypted(
    keys: DatabaseKeyStore(),
    onProblem: (problem) {
      if (ref.mounted) ref.read(localDataProblemProvider.notifier).report(problem);
    },
  );
  ref.onDispose(db.close);
  return db;
});

/// Why the work kept on this phone is not there, for the message in SpuDentalApp; null when it
/// is, or once the user has read the message.
final localDataProblemProvider = NotifierProvider<LocalDataProblemNotifier, LocalDataProblem?>(
  LocalDataProblemNotifier.new,
);

class LocalDataProblemNotifier extends Notifier<LocalDataProblem?> {
  @override
  LocalDataProblem? build() => null;

  void report(LocalDataProblem problem) => state = problem;

  void dismiss() => state = null;
}
