import '../../../../shared/models/patients.dart';

/// The patients with medical alerts first (ST-03, US-12), each group keeping the order the
/// server sent (newest first).
List<PatientRow> sortAlertsFirst(Iterable<PatientRow> rows) => [
  ...rows.where((row) => row.alerts.isNotEmpty),
  ...rows.where((row) => row.alerts.isEmpty),
];
