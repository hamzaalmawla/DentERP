import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/referral_draft.dart';
import '../viewmodel/create_referral_view_model.dart';

/// Writing a referral from approved diagnosis [diagnosisId] (SV-05, US-14): the plan
/// items (those in an open referral, done or of another department are shown disabled
/// with the reason), the receiving clinic among the treatment clinics of the items'
/// department, the procedure and a note.
class CreateReferralView extends ConsumerStatefulWidget {
  const CreateReferralView({
    super.key,
    required this.diagnosisId,
    this.onCreated,
  });

  final int diagnosisId;

  /// Called with the referral once the server created it. By default the screen closes
  /// with it.
  final ValueChanged<Referral>? onCreated;

  @override
  ConsumerState<CreateReferralView> createState() => _CreateReferralViewState();
}

class _CreateReferralViewState extends ConsumerState<CreateReferralView> {
  final _procedure = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _procedure.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = createReferralViewModelProvider(widget.diagnosisId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.referralsCreateTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('referrals.create.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.referralsCreateLoadFailed,
          onRetry: () => viewModel.retry().ignore(),
        ),
        AsyncData(:final value) when !value.isApproved => EmptyState(
          key: const ValueKey('referrals.create.notApproved'),
          message: l10n.referralsNotApproved,
          icon: Icons.lock_outline,
        ),
        AsyncValue(:final value?) => _form(context, value, viewModel),
        _ => const LoadingState(),
      },
    );
  }

  Widget _form(
    BuildContext context,
    ReferralDraft draft,
    CreateReferralViewModel viewModel,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final options = draft.clinicOptions;
    final locked = draft.submitting || draft.created != null;
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        Text(l10n.referralsPlanItems, style: theme.textTheme.titleMedium),
        if (draft.diagnosis.planItems.isEmpty)
          Text(l10n.referralsNoPlanItems)
        else
          for (final choice in draft.choices)
            CheckboxListTile(
              key: ValueKey('referrals.item.${choice.item.id}'),
              value: choice.selected,
              enabled: !locked && choice.block == null,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsetsDirectional.zero,
              title: Text(
                choice.treatment ??
                    l10n.referralsUnknownTreatment(choice.item.treatmentTypeId),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      ?choice.department,
                      if (choice.item.teeth.isNotEmpty)
                        l10n.referralsTeeth(
                          choice.item.teeth.join(
                            l10n.localeName == 'ar' ? '، ' : ', ',
                          ),
                        ),
                    ].join(' · '),
                  ),
                  if (choice.block case final block?)
                    Text(
                      _blockText(l10n, block),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
              onChanged: (_) => viewModel.toggle(choice.item.id),
            ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.referralsTargetClinic, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        if (draft.selectedIds.isEmpty)
          Text(l10n.referralsChooseItemsFirst)
        else if (options.isEmpty)
          Text(l10n.referralsNoClinic)
        else ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final clinic in options)
                ChoiceChip(
                  key: ValueKey('referrals.clinic.${clinic.id}'),
                  label: Text('${clinic.number} ${clinic.name}'.trim()),
                  selected: draft.clinicId == clinic.id,
                  onSelected: locked
                      ? null
                      : (on) => viewModel.selectClinic(on ? clinic.id : null),
                ),
            ],
          ),
          if (draft.clinicId == null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
              child: Text(
                l10n.referralsChooseClinic,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('referrals.procedure'),
          controller: _procedure,
          enabled: !locked,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: l10n.referralsProcedure,
            border: const OutlineInputBorder(),
          ),
          onChanged: viewModel.setProcedure,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const ValueKey('referrals.note'),
          controller: _note,
          enabled: !locked,
          minLines: 2,
          maxLines: 5,
          maxLength: 1000,
          decoration: InputDecoration(
            labelText: l10n.referralsNote,
            border: const OutlineInputBorder(),
          ),
          onChanged: viewModel.setNote,
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          key: const ValueKey('referrals.submit'),
          onPressed: draft.canSubmit
              ? () => _submit(context, viewModel).ignore()
              : null,
          child: draft.submitting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.referralsSubmit),
        ),
      ],
    );
  }

  Future<void> _submit(
    BuildContext context,
    CreateReferralViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final error = await viewModel.submit();
    if (!context.mounted) return;
    final created = ref
        .read(createReferralViewModelProvider(widget.diagnosisId))
        .value
        ?.created;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null
              ? l10n.referralsCreated
              : error.code == clinicRequired
              ? l10n.referralsChooseClinic
              : error.localizedMessage(l10n),
        ),
      ),
    );
    if (error != null || created == null) return;
    final onCreated = widget.onCreated;
    if (onCreated != null) {
      onCreated(created);
    } else {
      Navigator.of(context).pop(created);
    }
  }

  static String _blockText(AppLocalizations l10n, PlanItemBlock block) =>
      switch (block) {
        PlanItemBlock.inOpenReferral => l10n.referralsItemInOpenReferral,
        PlanItemBlock.notPlanned => l10n.referralsItemNotPlanned,
        PlanItemBlock.otherDepartment => l10n.referralsItemOtherDepartment,
      };
}
