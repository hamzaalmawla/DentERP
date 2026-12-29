import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../vault/device_vault.dart' if (dart.library.js_interop) '../vault/browser_vault.dart';
import '../vault/storage_state.dart';
import 'app_database.dart';
import 'database_key.dart';
import 'local_data_problem.dart';

export 'local_data_problem.dart';

/// The app's [AppDatabase], closed when the provider is disposed.
///
/// Tests override it with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice(
    keys: DatabaseKeyStore(),
    onProblem: (problem) {
      if (ref.mounted) ref.read(localDataProblemProvider.notifier).report(problem);
    },
  );
  ref.onDispose(db.close);
  return db;
});

/// What this device knows about its storage; tests override it.
final storageStateProvider = Provider<StorageState>((ref) => deviceStorageState());

/// Why the work kept on this phone is not there, for the message in SpuDentalApp; null when it
/// is, or once the user has read the message.
final localDataProblemProvider = NotifierProvider<LocalDataProblemNotifier, LocalDataProblem?>(
  LocalDataProblemNotifier.new,
);

class LocalDataProblemNotifier extends Notifier<LocalDataProblem?> {
  @override
  LocalDataProblem? build() => null;

  void report(LocalDataProblem problem) => state = problem;

  /// After a login: asks the browser to keep the storage, and says once that empty storage has
  /// no unsent work. Another message that is still open says more, so it stays.
  Future<void> checkAfterLogin() async {
    final storage = ref.read(storageStateProvider);
    await storage.askToKeep();
    if (await storage.takeFirstLogin() && ref.mounted) state ??= LocalDataProblem.empty;
  }

  void dismiss() => state = null;
}
