import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/signed_in_title.dart';
import '../model/supervisor_home.dart';
import '../viewmodel/supervisor_home_view_model.dart';

/// The supervisor home (SV-02): approvals waiting by type, my clinics today, approved
/// diagnoses still to refer, new referrals and patients waiting for diagnosis. Each row opens its screen through the callbacks the
/// router passes; a row without a callback is not tappable. "Transfer patient" (SV-09)
/// shows only when [onOpenTransfer] is set, also when nothing waits.
class SupervisorHomeView extends ConsumerWidget {
  const SupervisorHomeView({
    super.key,
    this.onOpenApprovals,
    this.onOpenClinic,
    this.onOpenToRefer,
    this.onOpenCasesToComplete,
    this.onOpenReferrals,
    this.onOpenDiagnosisQueue,
    this.onOpenTransfer,
  });

  /// Opens the approvals queue filtered to one type.
  final void Function(ApprovalItemType type)? onOpenApprovals;

  /// Opens Clinic today for one clinic.
  final void Function(int clinicId)? onOpenClinic;

  /// Opens the approved diagnoses still to refer.
  final VoidCallback? onOpenToRefer;

  /// Opens the finished cases to confirm.
  final VoidCallback? onOpenCasesToComplete;

  /// Opens the referral inbox.
  final VoidCallback? onOpenReferrals;

  /// Opens the diagnosis queue.
  final VoidCallback? onOpenDiagnosisQueue;

  /// Opens the patient search of Transfer patient.
  final VoidCallback? onOpenTransfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(supervisorHomeViewModelProvider);
    final viewModel = ref.read(supervisorHomeViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: SignedInTitle.toolbarHeight,
        title: SignedInTitle(title: l10n.supervisorHomeTitle),
      ),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('supervisorHome.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.supervisorHomeLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: value.isEmpty
              ? ListView(
                  children: [
                    EmptyState(
                      key: const ValueKey('supervisorHome.empty'),
                      message: l10n.supervisorHomeEmpty,
                      icon: Icons.task_alt,
                    ),
                    ?_transferTile(l10n),
                  ],
                )
              : ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.sm,
                  ),
                  children: _sections(l10n, value),
                ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  List<Widget> _sections(AppLocalizations l10n, SupervisorHome home) => [
    _SectionHeader(title: l10n.supervisorHomeApprovals),
    _CountCard(
      key: const ValueKey('supervisorHome.approvals.diagnosis'),
      icon: Icons.assignment_outlined,
      label: l10n.supervisorHomeDiagnoses,
      count: home.diagnosesWaiting,
      onTap: _bind(onOpenApprovals, ApprovalItemType.diagnosis),
    ),
    _CountCard(
      key: const ValueKey('supervisorHome.approvals.step'),
      icon: Icons.fact_check_outlined,
      label: l10n.supervisorHomeSteps,
      count: home.stepsWaiting,
      onTap: _bind(onOpenApprovals, ApprovalItemType.step),
    ),
    _CountCard(
      key: const ValueKey('supervisorHome.casesToComplete'),
      icon: Icons.task_alt,
      label: l10n.supervisorHomeCasesToComplete,
      count: home.casesToComplete,
      onTap: onOpenCasesToComplete,
    ),
    _SectionHeader(title: l10n.supervisorHomeClinicsToday),
    if (home.clinicsToday.isEmpty)
      Padding(
        key: const ValueKey('supervisorHome.clinics.none'),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(l10n.supervisorHomeNoClinicsToday),
      )
    else
      for (final clinic in home.clinicsToday)
        _ClinicCard(
          clinic: clinic,
          onTap: _bind(onOpenClinic, clinic.clinicId),
        ),
    _SectionHeader(title: l10n.supervisorHomePatients),
    _CountCard(
      key: const ValueKey('supervisorHome.toRefer'),
      icon: Icons.assignment_turned_in_outlined,
      label: l10n.supervisorHomeToRefer,
      count: home.toRefer,
      onTap: onOpenToRefer,
    ),
    _CountCard(
      key: const ValueKey('supervisorHome.referrals'),
      icon: Icons.swap_horiz,
      label: l10n.supervisorHomeNewReferrals,
      count: home.newReferrals,
      onTap: onOpenReferrals,
    ),
    _CountCard(
      key: const ValueKey('supervisorHome.diagnosisQueue'),
      icon: Icons.people_outline,
      label: l10n.supervisorHomePatientsWaiting,
      count: home.patientsWaiting,
      onTap: onOpenDiagnosisQueue,
    ),
    ?_transferTile(l10n),
  ];

  /// "Transfer patient", or null when it cannot open here.
  Widget? _transferTile(AppLocalizations l10n) => onOpenTransfer == null
      ? null
      : Card(
          key: const ValueKey('supervisorHome.transfer'),
          margin: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: ListTile(
            leading: const Icon(Icons.transfer_within_a_station),
            title: Text(l10n.supervisorHomeTransferPatient),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenTransfer,
          ),
        );
}

/// [open] called with [value], or null when there is nothing to open.
VoidCallback? _bind<T>(void Function(T value)? open, T value) =>
    open == null ? null : () => open(value);

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// One count with its label; the number stands out while something is waiting.
class _CountCard extends StatelessWidget {
  const _CountCard({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(
          '$count',
          key: const ValueKey('count'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: count > 0
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            fontWeight: count > 0 ? FontWeight.bold : null,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _ClinicCard extends StatelessWidget {
  const _ClinicCard({required this.clinic, this.onTap});

  final ClinicToday clinic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = '${clinic.clinicNumber} ${clinic.clinicName(l10n.localeName)}'
        .trim();
    return Card(
      key: ValueKey('supervisorHome.clinic.${clinic.clinicId}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: const Icon(Icons.event_seat_outlined),
        title: Text(l10n.supervisorHomeClinic(name)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.supervisorHomeClinicCounts(clinic.sessions, clinic.students),
            ),
            Text(l10n.supervisorHomeAttendance(clinic.present, clinic.absent)),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
