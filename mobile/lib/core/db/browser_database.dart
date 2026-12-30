import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

import 'database_key.dart';
import 'local_data_problem.dart';

/// The database of the web app (P2.11c), in the browser's storage and opened by the drift
/// worker in `web/`. The file itself is not encrypted: what names a patient is, before it gets
/// here (`core/vault/`, ADR-7ZADWZVWJH4CF).
QueryExecutor openAppDatabase({
  required DatabaseKeyStore keys,
  required void Function(LocalDataProblem problem) onProblem,
}) => DatabaseConnection.delayed(
  Future(() async {
    try {
      final result = await WasmDatabase.open(
        databaseName: 'spu_dental',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.js'),
      );
      if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
        onProblem(LocalDataProblem.temporary);
      }
      return result.resolvedExecutor;
    } on Object {
      onProblem(LocalDataProblem.unavailable);
      rethrow;
    }
  }),
);
