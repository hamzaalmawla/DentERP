import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/db/tables.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_state_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../sensor/view/sensor_images_view.dart';
import '../model/step_draft.dart';
import '../viewmodel/step_submit_view_model.dart';
import 'case_view.dart';
import 'step_summary.dart';

/// Step submit (ST-09, ST-11, US-06): the note, the photos and X-rays from the camera or
/// the gallery, and "Send for approval", which waits until every image is uploaded. A
/// returned step shows the supervisor's comment and is sent again. A step already sent or
/// approved is read-only.
class StepSubmitView extends ConsumerWidget {
  const StepSubmitView({super.key, required this.caseId, required this.stepId});

  final int caseId;
  final int stepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = stepSubmitViewModelProvider((
      caseId: caseId,
      stepId: stepId,
    ));
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final value = state.value;
    final draft = value?.draft;
    return Scaffold(
      appBar: AppBar(title: CaseTitle(file: value?.file)),
      body: switch (state) {
        _ when value != null && draft != null => Column(
          children: [
            PatientAlertBanner(alerts: value.file.patient?.alerts ?? const []),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                children: [
                  CaseHeader(file: value.file),
                  const SizedBox(height: AppSpacing.sm),
                  _Panel(
                    children: [
                      StepSummary(step: draft.step),
                      if (draft.step.mediaIds.isNotEmpty)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: AppSpacing.sm,
                          ),
                          child: Text(
                            l10n.casesFilesSent(draft.step.mediaIds.length),
                          ),
                        ),
                    ],
                  ),
                  if (draft.canEdit)
                    _StepForm(state: value, draft: draft, viewModel: viewModel)
                  else
                    _SentNote(note: draft.step.note),
                ],
              ),
            ),
          ],
        ),
        _ when value != null => EmptyState(message: l10n.casesStepNotFound),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('case.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.casesLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: value != null && (draft?.canEdit ?? false)
          ? _SubmitBar(state: value, draft: draft!, viewModel: viewModel)
          : null,
    );
  }
}

/// A white card around one part of the screen.
class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsetsDirectional.zero,
    child: Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// The note of a step that cannot be changed now.
class _SentNote extends StatelessWidget {
  const _SentNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.casesNote),
        _Panel(children: [Text(note.trim().isEmpty ? l10n.casesNoNote : note)]),
      ],
    );
  }
}

class _StepForm extends StatefulWidget {
  const _StepForm({
    required this.state,
    required this.draft,
    required this.viewModel,
  });

  final StepSubmitState state;
  final StepDraft draft;
  final StepSubmitViewModel viewModel;

  @override
  State<_StepForm> createState() => _StepFormState();
}

class _StepFormState extends State<_StepForm> {
  late final _note = TextEditingController(text: widget.draft.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _add(Future<StepPhotoPick> Function() add) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = switch (await add()) {
      StepPhotoPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
      StepPhotoPick.tooLarge => l10n.uploadsTooLarge,
      StepPhotoPick.added ||
      StepPhotoPick.cancelled ||
      StepPhotoPick.notAllowed => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = widget.state.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('case.note'),
          controller: _note,
          enabled: !busy,
          minLines: 2,
          maxLines: 6,
          maxLength: stepNoteMaxLength,
          decoration: InputDecoration(labelText: l10n.casesNote),
          onChanged: widget.viewModel.setNote,
        ),
        for (final (kind, title) in [
          (UploadKind.photo, l10n.casesPhotos),
          (UploadKind.xray, l10n.casesXrays),
        ]) ...[
          SectionHeader(title: title),
          _Panel(
            children: [
              for (final item in widget.draft.uploadsOf(kind))
                _UploadTile(item: item, busy: busy, viewModel: widget.viewModel),
              if (kind == UploadKind.xray)
                for (final mediaId in widget.draft.sensorXrays)
                  _SensorXrayTile(
                    mediaId: mediaId,
                    onRemove: busy
                        ? null
                        : () => widget.viewModel.removeSensorXray(mediaId),
                  ),
              OutlinedButton.icon(
                key: ValueKey('case.${kind.name}.camera'),
                onPressed: busy
                    ? null
                    : () => _add(
                        () => widget.viewModel.addPhoto(kind, MediaSource.camera),
                      ).ignore(),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.uploadsTakePhoto),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: ValueKey('case.${kind.name}.gallery'),
                onPressed: busy
                    ? null
                    : () => _add(
                        () => widget.viewModel.addPhoto(kind, MediaSource.gallery),
                      ).ignore(),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.uploadsChooseFromGallery),
              ),
              if (kind == UploadKind.xray) ...[
                const SizedBox(height: AppSpacing.sm),
                SensorImagesButton(
                  key: const ValueKey('case.xray.sensor'),
                  enabled: !busy,
                  patientId: widget.state.file.caseRecord.patientId,
                  onTaken: widget.viewModel.attachXray,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// One image with its upload state; retry when it failed, and remove.
class _UploadTile extends StatelessWidget {
  const _UploadTile({
    required this.item,
    required this.busy,
    required this.viewModel,
  });

  final UploadItem item;
  final bool busy;
  final StepSubmitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      key: ValueKey('case.upload.${item.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: Icon(switch (item.state) {
        UploadState.failed => Icons.error_outline,
        UploadState.uploaded => Icons.cloud_done_outlined,
        UploadState.pending ||
        UploadState.uploading => Icons.cloud_upload_outlined,
      }, color: item.isFailed ? error : null),
      title: Text(uploadStateLabel(l10n, item.state)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.isFailed)
            IconButton(
              key: ValueKey('case.upload.${item.id}.retry'),
              tooltip: l10n.uploadsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => viewModel.retryPhoto(item.id).ignore(),
            ),
          IconButton(
            key: ValueKey('case.upload.${item.id}.remove'),
            tooltip: l10n.uploadsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: busy
                ? null
                : () => viewModel.removePhoto(item.id).ignore(),
          ),
        ],
      ),
    );
  }
}

/// An X-ray taken from the sensor images: the server has it already.
class _SensorXrayTile extends StatelessWidget {
  const _SensorXrayTile({required this.mediaId, required this.onRemove});

  final int mediaId;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: ValueKey('case.sensorXray.$mediaId'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: const Icon(Icons.cloud_done_outlined),
      title: Text(l10n.uploadsUploaded),
      trailing: IconButton(
        key: ValueKey('case.sensorXray.$mediaId.remove'),
        tooltip: l10n.uploadsRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}

/// "Send for approval", with what it still waits for.
class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.state,
    required this.draft,
    required this.viewModel,
  });

  final StepSubmitState state;
  final StepDraft draft;
  final StepSubmitViewModel viewModel;

  Future<void> _submit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await viewModel.submit();
    final message = switch (outcome) {
      StepSubmitDone() => l10n.casesSubmitted,
      StepSubmitFailed(:final error) => error.localizedMessage(l10n),
      StepSubmitNotReady() || StepSubmitBusy() => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    if (outcome is StepSubmitDone && context.mounted) {
      Navigator.of(context).maybePop().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final problems = draft.problems;
    return BottomActionBar(
      children: [
        if (draft.earlierStepWaiting) Text(l10n.casesEarlierSteps),
        if (problems.contains(StepProblem.uploadWaiting))
          Row(
            key: const ValueKey('case.waitingToUpload'),
            children: [
              const Icon(Icons.cloud_upload_outlined, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.uploadsWaiting),
            ],
          ),
        if (problems.contains(StepProblem.uploadFailed))
          Text(
            l10n.casesUploadFailedHint,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        if (problems.contains(StepProblem.photoMissing))
          Text(l10n.casesPhotoMissing),
        if (problems.contains(StepProblem.xrayMissing))
          Text(l10n.casesXrayMissing),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          key: const ValueKey('case.submit'),
          icon: state.busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(
            draft.isReturned ? l10n.casesResubmit : l10n.casesSubmit,
          ),
          onPressed: state.canSubmit
              ? () => _submit(context).ignore()
              : null,
        ),
      ],
    );
  }
}
