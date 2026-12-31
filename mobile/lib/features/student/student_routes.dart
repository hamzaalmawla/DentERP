import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/role_shell.dart';
import '../notifications/view/notifications_view.dart';
import '../profile/view/profile_view.dart';
import '../profile/viewmodel/profile_providers.dart';
import 'cases/view/case_view.dart';
import 'diagnosis/view/diagnosis_wizard_view.dart';
import 'diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'home/view/student_home_view.dart';
import 'patients/patients_routes.dart';
import 'patients/view/my_patients_view.dart';
import 'patients/viewmodel/patient_record_view_model.dart';
import 'schedule/view/schedule_view.dart';
import 'workcards/view/work_cards_routes.dart';
import 'workcards/viewmodel/work_card_detail_view_model.dart';

/// The Student interface (design section 10): Today · My patients · Work card. The
/// notifications and the account open from the header of Today. Each feature adds its
/// sub-routes under its tab's path.
abstract final class StudentRoutes {
  static const prefix = '/student/';
  static const home = '/student/home';
  static const patients = '/student/patients';
  static const workCards = '/student/work-cards';
  static const notifications = '$home/notifications';
  static const profile = '$home/profile';

  /// My schedule, from the Home (ST-12).
  static const schedule = '$home/schedule';

  /// The wizard of diagnosis [id] (ST-05), under the Patients tab. The one of a patient,
  /// under their record, is [PatientsRoutes.diagnosis].
  static String diagnosis(int id) => '$patients/diagnoses/$id';

  /// The Case screen of case [id] (ST-08), under the Work cards tab.
  static String caseDetail(int id) => '$workCards/cases/$id';

  static final tabs = <RoleTab>[
    RoleTab(
      path: home,
      icon: Icons.home_outlined,
      label: (l) => l.navHome,
      builder: (context, _) => StudentHomeView(
        onOpenDiagnosis: (id) => context.go('$home/diagnoses/$id'),
        onOpenCase: (id) => context.go('$home/cases/$id'),
        onOpenSchedule: () => context.push<void>(schedule).ignore(),
        onOpenNotifications: () => context.go(notifications),
        onOpenProfile: () => context.go(profile),
      ),
      routes: [
        GoRoute(path: 'schedule', builder: (_, _) => const ScheduleView()),
        GoRoute(path: 'notifications', builder: (_, _) => const NotificationsView()),
        GoRoute(path: 'profile', builder: (_, _) => const ProfileView()),
        // The same screens as under the other tabs, so back returns to Today.
        _diagnosisRoute(orElse: home),
        _caseRoute(orElse: home),
      ],
    ),
    RoleTab(
      path: patients,
      icon: Icons.people_outline,
      label: (l) => l.navPatients,
      builder: (_, _) => const MyPatientsView(),
      routes: [
        // Before the record's own `:id`.
        _diagnosisRoute(orElse: patients),
        ...PatientsRoutes.routes(
          myUserId: (ref) => ref.watch(myProfileProvider.select((me) => me.value?.id)),
          onOpenDiagnosis: (context, patientId) =>
              _openDiagnosisOfPatient(context, patientId).ignore(),
          onOpenCase: (context, patientId, caseId) =>
              context.go('${PatientsRoutes.record(patientId)}/cases/$caseId'),
          underRecord: [
            GoRoute(
              path: 'diagnosis',
              redirect: (_, state) => _intOf(state, 'id') == null ? patients : null,
              builder: (_, state) =>
                  DiagnosisWizardView(target: DiagnosisTarget.ofPatient(_intOf(state, 'id')!)),
            ),
            _caseRoute(orElse: patients),
          ],
        ),
      ],
    ),
    WorkCardsRoutes.roleTab(
      onOpenCase: (context, cardId, caseId) => _openCaseOfCard(context, cardId, caseId).ignore(),
      // Before the card's own `:cardId`.
      before: [_caseRoute(orElse: workCards)],
    ),
  ];

  /// The wizard of one diagnosis; an id that is not a number goes to [orElse].
  static GoRoute _diagnosisRoute({required String orElse}) => GoRoute(
    path: 'diagnoses/:id',
    redirect: (_, state) => _intOf(state, 'id') == null ? orElse : null,
    builder: (_, state) =>
        DiagnosisWizardView(target: DiagnosisTarget.ofDiagnosis(_intOf(state, 'id')!)),
  );

  /// The Case screen; an id that is not a number goes to [orElse].
  static GoRoute _caseRoute({required String orElse}) => GoRoute(
    path: 'cases/:caseId',
    redirect: (_, state) => _intOf(state, 'caseId') == null ? orElse : null,
    builder: (_, state) => CaseView(caseId: _intOf(state, 'caseId')!),
  );

  /// Pushes case [caseId] over card [cardId], then loads the card again once the student is
  /// back: a step sent from the case changes the card's status and progress.
  static Future<void> _openCaseOfCard(BuildContext context, int cardId, int caseId) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(caseDetail(caseId));
    if (!context.mounted) return;
    container.invalidate(workCardDetailViewModelProvider(cardId));
  }

  /// Pushes the wizard over the record of patient [patientId], then loads the record again
  /// once the student is back: the answers can change its red alert banner (US-12).
  static Future<void> _openDiagnosisOfPatient(BuildContext context, int patientId) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(PatientsRoutes.diagnosis(patientId));
    if (!context.mounted) return;
    container.invalidate(patientRecordViewModelProvider(patientId));
  }

  static int? _intOf(GoRouterState state, String name) =>
      int.tryParse(state.pathParameters[name] ?? '');
}
