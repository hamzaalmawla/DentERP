import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/role_shell.dart';
import '../../shared/models/notifications.dart';
import '../notifications/view/notifications_badge.dart';
import '../notifications/view/notifications_tab.dart';
import '../notifications/viewmodel/notifications_view_model.dart';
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

/// The Student interface (design section 10): Home · Patients · Work cards ·
/// Notifications · Profile. Each feature replaces its tab's placeholder here and adds its
/// sub-routes under the tab's path.
abstract final class StudentRoutes {
  static const prefix = '/student/';
  static const home = '/student/home';
  static const patients = '/student/patients';
  static const workCards = '/student/work-cards';
  static const notifications = '/student/notifications';
  static const profile = '/student/profile';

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
        onOpenDiagnosis: (id) => context.go(diagnosis(id)),
        onOpenCase: (id) => context.go(caseDetail(id)),
        onOpenSchedule: () => context.push<void>(schedule).ignore(),
        onOpenNotification: (notification) =>
            _openNotification(context, notification),
        onOpenNotifications: () => context.go(notifications),
      ),
      routes: [
        GoRoute(path: 'schedule', builder: (_, _) => const ScheduleView()),
      ],
    ),
    RoleTab(
      path: patients,
      icon: Icons.people_outline,
      label: (l) => l.navPatients,
      builder: (_, _) => const MyPatientsView(),
      routes: [
        // Before the record's own `:id`.
        GoRoute(
          path: 'diagnoses/:id',
          redirect: (_, state) => _intOf(state, 'id') == null ? patients : null,
          builder: (_, state) => DiagnosisWizardView(
            target: DiagnosisTarget.ofDiagnosis(_intOf(state, 'id')!),
          ),
        ),
        ...PatientsRoutes.routes(
          myUserId: (ref) =>
              ref.watch(myProfileProvider.select((me) => me.value?.id)),
          onOpenDiagnosis: (context, patientId) =>
              _openDiagnosisOfPatient(context, patientId).ignore(),
          underRecord: [
            GoRoute(
              path: 'diagnosis',
              redirect: (_, state) =>
                  _intOf(state, 'id') == null ? patients : null,
              builder: (_, state) => DiagnosisWizardView(
                target: DiagnosisTarget.ofPatient(_intOf(state, 'id')!),
              ),
            ),
          ],
        ),
      ],
    ),
    WorkCardsRoutes.roleTab(
      onOpenCase: (context, cardId, caseId) =>
          _openCaseOfCard(context, cardId, caseId).ignore(),
      // Before the card's own `:cardId`.
      before: [
        GoRoute(
          path: 'cases/:caseId',
          redirect: (_, state) =>
              _intOf(state, 'caseId') == null ? workCards : null,
          builder: (_, state) => CaseView(caseId: _intOf(state, 'caseId')!),
        ),
      ],
    ),
    notificationsRoleTab(notifications).withIconWrapper(_badged),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];

  /// Pushes case [caseId] over card [cardId], then loads the card again once the student is
  /// back: a step sent from the case changes the card's status and progress.
  static Future<void> _openCaseOfCard(
    BuildContext context,
    int cardId,
    int caseId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(caseDetail(caseId));
    if (!context.mounted) return;
    container.invalidate(workCardDetailViewModelProvider(cardId));
  }

  /// Pushes the wizard over the record of patient [patientId], then loads the record again
  /// once the student is back: the answers can change its red alert banner (US-12).
  static Future<void> _openDiagnosisOfPatient(
    BuildContext context,
    int patientId,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(PatientsRoutes.diagnosis(patientId));
    if (!context.mounted) return;
    container.invalidate(patientRecordViewModelProvider(patientId));
  }

  static int? _intOf(GoRouterState state, String name) =>
      int.tryParse(state.pathParameters[name] ?? '');

  /// Opens what [notification] is about (or the Notifications tab when the app has no
  /// screen for it) and marks it as read, as the Notifications tab does.
  static void _openNotification(
    BuildContext context,
    AppNotification notification,
  ) => ProviderScope.containerOf(
    context,
    listen: false,
  ).read(notificationsViewModelProvider.notifier).open(notification).ignore();

  /// The Notifications tab icon with the unread count (US-24).
  static Widget _badged(Widget icon) => NotificationsBadge(child: icon);
}
