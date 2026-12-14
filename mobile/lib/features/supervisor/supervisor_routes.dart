import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/placeholder_tab.dart';
import '../../core/router/role_shell.dart';
import '../../shared/models/enums.dart';
import '../../shared/models/workcards.dart';
import '../profile/view/profile_view.dart';
import 'approvals/view/approvals_queue_view.dart';
import 'approvals/view/diagnosis_review_view.dart';
import 'home/view/supervisor_home_view.dart';
import 'home/viewmodel/supervisor_home_view_model.dart';
import 'queue/view/diagnosis_queue_view.dart';
import 'step_review/view/step_review_view.dart';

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

  /// The patients waiting for diagnosis.
  static String diagnosisQueue() => '$approvals/diagnosis-queue';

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
          ),
        ),
        GoRoute(
          path: 'diagnosis-queue',
          builder: (_, _) => const DiagnosisQueueView(),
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
      builder: (context, _) => PlaceholderTab(title: context.l10n.navReferrals),
    ),
    RoleTab(
      path: clinicToday,
      icon: Icons.event_seat_outlined,
      label: (l) => l.navClinicToday,
      builder: (context, _) =>
          PlaceholderTab(title: context.l10n.navClinicToday),
    ),
    RoleTab(
      path: notifications,
      icon: Icons.notifications_outlined,
      label: (l) => l.navNotifications,
      builder: (context, _) =>
          PlaceholderTab(title: context.l10n.navNotifications),
    ),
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
}
