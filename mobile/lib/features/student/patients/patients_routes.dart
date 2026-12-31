import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../student_routes.dart';
import 'view/patient_record_view.dart';

/// The routes under the student's Patients tab. `StudentRoutes.tabs` adds [routes] to the
/// Patients tab and uses `MyPatientsView` as its screen.
abstract final class PatientsRoutes {
  /// The record of patient [id]: `/student/patients/<id>`.
  static String record(int id) => '${StudentRoutes.patients}/$id';

  /// The diagnosis wizard of patient [id], under their record.
  static String diagnosis(int id) => '${record(id)}/diagnosis';

  /// The record's route. The diagnosis and the profile are other features, so the student
  /// routes give what opens the diagnosis ([onOpenDiagnosis]) and a case
  /// ([onOpenCase]), who I am ([myUserId], null
  /// while it is not known) and the routes [underRecord].
  static List<RouteBase> routes({
    required int? Function(WidgetRef ref) myUserId,
    required void Function(BuildContext context, int patientId) onOpenDiagnosis,
    void Function(BuildContext context, int patientId, int caseId)? onOpenCase,
    List<RouteBase> underRecord = const [],
  }) => [
    GoRoute(
      path: ':id',
      builder: (_, state) {
        final id = int.tryParse(state.pathParameters['id']!) ?? 0;
        return Consumer(
          builder: (context, ref, _) => PatientRecordView(
            patientId: id,
            myUserId: myUserId(ref),
            onOpenDiagnosis: () => onOpenDiagnosis(context, id),
            onOpenCase: onOpenCase == null ? null : (caseId) => onOpenCase(context, id, caseId),
          ),
        );
      },
      routes: underRecord,
    ),
  ];
}
