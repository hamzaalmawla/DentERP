import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/book_pages_border.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/referrals.dart';
import '../viewmodel/referral_list_view_model.dart';
import 'assign_referral_view.dart';

/// The referral inbox and sent list of my clinics (SV-06, US-15), each with status and
/// age. On the inbox a referral just sent is accepted or rejected with a reason, and an
/// accepted one is assigned to an eligible student.
class ReferralsView extends ConsumerWidget {
  const ReferralsView({
    super.key,
    this.onAssign,
    this.initialDirection = ReferralDirection.incoming,
  });

  /// The list shown first: the inbox, or the sent list (after a referral was created).
  final ReferralDirection initialDirection;

  /// Opens the eligible students of the referral and returns true once it was assigned.
  /// By default [AssignReferralView] is pushed on this navigator.
  final Future<bool?> Function(BuildContext context, Referral referral)?
  onAssign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: initialDirection == ReferralDirection.outgoing ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.referralsTitle),
          toolbarHeight: kToolbarHeight,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(
              kTextTabBarHeight + BookPagesBorder.depth,
            ),
            // The tabs stay above the pages at the bottom of the bar.
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                bottom: BookPagesBorder.depth,
              ),
              child: TabBar(
                tabs: [
                  Tab(
                    key: const ValueKey('referrals.tab.in'),
                    text: l10n.referralsInbox,
                  ),
                  Tab(
                    key: const ValueKey('referrals.tab.out'),
                    text: l10n.referralsSent,
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _ReferralPane(
              direction: ReferralDirection.incoming,
              onAssign: onAssign ?? _pushCandidates,
            ),
            _ReferralPane(
              direction: ReferralDirection.outgoing,
              onAssign: onAssign ?? _pushCandidates,
            ),
          ],
        ),
      ),
    );
  }

  static Future<bool?> _pushCandidates(
    BuildContext context,
    Referral referral,
  ) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => AssignReferralView(referralId: referral.id),
    ),
  );
}

/// The localized word of a referral status.
String referralStatusLabel(AppLocalizations l10n, ReferralStatus status) =>
    switch (status) {
      ReferralStatus.sent => l10n.referralsStatusSent,
      ReferralStatus.accepted => l10n.referralsStatusAccepted,
      ReferralStatus.rejected => l10n.referralsStatusRejected,
      ReferralStatus.assigned => l10n.referralsStatusAssigned,
      ReferralStatus.inTreatment => l10n.referralsStatusInTreatment,
      ReferralStatus.completed => l10n.referralsStatusCompleted,
      ReferralStatus.unknown => l10n.referralsStatusUnknown,
    };

StatusTone referralStatusTone(ReferralStatus status) => switch (status) {
  ReferralStatus.sent => StatusTone.info,
  ReferralStatus.accepted || ReferralStatus.assigned => StatusTone.warning,
  ReferralStatus.inTreatment => StatusTone.info,
  ReferralStatus.completed => StatusTone.success,
  ReferralStatus.rejected => StatusTone.danger,
  ReferralStatus.unknown => StatusTone.neutral,
};

/// The statuses the filter offers, in the referral's life order.
const _filterStatuses = [
  ReferralStatus.sent,
  ReferralStatus.accepted,
  ReferralStatus.assigned,
  ReferralStatus.inTreatment,
  ReferralStatus.completed,
  ReferralStatus.rejected,
];

class _ReferralPane extends ConsumerWidget {
  const _ReferralPane({required this.direction, required this.onAssign});

  final ReferralDirection direction;
  final Future<bool?> Function(BuildContext context, Referral referral)
  onAssign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = referralListViewModelProvider(direction);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final prefix = 'referrals.${direction.query}';
    return switch (state) {
      AsyncError(:final error) => ErrorState(
        key: ValueKey('$prefix.error'),
        message: error is ApiError
            ? error.localizedMessage(l10n)
            : l10n.referralsLoadFailed,
        onRetry: () => viewModel.refresh().ignore(),
      ),
      AsyncValue(:final value?) => RefreshIndicator(
        onRefresh: viewModel.refresh,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
          children: [
            _StatusFilter(
              prefix: prefix,
              selected: value.status,
              onSelected: (status) => viewModel.selectStatus(status).ignore(),
            ),
            if (state.isLoading) const LinearProgressIndicator(),
            if (value.referrals.isEmpty)
              EmptyState(
                key: ValueKey('$prefix.empty'),
                message: value.status != null
                    ? l10n.referralsFilteredEmpty
                    : direction == ReferralDirection.incoming
                    ? l10n.referralsInboxEmpty
                    : l10n.referralsSentEmpty,
                icon: Icons.move_to_inbox_outlined,
              )
            else
              for (final referral in value.referrals)
                _ReferralCard(
                  referral: referral,
                  list: value,
                  onAccept: () => _accept(context, viewModel, referral),
                  onReject: () => _reject(context, viewModel, referral),
                  onAssign: () => _assign(context, viewModel, referral),
                ),
          ],
        ),
      ),
      _ => const LoadingState(),
    };
  }

  Future<void> _accept(
    BuildContext context,
    ReferralListViewModel viewModel,
    Referral referral,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.referralsAcceptTitle,
      message: l10n.referralsAcceptMessage,
      confirmLabel: l10n.referralsAccept,
    );
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.accept(referral.id);
    if (!context.mounted) return;
    _tell(context, error?.localizedMessage(l10n) ?? l10n.referralsAccepted);
  }

  Future<void> _reject(
    BuildContext context,
    ReferralListViewModel viewModel,
    Referral referral,
  ) async {
    final l10n = AppLocalizations.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const RejectReasonDialog(),
    );
    if (reason == null || !context.mounted) return;
    final error = await viewModel.reject(referral.id, reason);
    if (!context.mounted) return;
    _tell(context, error?.localizedMessage(l10n) ?? l10n.referralsRejected);
  }

  Future<void> _assign(
    BuildContext context,
    ReferralListViewModel viewModel,
    Referral referral,
  ) async {
    final l10n = AppLocalizations.of(context);
    final assigned = await onAssign(context, referral);
    if (assigned != true || !context.mounted) return;
    _tell(context, l10n.referralsAssigned);
    await viewModel.refresh();
  }

  static void _tell(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.prefix,
    required this.selected,
    required this.onSelected,
  });

  final String prefix;
  final ReferralStatus? selected;
  final ValueChanged<ReferralStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          ChoiceChip(
            key: ValueKey('$prefix.status.all'),
            label: Text(l10n.referralsAllStatuses),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final status in _filterStatuses)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
              child: ChoiceChip(
                key: ValueKey('$prefix.status.${status.json}'),
                label: Text(referralStatusLabel(l10n, status)),
                selected: selected == status,
                onSelected: (_) => onSelected(status),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({
    required this.referral,
    required this.list,
    required this.onAccept,
    required this.onReject,
    required this.onAssign,
  });

  final Referral referral;
  final ReferralList list;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final incoming = list.direction == ReferralDirection.incoming;
    final otherClinic = incoming ? referral.fromClinicId : referral.toClinicId;
    final clinic =
        list.clinicLabel(otherClinic) ?? l10n.referralsClinicNo(otherClinic);
    final busy = list.busyId != null;
    final working = list.busyId == referral.id;
    final procedure = referral.procedure.trim();
    return Card(
      key: ValueKey('referrals.card.${referral.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    procedure.isEmpty
                        ? l10n.referralsReferralNo(referral.id)
                        : procedure,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StatusChip(
                  label: referralStatusLabel(l10n, referral.status),
                  tone: referralStatusTone(referral.status),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              referral.patientName.trim().isEmpty
                  ? l10n.referralsPatientNo(referral.patientId)
                  : l10n.referralsPatient(
                      referral.patientName.trim(),
                      referral.patientFileNo,
                    ),
            ),
            Text(
              incoming ? l10n.referralsFrom(clinic) : l10n.referralsTo(clinic),
            ),
            Text(
              l10n.referralsAge(referral.ageDays),
              style: theme.textTheme.bodySmall,
            ),
            if (referral.note.trim().isNotEmpty)
              Text(l10n.referralsNoteLine(referral.note.trim())),
            if (referral.status == ReferralStatus.rejected &&
                referral.rejectReason.trim().isNotEmpty)
              Text(
                l10n.referralsRejectReasonLine(referral.rejectReason.trim()),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (list.canAccept(referral) || list.canAssign(referral))
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: working
                    ? const Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppSpacing.sm,
                        children: [
                          if (list.canReject(referral))
                            OutlinedButton(
                              key: ValueKey('referrals.reject.${referral.id}'),
                              onPressed: busy ? null : onReject,
                              child: Text(l10n.referralsReject),
                            ),
                          if (list.canAccept(referral))
                            FilledButton(
                              key: ValueKey('referrals.accept.${referral.id}'),
                              onPressed: busy ? null : onAccept,
                              child: Text(l10n.referralsAccept),
                            ),
                          if (list.canAssign(referral))
                            FilledButton.tonal(
                              key: ValueKey('referrals.assign.${referral.id}'),
                              onPressed: busy ? null : onAssign,
                              child: Text(l10n.referralsAssign),
                            ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for the reject reason. Reject stays disabled while the reason is blank, so a
/// referral is never rejected without one (SV-06). Pops the reason, or null on cancel.
class RejectReasonDialog extends StatefulWidget {
  const RejectReasonDialog({super.key});

  @override
  State<RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<RejectReasonDialog> {
  final _reason = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = isRejectReasonValid(_reason.text);
    return AlertDialog(
      title: Text(l10n.referralsRejectTitle),
      content: TextField(
        key: const ValueKey('referrals.rejectReason'),
        controller: _reason,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        decoration: InputDecoration(
          labelText: l10n.referralsRejectReason,
          helperText: l10n.referralsRejectReasonHelp,
          errorText: _touched && !valid
              ? l10n.referralsRejectReasonRequired
              : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _touched = true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.widgetsCancel),
        ),
        FilledButton(
          key: const ValueKey('referrals.rejectSend'),
          onPressed: valid
              ? () => Navigator.of(context).pop(_reason.text)
              : null,
          child: Text(l10n.referralsReject),
        ),
      ],
    );
  }
}
