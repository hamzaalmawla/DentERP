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
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/fault_report.dart';
import '../viewmodel/report_fault_view_model.dart';

/// Report a chair fault (SV-13): the supervisor picks a chair, the kind of fault, writes
/// what is wrong and may take a photo. Sending opens a ticket; a blocking fault takes the
/// chair out of service and the technicians are told.
class ReportFaultView extends ConsumerStatefulWidget {
  const ReportFaultView({super.key});

  @override
  ConsumerState<ReportFaultView> createState() => _ReportFaultViewState();
}

class _ReportFaultViewState extends ConsumerState<ReportFaultView> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  ReportFaultViewModel get _viewModel =>
      ref.read(reportFaultViewModelProvider.notifier);

  Future<void> _addPhoto(MediaSource source) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await _viewModel.addPhoto(source);
    final message = switch (result) {
      PhotoPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
      PhotoPick.tooLarge => l10n.uploadsTooLarge,
      PhotoPick.added || PhotoPick.cancelled || PhotoPick.full => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final outcome = await _viewModel.submit();
    switch (outcome) {
      case ReportFaultSent(:final ticket):
        _note.clear();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              ticket.blocksChair
                  ? l10n.reportFaultSentBlocking(ticket.id)
                  : l10n.reportFaultSent(ticket.id),
            ),
          ),
        );
      case ReportFaultFailed(:final error):
        messenger.showSnackBar(
          SnackBar(content: Text(error.localizedMessage(l10n))),
        );
      case ReportFaultInvalid() || ReportFaultBusy():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(reportFaultViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportFaultTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('reportFault.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.reportFaultLoadFailed,
          onRetry: () => _viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) when value.clinics.isEmpty => EmptyState(
          key: const ValueKey('reportFault.clinics.empty'),
          message: l10n.reportFaultClinicsEmpty,
          icon: Icons.domain_disabled_outlined,
        ),
        AsyncData(:final value) => _Form(
          state: value,
          note: _note,
          onAddPhoto: _addPhoto,
          onSend: _send,
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _Form extends ConsumerWidget {
  const _Form({
    required this.state,
    required this.note,
    required this.onAddPhoto,
    required this.onSend,
  });

  final ReportFaultState state;
  final TextEditingController note;
  final void Function(MediaSource source) onAddPhoto;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(reportFaultViewModelProvider.notifier);
    final problems = state.shownProblems;
    final draft = state.draft;
    final errorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.error,
    );

    Widget heading(String text) => Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.md,
        bottom: AppSpacing.sm,
      ),
      child: Text(text, style: theme.textTheme.titleSmall),
    );

    Widget problem(String key, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Text(text, key: ValueKey(key), style: errorStyle),
    );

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
                        key: ValueKey('reportFault.clinic.${clinic.id}'),
                        label: Text(
                          l10n.reportFaultClinicLabel(
                            clinic.number,
                            clinic.name,
                          ),
                        ),
                        selected: clinic.id == draft.clinicId,
                        onSelected: (_) => viewModel.selectClinic(clinic.id),
                      ),
                  ],
                ),
              heading(l10n.reportFaultChairHeading),
              if (draft.clinicId == null)
                Text(
                  l10n.reportFaultChooseClinic,
                  key: const ValueKey('reportFault.chooseClinic'),
                )
              else if (state.chairs.isEmpty)
                Text(
                  l10n.reportFaultNoChairs,
                  key: const ValueKey('reportFault.noChairs'),
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final chair in state.chairs)
                      ChoiceChip(
                        key: ValueKey('reportFault.chair.${chair.id}'),
                        avatar: chair.status == ChairStatus.outOfService
                            ? const Icon(Icons.build_circle_outlined)
                            : null,
                        label: Text(
                          chair.status == ChairStatus.outOfService
                              ? l10n.reportFaultChairOutOfService(chair.number)
                              : l10n.reportFaultChairLabel(chair.number),
                        ),
                        selected: chair.id == draft.chairId,
                        onSelected: (_) => viewModel.selectChair(chair.id),
                      ),
                  ],
                ),
              if (problems.contains(FaultProblem.chair))
                problem(
                  'reportFault.problem.chair',
                  l10n.reportFaultChairRequired,
                ),
              heading(l10n.reportFaultCategoryHeading),
              if (state.categories.isEmpty)
                Text(
                  l10n.reportFaultNoCategories,
                  key: const ValueKey('reportFault.noCategories'),
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final category in state.categories)
                      ChoiceChip(
                        key: ValueKey('reportFault.category.${category.id}'),
                        label: Text(category.name),
                        selected: category.id == draft.categoryId,
                        onSelected: (_) =>
                            viewModel.selectCategory(category.id),
                      ),
                  ],
                ),
              if (state.category?.blocksChair ?? false)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: theme.colorScheme.tertiary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.reportFaultCategoryBlocks,
                          key: const ValueKey('reportFault.blocks'),
                        ),
                      ),
                    ],
                  ),
                ),
              if (problems.contains(FaultProblem.category))
                problem(
                  'reportFault.problem.category',
                  l10n.reportFaultCategoryRequired,
                ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey('reportFault.note'),
                controller: note,
                onChanged: viewModel.setNote,
                minLines: 3,
                maxLines: 6,
                maxLength: faultNoteMaxLength,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  labelText: l10n.reportFaultNoteLabel,
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(FaultProblem.note)
                      ? l10n.reportFaultNoteRequired
                      : null,
                ),
              ),
              heading(l10n.reportFaultPhotoHeading),
              if (state.hasRestoredPhoto)
                const RestoredPhotoNote(key: ValueKey('reportFault.restored')),
              for (final photo in draft.photos) _PhotoTile(photo: photo),
              if (draft.canAddPhoto)
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('reportFault.camera'),
                      onPressed: () => onAddPhoto(MediaSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.uploadsTakePhoto),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('reportFault.gallery'),
                      onPressed: () => onAddPhoto(MediaSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.uploadsChooseFromGallery),
                    ),
                  ],
                ),
              if (problems.contains(FaultProblem.photoWaiting))
                problem(
                  'reportFault.problem.photoWaiting',
                  l10n.reportFaultPhotoWaiting,
                ),
              if (problems.contains(FaultProblem.photoFailed))
                problem(
                  'reportFault.problem.photoFailed',
                  l10n.reportFaultPhotoFailed,
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: FilledButton.icon(
              key: const ValueKey('reportFault.send'),
              onPressed: state.submitting ? null : onSend,
              icon: state.submitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(l10n.reportFaultSend),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoTile extends ConsumerWidget {
  const _PhotoTile({required this.photo});

  final UploadItem photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = ref.read(reportFaultViewModelProvider.notifier);
    return ListTile(
      key: ValueKey('reportFault.photo.${photo.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: Icon(
        photo.isFailed ? Icons.error_outline : Icons.photo_outlined,
        semanticLabel: l10n.reportFaultPhoto,
        color: photo.isFailed ? theme.colorScheme.error : null,
      ),
      title: Text(uploadStateLabel(l10n, photo.state)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photo.isFailed)
            IconButton(
              key: ValueKey('reportFault.photo.${photo.id}.retry'),
              tooltip: l10n.uploadsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => viewModel.retryPhoto(photo.id).ignore(),
            ),
          IconButton(
            key: ValueKey('reportFault.photo.${photo.id}.remove'),
            tooltip: l10n.uploadsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => viewModel.removePhoto(photo.id).ignore(),
          ),
        ],
      ),
    );
  }
}
