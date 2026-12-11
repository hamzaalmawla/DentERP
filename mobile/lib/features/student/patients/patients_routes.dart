import 'package:go_router/go_router.dart';

import '../student_routes.dart';
import 'view/patient_record_view.dart';

/// The routes under the student's Patients tab. `StudentRoutes.tabs` adds [routes] to the
/// Patients tab and uses `MyPatientsView` as its screen.
abstract final class PatientsRoutes {
  /// The record of patient [id]: `/student/patients/<id>`.
  static String record(int id) => '${StudentRoutes.patients}/$id';

  static final routes = <RouteBase>[
    GoRoute(
      path: ':id',
      builder: (_, state) =>
          PatientRecordView(patientId: int.tryParse(state.pathParameters['id']!) ?? 0),
    ),
  ];
}
