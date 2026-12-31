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
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../sensor/view/sensor_images_view.dart';
import '../model/step_draft.dart';
import '../viewmodel/step_submit_view_model.dart';
import 'case_labels.dart';

/// One step of a case (ST-09, ST-11, US-06): the images it needs, a note and one button to
/// send it, which waits until every image is uploaded. A returned step shows the
/// supervisor's comment and is sent again. A step already sent or approved is read-only.
class StepSubmitView extends ConsumerWidget {
  const StepSubmitView({super.key, required this.caseId, required this.stepId});

  final int caseId;
  final int stepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = stepSubmitViewModelProvider((caseId: caseId, stepId: stepId));
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final value = state.value;
    final draft = value?.draft;
    final title = draft == null ? l10n.casesTitle : l10n.stepName(draft.step);
    final titleLines = AppBarTitle.linesFor(context, title);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppBarTitle.toolbarHeightFor(context, titleLines),
        title: value == null
            ? Text(title)
            : AppBarTitle(
                title: title,
                subtitle: l10n.stepSubtitle(value.file),
                titleLines: titleLines,
              ),
      ),
      body: switch (state) {
        _ when value != null && draft != null => Column(
          children: [
            PatientAlertBanner(alerts: value.file.patient?.alerts ?? const []),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                children: draft.canEdit
                    ? [_StepForm(state: value, draft: draft, viewModel: viewModel)]
                    : _sent(context, draft.step),
              ),
            ),
          ],
        ),
        _ when value != null => EmptyState(message: l10n.casesStepNotFound),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('case.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.casesLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: value != null && (draft?.canEdit ?? false)
          ? _SubmitBar(state: value, draft: draft!, viewModel: viewModel)
          : null,
    );
  }

  /// A step that cannot be changed now: what became of it and what was sent.
  static List<Widget> _sent(BuildContext context, CaseStep step) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final note = step.note.trim();
    final decided = [?l10n.stepGrade(step), ?l10n.stepSupervisor(step)].join('\n');
    return [
      switch (step.status) {
        StepStatus.approved => InfoBox(
          text: decided.isEmpty ? l10n.casesStepApproved : decided,
          icon: Icons.check,
          tone: StatusTone.success,
        ),
        StepStatus.submitted => InfoBox(text: l10n.casesStepSubmitted),
        StepStatus.returned => InfoBox(
          text: l10n.casesStepReturned,
          icon: Icons.undo,
          tone: StatusTone.danger,
        ),
        StepStatus.pending || StepStatus.unknown => InfoBox(
          text: l10n.casesStepPending,
          icon: Icons.info_outline,
          tone: StatusTone.neutral,
        ),
      },
      if (step.comment.trim().isNotEmpty) ...[
        SectionHeader(title: l10n.casesSupervisorComment),
        Text(step.comment.trim(), style: text.bodyLarge),
      ],
      SectionHeader(title: l10n.casesNoteSent),
      Text(
        note.isEmpty ? l10n.casesNoNote : note,
        style: text.bodyLarge?.copyWith(color: note.isEmpty ? AppColors.outline : null),
      ),
      if (step.mediaIds.isNotEmpty)
        Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
          child: Text(l10n.casesFilesSent(step.mediaIds.length)),
        ),
    ];
  }
}

class _StepForm extends StatefulWidget {
  const _StepForm({required this.state, required this.draft, required this.viewModel});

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

  Future<void> _add(UploadKind kind, MediaSource source) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = switch (await widget.viewModel.addPhoto(kind, source)) {
      StepPhotoPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
      StepPhotoPick.tooLarge => l10n.uploadsTooLarge,
      StepPhotoPick.added || StepPhotoPick.cancelled || StepPhotoPick.notAllowed => null,
    };
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Where the image of [kind] comes from.
  void _chooseSource(UploadKind kind) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) {
        Widget source(String key, IconData icon, String label, MediaSource source) =>
            OutlinedButton.icon(
              key: ValueKey('case.${kind.name}.$key'),
              onPressed: () {
                Navigator.of(sheet).pop();
                _add(kind, source).ignore();
              },
              icon: Icon(icon),
              label: Text(label),
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(_addLabel(l10n, kind), style: Theme.of(sheet).textTheme.titleLarge),
                source(
                  'camera',
                  Icons.photo_camera_outlined,
                  l10n.uploadsTakePhoto,
                  MediaSource.camera,
                ),
                source(
                  'gallery',
                  Icons.photo_library_outlined,
                  l10n.uploadsChooseFromGallery,
                  MediaSource.gallery,
                ),
                if (kind == UploadKind.xray)
                  SensorImagesButton(
                    key: const ValueKey('case.xray.sensor'),
                    enabled: true,
                    patientId: widget.state.file.caseRecord.patientId,
                    onTaken: (mediaId) {
                      widget.viewModel.attachXray(mediaId);
                      if (sheet.mounted) Navigator.of(sheet).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    ).ignore();
  }

  static String _addLabel(AppLocalizations l10n, UploadKind kind) => switch (kind) {
    UploadKind.photo => l10n.casesAddPhoto,
    UploadKind.xray => l10n.casesAddXray,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = widget.draft;
    final busy = widget.state.busy;
    final comment = draft.step.comment.trim();
    const gap = SizedBox(height: AppSpacing.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (comment.isNotEmpty) ...[
          SupervisorNote(title: l10n.casesSupervisorComment, text: comment),
          if (l10n.stepSupervisor(draft.step) case final name?)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
              child: Text(name),
            ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (draft.earlierStepWaiting) ...[
          InfoBox(text: l10n.casesEarlierSteps),
          const SizedBox(height: AppSpacing.md),
        ],
        if (draft.step.mediaIds.isNotEmpty) ...[
          Text(l10n.casesFilesSent(draft.step.mediaIds.length)),
          gap,
        ],
        for (final item in draft.uploads)
          _UploadTile(item: item, busy: busy, viewModel: widget.viewModel),
        for (final mediaId in draft.sensorXrays)
          _SensorXrayTile(
            mediaId: mediaId,
            onRemove: busy ? null : () => widget.viewModel.removeSensorXray(mediaId),
          ),
        // What the step asks for comes first.
        for (final kind in [
          ...UploadKind.values.where(draft.requires),
          ...UploadKind.values.where((kind) => !draft.requires(kind)),
        ]) ...[
          OutlinedButton.icon(
            key: ValueKey('case.${kind.name}.add'),
            onPressed: busy ? null : () => _chooseSource(kind),
            icon: Icon(
              kind == UploadKind.photo ? Icons.add_a_photo_outlined : Icons.image_search_outlined,
            ),
            label: Text(_addLabel(l10n, kind)),
          ),
          gap,
        ],
        gap,
        TextField(
          key: const ValueKey('case.note'),
          controller: _note,
          enabled: !busy,
          minLines: 3,
          maxLines: 6,
          maxLength: stepNoteMaxLength,
          decoration: InputDecoration(
            labelText: l10n.casesNote,
            alignLabelWithHint: true,
            counterText: '',
          ),
          onChanged: widget.viewModel.setNote,
        ),
      ],
    );
  }
}

String _kindLabel(AppLocalizations l10n, UploadKind kind) => switch (kind) {
  UploadKind.photo => l10n.casesPhoto,
  UploadKind.xray => l10n.casesXray,
};

/// One image with its upload state; retry when it failed, and remove.
class _UploadTile extends StatelessWidget {
  const _UploadTile({required this.item, required this.busy, required this.viewModel});

  final UploadItem item;
  final bool busy;
  final StepSubmitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: ValueKey('case.upload.${item.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: LeadTile(
        icon: switch (item.state) {
          UploadState.failed => Icons.error_outline,
          UploadState.uploaded => Icons.check,
          UploadState.pending || UploadState.uploading => Icons.cloud_upload_outlined,
        },
        danger: item.isFailed,
      ),
      title: Text(_kindLabel(l10n, item.kind)),
      subtitle: Text(
        uploadStateLabel(l10n, item.state),
        style: item.isFailed ? const TextStyle(color: AppColors.error) : null,
      ),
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
            onPressed: busy ? null : () => viewModel.removePhoto(item.id).ignore(),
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
      leading: const LeadTile(icon: Icons.check),
      title: Text(l10n.casesXray),
      subtitle: Text(l10n.uploadsUploaded),
      trailing: IconButton(
        key: ValueKey('case.sensorXray.$mediaId.remove'),
        tooltip: l10n.uploadsRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}

/// "Send to the supervisor", with what it still waits for.
class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.state, required this.draft, required this.viewModel});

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
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
    if (outcome is StepSubmitDone && context.mounted) {
      Navigator.of(context).maybePop().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.outline);
    final problems = draft.problems;
    return BottomActionBar(
      children: [
        if (problems.contains(StepProblem.uploadWaiting))
          Text(l10n.uploadsWaiting, key: const ValueKey('case.waitingToUpload'), style: muted),
        if (problems.contains(StepProblem.uploadFailed))
          Text(l10n.casesUploadFailedHint, style: muted?.copyWith(color: AppColors.error)),
        if (problems.contains(StepProblem.photoMissing)) Text(l10n.casesPhotoMissing, style: muted),
        if (problems.contains(StepProblem.xrayMissing)) Text(l10n.casesXrayMissing, style: muted),
        if (problems.isNotEmpty) const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          key: const ValueKey('case.submit'),
          icon: state.busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(draft.isReturned ? l10n.casesResubmit : l10n.casesSubmit),
          onPressed: state.canSubmit ? () => _submit(context).ignore() : null,
        ),
      ],
    );
  }
}
