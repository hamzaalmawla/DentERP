import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_state_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sensor/view/sensor_images_view.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_providers.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';

/// Part 6: the X-rays and what they show. The images go through the upload queue. The student can go
/// on while an image uploads; submitting waits for it.
class XraysStep extends StatelessWidget {
  const XraysStep({super.key, required this.state, required this.viewModel, required this.onNext});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  Future<void> _add(BuildContext context, Future<XrayPick> Function() add) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = switch (await add()) {
      XrayPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
      XrayPick.tooLarge => l10n.uploadsTooLarge,
      XrayPick.added || XrayPick.cancelled => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uploaded = state.form.xrayMediaIds;
    final empty = uploaded.isEmpty && state.queued.isEmpty && !state.addingXray;
    Widget pick(String key, MediaSource source, IconData icon, String label) => OutlinedButton.icon(
      key: ValueKey(key),
      onPressed: state.addingXray
          ? null
          : () => _add(context, () => viewModel.addXray(source)).ignore(),
      icon: Icon(icon),
      label: Text(label),
    );
    return PartPage(
      actions: [NextButton(state: state, onNext: onNext, skip: !state.isFilled(WizardStep.xrays))],
      child: StepBody(
        children: [
          StepQuestion(l10n.diagnosisXraysTitle),
          if (empty) StepHint(l10n.diagnosisXrayNone),
          for (final problem in state.shownProblemsOf(WizardStep.xrays)) ProblemText(problem),
          for (final (i, mediaId) in uploaded.indexed)
            _UploadedXray(
              mediaId: mediaId,
              number: i + 1,
              onRemove: () => viewModel.removeXray(mediaId),
            ),
          for (final (i, item) in state.queued.indexed)
            _QueuedXray(item: item, number: uploaded.length + i + 1, viewModel: viewModel),
          if (state.addingXray)
            ListTile(
              key: const ValueKey('diagnosis.xray.adding'),
              contentPadding: EdgeInsetsDirectional.zero,
              leading: const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text(l10n.diagnosisXrayAdding),
            ),
          const SizedBox(height: AppSpacing.sm),
          pick(
            'diagnosis.xray.camera',
            MediaSource.camera,
            Icons.photo_camera_outlined,
            l10n.uploadsTakePhoto,
          ),
          const SizedBox(height: AppSpacing.sm),
          pick(
            'diagnosis.xray.gallery',
            MediaSource.gallery,
            Icons.photo_library_outlined,
            l10n.uploadsChooseFromGallery,
          ),
          const SizedBox(height: AppSpacing.sm),
          SensorImagesButton(
            key: const ValueKey('diagnosis.xray.sensor'),
            enabled: !state.addingXray,
            patientId: state.form.patientId,
            onTaken: viewModel.attachXray,
          ),
          const SizedBox(height: AppSpacing.lg),
          FormTextField(
            key: const ValueKey('diagnosis.xrayFindings'),
            label: l10n.diagnosisXrayFindingsLabel,
            text: state.form.xrayFindings,
            onChanged: viewModel.setXrayFindings,
            maxLength: sectionTextMaxLength,
            minLines: 2,
            maxLines: 8,
          ),
        ],
      ),
    );
  }
}

/// An X-ray the server has, with its thumbnail.
class _UploadedXray extends ConsumerWidget {
  const _UploadedXray({required this.mediaId, required this.number, required this.onRemove});

  final int mediaId;
  final int number;
  final VoidCallback onRemove;

  static const double _size = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final links = ref.watch(diagnosisXrayLinksProvider(mediaId)).value;
    const placeholder = Icon(Icons.image_outlined);
    return ListTile(
      key: ValueKey('diagnosis.xray.$mediaId'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: SizedBox.square(
        dimension: _size,
        child: links == null
            ? placeholder
            : Image.network(
                links.thumbnailUrl ?? links.url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
      title: Text(l10n.diagnosisXrayLabel(number)),
      subtitle: Text(l10n.uploadsUploaded),
      trailing: IconButton(
        key: ValueKey('diagnosis.xray.$mediaId.remove'),
        tooltip: l10n.uploadsRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}

/// An X-ray still in the upload queue, with its state.
class _QueuedXray extends StatelessWidget {
  const _QueuedXray({required this.item, required this.number, required this.viewModel});

  final UploadItem item;
  final int number;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      key: ValueKey('diagnosis.upload.${item.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: Icon(
        item.isFailed ? Icons.error_outline : Icons.cloud_upload_outlined,
        color: item.isFailed ? error : null,
      ),
      title: Text(l10n.diagnosisXrayLabel(number)),
      subtitle: Text(
        uploadStateLabel(l10n, item.state),
        style: item.isFailed ? TextStyle(color: error) : null,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.isFailed)
            IconButton(
              key: ValueKey('diagnosis.upload.${item.id}.retry'),
              tooltip: l10n.uploadsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => viewModel.retryXray(item.id).ignore(),
            ),
          IconButton(
            key: ValueKey('diagnosis.upload.${item.id}.remove'),
            tooltip: l10n.uploadsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => viewModel.removeQueuedXray(item.id).ignore(),
          ),
        ],
      ),
    );
  }
}
