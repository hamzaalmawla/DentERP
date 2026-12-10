import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The app's [AppDatabase], closed when the provider is disposed.
///
/// Tests override it with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.native();
  ref.onDispose(db.close);
  return db;
});
