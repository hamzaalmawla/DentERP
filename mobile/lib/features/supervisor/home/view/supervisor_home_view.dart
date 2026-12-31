import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/home_actions.dart';
import '../../../profile/view/signed_in_title.dart';
import '../model/supervisor_home.dart';
import '../viewmodel/supervisor_home_view_model.dart';

/// The supervisor home (SV-02): approvals waiting by type, my clinics today, approved
/// diagnoses still to refer, new referrals and patients waiting for diagnosis. Each row
/// opens its screen through the callbacks the router passes; a row without a callback is
/// not tappable. "Transfer patient" (SV-09) shows only when [onOpenTransfer] is set, also
/// when nothing waits.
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
    this.onOpenNotifications,
    this.onOpenProfile,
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
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(supervisorHomeViewModelProvider);
    final viewModel = ref.read(supervisorHomeViewModelProvider.notifier);
    return Scaffold(
      appBar: mainAppBar(
        toolbarHeight: SignedInTitle.toolbarHeight,
        title: SignedInTitle(title: l10n.supervisorHomeTitle),
        actions: [
          HomeActions(onOpenNotifications: onOpenNotifications, onOpenProfile: onOpenProfile),
        ],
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
                    if (_transferRow(l10n) case final transfer?)
                      Padding(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                        child: GroupedCard(children: [transfer]),
                      ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  children: _sections(l10n, value),
                ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  List<Widget> _sections(AppLocalizations l10n, SupervisorHome home) => [
    SectionHeader(title: l10n.supervisorHomeApprovals),
    IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ApprovalsCard(
              key: const ValueKey('supervisorHome.approvals.step'),
              label: l10n.supervisorHomeSteps,
              count: home.stepsWaiting,
              onTap: _bind(onOpenApprovals, ApprovalItemType.step),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: _ApprovalsCard(
              key: const ValueKey('supervisorHome.approvals.diagnosis'),
              label: l10n.supervisorHomeDiagnoses,
              count: home.diagnosesWaiting,
              onTap: _bind(onOpenApprovals, ApprovalItemType.diagnosis),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
    GroupedCard(
      children: [
        _CountRow(
          key: const ValueKey('supervisorHome.casesToComplete'),
          icon: Icons.task_alt,
          label: l10n.supervisorHomeCasesToComplete,
          count: home.casesToComplete,
          onTap: onOpenCasesToComplete,
        ),
      ],
    ),
    SectionHeader(title: l10n.supervisorHomeClinicsToday),
    if (home.clinicsToday.isEmpty)
      Text(
        l10n.supervisorHomeNoClinicsToday,
        key: const ValueKey('supervisorHome.clinics.none'),
      )
    else
      GroupedCard(
        children: [
          for (final clinic in home.clinicsToday)
            _ClinicRow(
              clinic: clinic,
              onTap: _bind(onOpenClinic, clinic.clinicId),
            ),
        ],
      ),
    SectionHeader(title: l10n.supervisorHomePatients),
    GroupedCard(
      children: [
        _CountRow(
          key: const ValueKey('supervisorHome.toRefer'),
          icon: Icons.assignment_turned_in_outlined,
          label: l10n.supervisorHomeToRefer,
          count: home.toRefer,
          onTap: onOpenToRefer,
        ),
        _CountRow(
          key: const ValueKey('supervisorHome.referrals'),
          icon: Icons.swap_horiz,
          label: l10n.supervisorHomeNewReferrals,
          count: home.newReferrals,
          onTap: onOpenReferrals,
        ),
        _CountRow(
          key: const ValueKey('supervisorHome.diagnosisQueue'),
          icon: Icons.people_outline,
          label: l10n.supervisorHomePatientsWaiting,
          count: home.patientsWaiting,
          onTap: onOpenDiagnosisQueue,
        ),
        ?_transferRow(l10n),
      ],
    ),
  ];

  /// "Transfer patient", or null when it cannot open here.
  Widget? _transferRow(AppLocalizations l10n) => onOpenTransfer == null
      ? null
      : ItemRow(
          key: const ValueKey('supervisorHome.transfer'),
          leading: const Icon(Icons.transfer_within_a_station),
          title: l10n.supervisorHomeTransferPatient,
          onTap: onOpenTransfer,
        );
}

/// [open] called with [value], or null when there is nothing to open.
VoidCallback? _bind<T>(void Function(T value)? open, T value) =>
    open == null ? null : () => open(value);

/// The work of one type that waits for approval, as one large button. White instead of blue
/// when nothing waits.
class _ApprovalsCard extends StatelessWidget {
  const _ApprovalsCard({
    super.key,
    required this.label,
    required this.count,
    this.onTap,
  });

  final String label;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final waiting = count > 0;
    final color = waiting ? AppColors.onPrimary : AppColors.outline;
    return Card(
      margin: EdgeInsetsDirectional.zero,
      color: waiting ? AppColors.primary : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Half a phone wide: a long word gets smaller instead of breaking in two.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  style: text.bodyLarge?.copyWith(
                    color: waiting ? AppColors.onPrimary : AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$count',
                      key: const ValueKey('count'),
                      style: text.headlineLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Mirrored in Arabic.
                  if (onTap != null) Icon(Icons.chevron_right, color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One count with its label; the number stands out while something is waiting.
class _CountRow extends StatelessWidget {
  const _CountRow({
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
  Widget build(BuildContext context) => ItemRow(
    leading: Icon(icon),
    title: label,
    value: Text(
      '$count',
      key: const ValueKey('count'),
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: count > 0 ? AppColors.onSurface : AppColors.outline,
        fontWeight: count > 0 ? FontWeight.w600 : FontWeight.w400,
      ),
    ),
    onTap: onTap,
  );
}

/// A clinic of today: its sessions and students, and who is marked present and absent.
class _ClinicRow extends StatelessWidget {
  const _ClinicRow({required this.clinic, this.onTap});

  final ClinicToday clinic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = '${clinic.clinicNumber} ${clinic.clinicName(l10n.localeName)}'
        .trim();
    return ItemRow(
      key: ValueKey('supervisorHome.clinic.${clinic.clinicId}'),
      leading: const LeadTile(icon: Icons.event_seat_outlined),
      title: l10n.supervisorHomeClinic(name),
      lines: [
        Text(l10n.supervisorHomeClinicCounts(clinic.sessions, clinic.students)),
        Wrap(
          spacing: AppSpacing.md,
          children: [
            _mark(
              l10n.supervisorHomePresent(clinic.present),
              clinic.present > 0 ? AppColors.onSuccessTint : null,
            ),
            _mark(
              l10n.supervisorHomeAbsent(clinic.absent),
              clinic.absent > 0 ? AppColors.error : null,
            ),
          ],
        ),
      ],
      onTap: onTap,
    );
  }

  /// A count of marks; in its [color] once there are any.
  static Widget _mark(String text, Color? color) => Text(
    text,
    style: color == null
        ? null
        : TextStyle(color: color, fontWeight: FontWeight.w500),
  );
}
