import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database_key.dart';
import 'local_data_problem.dart';

export 'local_data_problem.dart';

/// The database of the browser (PWA trial). NOT encrypted: for demo data only, until
/// T-D71A9AC81HQ76 decides what may stay in a browser.
QueryExecutor openEncryptedDatabase({
  required DatabaseKeyStore keys,
  required void Function(LocalDataProblem problem) onProblem,
}) => driftDatabase(
  name: 'spu_dental',
  web: DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
    onResult: (result) {
      // Shown by the trial page, to know what the iPhone's browser gives.
      // ignore: avoid_print
      print('Trial: database on ${result.chosenImplementation}, missing ${result.missingFeatures}');
    },
  ),
);
