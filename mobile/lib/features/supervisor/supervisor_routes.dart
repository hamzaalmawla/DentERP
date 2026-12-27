import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/role_shell.dart';
import '../../shared/models/enums.dart';
import '../../shared/models/workcards.dart';
import '../notifications/view/notifications_badge.dart';
import '../notifications/view/notifications_tab.dart';
import '../profile/view/profile_view.dart';
import '../sensor/view/sensor_images_view.dart';
import 'approvals/view/approvals_queue_view.dart';
import 'approvals/view/diagnosis_review_view.dart';
import 'approvals/view/to_refer_view.dart';
import 'chairs_now/view/chairs_now_view.dart';
import 'clinic_today/view/clinic_today_view.dart';
import 'home/view/supervisor_home_view.dart';
import 'home/viewmodel/supervisor_home_view_model.dart';
import 'queue/view/diagnosis_queue_view.dart';
import 'referrals/model/referrals.dart';
import 'referrals/view/assign_referral_view.dart';
import 'referrals/view/create_referral_view.dart';
import 'referrals/view/referrals_view.dart';
import 'referrals/viewmodel/referral_list_view_model.dart';
import 'report_fault/view/report_fault_view.dart';
import 'step_review/view/cases_to_complete_view.dart';
import 'step_review/view/step_review_view.dart';
import 'transfer/view/patient_transfer_view.dart';
import 'transfer/view/transfer_patients_view.dart';

/// The Supervisor interface (design section 10): Approvals · Referrals · Clinic today ·
/// Notifications · Profile. Each feature replaces its tab's placeholder here and adds its
/// sub-routes under the tab's path.
abstract final class SupervisorRoutes {
  static const prefix = '/supervisor/';
  static const home = approvals;
  static const approvals = '/supervisor/approvals';
  static const referrals = '/supervisor/referrals';
  static const clinicToday = '/supervisor/clinic-today';
  static const notifications = '/supervisor/notifications';
  static const profile = '/supervisor/profile';

  /// The approvals queue, showing [type] first (both types when null).
  static String approvalsQueue([ApprovalItemType? type]) =>
      type == null ? '$approvals/queue' : '$approvals/queue?type=${type.json}';

  /// The review of diagnosis [id].
  static String diagnosisReview(int id) => '$approvals/diagnoses/$id';

  /// The approved diagnoses with plan items still to refer.
  static String toRefer() => '$approvals/to-refer';

  /// The finished cases waiting to be confirmed.
  static String casesToComplete() => '$approvals/cases/to-complete';

  /// The patients waiting for diagnosis.
  static String diagnosisQueue() => '$approvals/diagnosis-queue';

  /// Chairs now, from the Clinic today top bar.
  static String chairsNow() => '$clinicToday/chairs-now';

  /// The X-ray sensor images, from the Clinic today top bar.
  static String sensorImages() => '$clinicToday/sensor-images';

  /// Report a fault, from the Clinic today top bar.
  static String reportFault() => '$clinicToday/report-fault';

  /// The patient search of Transfer patient.
  static String transferPatients() => '$approvals/transfer';

  /// The transfer form of patient [patientId].
  static String patientTransfer(int patientId) =>
      '$approvals/transfer/$patientId';

  /// The eligible students of accepted referral [id].
  static String referralAssign(int id) => '$referrals/$id/assign';

  /// New referral of the plan items of approved diagnosis [diagnosisId].
  static String newReferral(int diagnosisId) => '$referrals/new/$diagnosisId';

  /// The Referrals tab on the sent list.
  static String referralsSent() => '$referrals?list=sent';

  /// The review of step [stepId] of case [caseId].
  static String stepReview(int caseId, int stepId) =>
      '$approvals/cases/$caseId/steps/$stepId';

  static final tabs = <RoleTab>[
    RoleTab(
      path: approvals,
      icon: Icons.fact_check_outlined,
      label: (l) => l.navApprovals,
      builder: (context, _) => SupervisorHomeView(
        onOpenApprovals: (type) =>
            _pushThenRefreshHome(context, approvalsQueue(type)).ignore(),
        onOpenDiagnosisQueue: () =>
            _pushThenRefreshHome(context, diagnosisQueue()).ignore(),
        onOpenToRefer: () => _pushThenRefreshHome(context, toRefer()).ignore(),
        onOpenCasesToComplete: () =>
            _pushThenRefreshHome(context, casesToComplete()).ignore(),
        onOpenReferrals: () => context.go(referrals),
        onOpenTransfer: () => context.push<void>(transferPatients()).ignore(),
        // Clinic today opens on its own clinic choice (the first one); opening it on the
        // home's clinic is a later task if the clinic wants it.
        onOpenClinic: (_) => context.go(clinicToday),
      ),
      routes: [
        GoRoute(
          path: 'queue',
          builder: (_, state) => ApprovalsQueueView(
            initialType: _typeOf(state.uri.queryParameters['type']),
            onOpenDiagnosis: (context, id) =>
                context.push<void>(diagnosisReview(id)),
            onOpenStep: _openStep,
          ),
        ),
        GoRoute(
          path: 'diagnoses/:id',
          redirect: (_, state) => _idOf(state) == null ? approvals : null,
          builder: (_, state) => DiagnosisReviewView(
            diagnosisId: _idOf(state)!,
            onDecided: (context) => context.pop(),
            onRefer: (context) => context.go(newReferral(_idOf(state)!)),
          ),
        ),
        GoRoute(
          path: 'to-refer',
          builder: (_, _) => ToReferView(
            onOpen: (context, id) => context.push<void>(diagnosisReview(id)),
          ),
        ),
        GoRoute(
          path: 'diagnosis-queue',
          builder: (_, _) => const DiagnosisQueueView(),
        ),
        GoRoute(
          path: 'transfer',
          builder: (_, _) => TransferPatientsView(
            onOpenPatient: (context, id) =>
                context.push<void>(patientTransfer(id)).ignore(),
          ),
          routes: [
            GoRoute(
              path: ':patientId',
              redirect: (_, state) =>
                  _intOf(state, 'patientId') == null ? approvals : null,
              builder: (_, state) => PatientTransferView(
                patientId: _intOf(state, 'patientId')!,
                onFinished: (context, _) => context.pop(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'cases/to-complete',
          builder: (_, _) => CasesToCompleteView(
            onOpen: (context, caseId, stepId) =>
                context.push<void>(stepReview(caseId, stepId)),
          ),
        ),
        GoRoute(
          path: 'cases/:caseId/steps/:stepId',
          redirect: (_, state) =>
              _intOf(state, 'caseId') == null || _intOf(state, 'stepId') == null
              ? approvals
              : null,
          builder: (_, state) => StepReviewView(
            caseId: _intOf(state, 'caseId')!,
            stepId: _intOf(state, 'stepId')!,
            onDecided: (context) => context.pop(),
          ),
        ),
      ],
    ),
    RoleTab(
      path: referrals,
      icon: Icons.swap_horiz,
      label: (l) => l.navReferrals,
      builder: (_, state) {
        final sent = state.uri.queryParameters['list'] == 'sent';
        return ReferralsView(
          // A new location builds a new view, so the sent list shows first after a create.
          key: ValueKey(state.uri.toString()),
          initialDirection: sent
              ? ReferralDirection.outgoing
              : ReferralDirection.incoming,
          onAssign: (context, referral) =>
              context.push<bool>(referralAssign(referral.id)),
        );
      },
      routes: [
        GoRoute(
          path: ':id/assign',
          redirect: (_, state) => _idOf(state) == null ? referrals : null,
          builder: (_, state) => AssignReferralView(referralId: _idOf(state)!),
        ),
        GoRoute(
          path: 'new/:diagnosisId',
          redirect: (_, state) =>
              _intOf(state, 'diagnosisId') == null ? referrals : null,
          builder: (context, state) => CreateReferralView(
            diagnosisId: _intOf(state, 'diagnosisId')!,
            onCreated: (_) => _showSentReferrals(context),
          ),
        ),
      ],
    ),
    RoleTab(
      path: clinicToday,
      icon: Icons.event_seat_outlined,
      label: (l) => l.navClinicToday,
      builder: (context, _) => ClinicTodayView(
        onOpenChairsNow: () => context.push<void>(chairsNow()).ignore(),
        onOpenSensorImages: () => context.push<void>(sensorImages()).ignore(),
        onReportFault: () => context.push<void>(reportFault()).ignore(),
      ),
      routes: [
        GoRoute(path: 'chairs-now', builder: (_, _) => const ChairsNowView()),
        GoRoute(
          path: 'sensor-images',
          builder: (_, _) => const SensorImagesView(),
        ),
        GoRoute(
          path: 'report-fault',
          builder: (_, _) => const ReportFaultView(),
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

  /// Pushes [location], then loads the home's counts again once the supervisor is back.
  static Future<void> _pushThenRefreshHome(
    BuildContext context,
    String location,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push<void>(location);
    if (!context.mounted) return;
    await container.read(supervisorHomeViewModelProvider.notifier).refresh();
  }

  /// After a create: the sent list, loaded again so the new referral is on it.
  static void _showSentReferrals(BuildContext context) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).invalidate(referralListViewModelProvider(ReferralDirection.outgoing));
    context.go(referralsSent());
  }

  /// Pushes the review of a step from the queue; the queue loads again once it is closed.
  /// A step always belongs to a case; an item without one opens nothing.
  static Future<void> _openStep(BuildContext context, ApprovalItem step) async {
    final caseId = step.caseId;
    if (caseId == null) return;
    await context.push<void>(stepReview(caseId, step.id));
  }

  static ApprovalItemType? _typeOf(String? json) => ApprovalItemType.values
      .where((t) => t != ApprovalItemType.unknown && t.json == json)
      .firstOrNull;

  static int? _idOf(GoRouterState state) => _intOf(state, 'id');

  static int? _intOf(GoRouterState state, String name) =>
      int.tryParse(state.pathParameters[name] ?? '');

  /// The Notifications tab icon with the unread count (US-24).
  static Widget _badged(Widget icon) => NotificationsBadge(child: icon);
}
