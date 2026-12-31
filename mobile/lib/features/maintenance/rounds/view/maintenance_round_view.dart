import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/restored_photo_note.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_state_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/maintenance_round.dart';
import '../viewmodel/maintenance_round_view_model.dart';
import 'maintenance_round_labels.dart';

/// A technician's morning or afternoon round (MT-03, MT-04, US-18): choose the clinic and
/// the round, mark each chair OK ("All OK" marks them all in one tap) or tap a failed
/// checklist item to record a fault with its kind, a note and an optional photo, then send
/// the whole round once. Each fault opens a ticket.
class MaintenanceRoundView extends ConsumerWidget {
  const MaintenanceRoundView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(maintenanceRoundViewModelProvider);
    final viewModel = ref.read(maintenanceRoundViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mtRoundTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('mtRound.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.mtRoundLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) when value.clinics.isEmpty => EmptyState(
          key: const ValueKey('mtRound.clinics.empty'),
          message: l10n.mtRoundClinicsEmpty,
          icon: Icons.domain_disabled_outlined,
        ),
        AsyncData(:final value) => _Round(state: value),
        _ => const LoadingState(),
      },
    );
  }
}

class _Round extends ConsumerWidget {
  const _Round({required this.state});

  final MaintenanceRoundState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(maintenanceRoundViewModelProvider.notifier);
    final draft = state.draft;
    final chairs = state.chairs;
    final problems = state.shownProblems;
    final done = state.doneNow;
    final window = roundWindow(draft.kind, state.settings);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    );

    Future<void> chooseClinic(ClinicWithChairs clinic) async {
      if (clinic.id == draft.clinicId) return;
      if (draft.hasMarks) {
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.mtRoundChangeClinicTitle,
          message: l10n.mtRoundChangeClinicMessage,
          confirmLabel: l10n.mtRoundChangeClinicConfirm,
          destructive: true,
        );
        if (!confirmed) return;
      }
      viewModel.selectClinic(clinic.id);
    }

    Widget problem(String key, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Text(text, key: ValueKey(key), style: errorStyle),
    );

    final checked = chairs.length - draft.unchecked(chairs).length;
    final canWork = draft.clinicId != null && done == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            children: [
              if (state.clinics.length > 1)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final clinic in state.clinics)
                      ChoiceChip(
                        key: ValueKey('mtRound.clinic.${clinic.id}'),
                        label: Text(
                          l10n.mtRoundClinicLabel(clinic.number, clinic.name),
                        ),
                        selected: clinic.id == draft.clinicId,
                        onSelected: (_) => chooseClinic(clinic).ignore(),
                      ),
                  ],
                ),
              if (problems.contains(RoundProblem.clinic))
                problem('mtRound.problem.clinic', l10n.mtRoundClinicRequired),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<RoundKind>(
                key: const ValueKey('mtRound.kind'),
                segments: [
                  for (final kind in const [
                    RoundKind.morning,
                    RoundKind.afternoon,
                  ])
                    ButtonSegment(
                      value: kind,
                      label: Text(
                        l10n.roundKindLabel(kind),
                        key: ValueKey('mtRound.kind.${kind.json}'),
                      ),
                    ),
                ],
                selected: {draft.kind},
                onSelectionChanged: (kinds) =>
                    viewModel.selectKind(kinds.first),
              ),
              if (window != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.mtRoundWindow(
                      window.$1 == null ? '–' : shortTime(window.$1!),
                      window.$2 == null ? '–' : shortTime(window.$2!),
                    ),
                    key: const ValueKey('mtRound.window'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              if (state.isLate && done == null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.mtRoundLateHint,
                    key: const ValueKey('mtRound.lateHint'),
                    style: errorStyle,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              if (draft.clinicId == null)
                Text(
                  l10n.mtRoundChooseClinic,
                  key: const ValueKey('mtRound.chooseClinic'),
                )
              else if (done != null)
                _DoneCard(done: done)
              else if (chairs.isEmpty)
                Text(
                  l10n.mtRoundNoChairs,
                  key: const ValueKey('mtRound.noChairs'),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.mtRoundProgress(checked, chairs.length),
                        key: const ValueKey('mtRound.progress'),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      key: const ValueKey('mtRound.allOk'),
                      onPressed: viewModel.allOk,
                      icon: const Icon(Icons.done_all),
                      label: Text(l10n.mtRoundAllOk),
                    ),
                  ],
                ),
                if (state.hasRestoredPhotos)
                  const RestoredPhotoNote(key: ValueKey('mtRound.restored')),
                const SizedBox(height: AppSpacing.sm),
                for (final chair in chairs)
                  _ChairCard(state: state, chair: chair),
              ],
              if (canWork && problems.contains(RoundProblem.unchecked))
                problem(
                  'mtRound.problem.unchecked',
                  l10n.mtRoundUnchecked(draft.unchecked(chairs).length),
                ),
              if (canWork && problems.contains(RoundProblem.faults))
                problem('mtRound.problem.faults', l10n.mtRoundFaultsIncomplete),
            ],
          ),
        ),
        if (done == null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: FilledButton.icon(
                key: const ValueKey('mtRound.submit'),
                onPressed: state.submitting
                    ? null
                    : () => _submit(context, viewModel).ignore(),
                icon: state.submitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(l10n.mtRoundSubmit),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _submit(
    BuildContext context,
    MaintenanceRoundViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final outcome = await viewModel.submit();
    final message = switch (outcome) {
      RoundSent(:final round) => l10n.mtRoundSent(round.ticketIds.length),
      RoundExists() => l10n.mtRoundAlreadySubmitted,
      RoundFailed(:final error) => error.localizedMessage(l10n),
      RoundInvalid() || RoundBusy() => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

/// The chosen round is done: sent from this phone, or already there (`round_exists`).
class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.done});

  final RoundDone done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (key, icon, title, lines) = switch (done) {
      RoundSubmitted(:final round) => (
        'mtRound.done.submitted',
        Icons.check_circle_outline,
        l10n.mtRoundDoneTitle,
        [
          l10n.mtRoundDoneAt(l10n.clockTime(round.submittedAt)),
          if (round.late) l10n.mtRoundDoneLate,
          l10n.mtRoundDoneFailed(round.failedChecks),
        ],
      ),
      RoundAlreadySubmitted() => (
        'mtRound.done.exists',
        Icons.info_outline,
        l10n.mtRoundAlreadySubmittedTitle,
        [l10n.mtRoundAlreadySubmitted],
      ),
    };
    return Card(
      key: ValueKey(key),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: AppSpacing.xs,
                      ),
                      child: Text(line),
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

/// One chair of the round: its mark, an OK button, its checklist items (tap a failed one)
/// and the form of each fault.
class _ChairCard extends ConsumerWidget {
  const _ChairCard({required this.state, required this.chair});

  final MaintenanceRoundState state;
  final Chair chair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(maintenanceRoundViewModelProvider.notifier);
    final draft = state.draft;
    final mark = draft.markOf(chair.id);
    final faults = draft.faultsOf(chair.id);
    final prefix = 'mtRound.chair.${chair.id}';
    return Card(
      key: ValueKey(prefix),
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.mtRoundChairLabel(chair.number),
                        style: theme.textTheme.titleMedium,
                      ),
                      StatusChip(
                        key: ValueKey('$prefix.mark.${mark.name}'),
                        label: l10n.chairMark(mark),
                        tone: chairMarkTone(mark),
                      ),
                      if (chair.status == ChairStatus.outOfService)
                        StatusChip(
                          key: ValueKey('$prefix.outOfService'),
                          label: l10n.mtRoundChairOutOfService,
                          tone: StatusTone.warning,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('$prefix.ok'),
                  tooltip: l10n.mtRoundMarkOkAction(chair.number),
                  isSelected: mark == ChairMark.ok,
                  icon: const Icon(Icons.check_circle_outline),
                  selectedIcon: const Icon(Icons.check_circle),
                  color: mark == ChairMark.ok
                      ? StatusChip.colorsFor(
                          StatusTone.success,
                          theme.colorScheme,
                        ).$2
                      : null,
                  onPressed: mark == ChairMark.fault
                      ? null
                      : () => viewModel.toggleOk(chair.id),
                ),
              ],
            ),
            if (state.checklist.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xs,
                ),
                child: Text(
                  l10n.mtRoundChecklistHint,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (state.checklist.isEmpty)
                  FilterChip(
                    key: ValueKey('$prefix.item.none'),
                    avatar: const Icon(Icons.report_problem_outlined),
                    label: Text(l10n.mtRoundFaultChip),
                    selected:
                        draft.fault((chairId: chair.id, itemId: null)) != null,
                    onSelected: (_) => viewModel.toggleFault(chair.id, null),
                  )
                else
                  for (final item in state.checklist)
                    FilterChip(
                      key: ValueKey('$prefix.item.${item.id}'),
                      label: Text(item.name),
                      selected:
                          draft.fault((chairId: chair.id, itemId: item.id)) !=
                          null,
                      selectedColor: theme.colorScheme.errorContainer,
                      onSelected: (_) =>
                          viewModel.toggleFault(chair.id, item.id),
                    ),
              ],
            ),
            for (final fault in faults)
              _FaultForm(
                key: ValueKey(
                  'mtRound.fault.${fault.key.chairId}.${fault.key.itemId}',
                ),
                state: state,
                fault: fault,
              ),
          ],
        ),
      ),
    );
  }
}

/// A failed check: the kind of fault, the note (required) and an optional photo.
class _FaultForm extends ConsumerWidget {
  const _FaultForm({super.key, required this.state, required this.fault});

  final MaintenanceRoundState state;
  final RoundFault fault;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(maintenanceRoundViewModelProvider.notifier);
    final key = fault.key;
    final prefix = 'mtRound.fault.${key.chairId}.${key.itemId}';
    final problems = state.shownFaultProblems(fault);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    );
    String? itemName;
    for (final item in state.checklist) {
      if (item.id == key.itemId) itemName = item.name;
    }
    var blocks = false;
    for (final category in state.categories) {
      if (category.id == fault.categoryId) blocks = category.blocksChair;
    }

    Widget problem(String suffix, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Text(text, key: ValueKey('$prefix.$suffix'), style: errorStyle),
    );

    Future<void> addPhoto(MediaSource source) async {
      final messenger = ScaffoldMessenger.of(context);
      final result = await viewModel.addPhoto(key, source);
      final message = switch (result) {
        RoundPhotoPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
        RoundPhotoPick.tooLarge => l10n.uploadsTooLarge,
        RoundPhotoPick.added ||
        RoundPhotoPick.cancelled ||
        RoundPhotoPick.full => null,
      };
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    }

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: theme.colorScheme.error, width: 3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                itemName == null
                    ? l10n.mtRoundFaultHeadingNoItem
                    : l10n.mtRoundFaultHeading(itemName),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.mtRoundCategoryHeading,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              if (state.categories.isEmpty)
                Text(
                  l10n.mtRoundNoCategories,
                  key: ValueKey('$prefix.noCategories'),
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final category in state.categories)
                      ChoiceChip(
                        key: ValueKey('$prefix.category.${category.id}'),
                        label: Text(category.name),
                        selected: category.id == fault.categoryId,
                        onSelected: (_) =>
                            viewModel.setCategory(key, category.id),
                      ),
                  ],
                ),
              if (blocks)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.mtRoundCategoryBlocks,
                    key: ValueKey('$prefix.blocks'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              if (problems.contains(FaultProblem.category))
                problem('problem.category', l10n.mtRoundCategoryRequired),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: ValueKey('$prefix.note'),
                initialValue: fault.note,
                onChanged: (note) => viewModel.setNote(key, note),
                minLines: 2,
                maxLines: 5,
                maxLength: roundNoteMaxLength,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  labelText: l10n.mtRoundNoteLabel,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(FaultProblem.note)
                      ? l10n.mtRoundNoteRequired
                      : null,
                ),
              ),
              for (final photo in fault.photos)
                _PhotoTile(prefix: prefix, photo: photo),
              if (fault.canAddPhoto)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    OutlinedButton.icon(
                      key: ValueKey('$prefix.camera'),
                      onPressed: () => addPhoto(MediaSource.camera).ignore(),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.uploadsTakePhoto),
                    ),
                    OutlinedButton.icon(
                      key: ValueKey('$prefix.gallery'),
                      onPressed: () => addPhoto(MediaSource.gallery).ignore(),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.uploadsChooseFromGallery),
                    ),
                  ],
                ),
              if (problems.contains(FaultProblem.photoWaiting))
                problem('problem.photoWaiting', l10n.mtRoundPhotoWaiting),
              if (problems.contains(FaultProblem.photoFailed))
                problem('problem.photoFailed', l10n.mtRoundPhotoFailed),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends ConsumerWidget {
  const _PhotoTile({required this.prefix, required this.photo});

  final String prefix;
  final UploadItem photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(maintenanceRoundViewModelProvider.notifier);
    return ListTile(
      key: ValueKey('$prefix.photo.${photo.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: Icon(
        photo.isFailed ? Icons.error_outline : Icons.photo_outlined,
        semanticLabel: l10n.mtRoundPhoto,
        color: photo.isFailed ? theme.colorScheme.error : null,
      ),
      title: Text(uploadStateLabel(l10n, photo.state)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photo.isFailed)
            IconButton(
              key: ValueKey('$prefix.photo.${photo.id}.retry'),
              tooltip: l10n.uploadsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => viewModel.retryPhoto(photo.id).ignore(),
            ),
          IconButton(
            key: ValueKey('$prefix.photo.${photo.id}.remove'),
            tooltip: l10n.uploadsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => viewModel.removePhoto(photo.id).ignore(),
          ),
        ],
      ),
    );
  }
}
