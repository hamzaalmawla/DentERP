import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

import 'database_key.dart';
import 'local_data_problem.dart';

/// The database of the web app (P2.11c), in the browser's storage and opened by the drift
/// worker in `web/`. It is not encrypted yet: T-D71A9AC81HQ76 decides what may stay in a
/// browser, and the web app is not given to users before that.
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
