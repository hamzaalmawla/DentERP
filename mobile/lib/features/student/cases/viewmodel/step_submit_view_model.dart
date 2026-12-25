import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/db/tables.dart';
import '../../../../core/uploads/image_compressor.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../model/case_file.dart';
import '../model/step_draft.dart';
import '../model/step_photos.dart';
import 'case_view_model.dart';
import 'cases_providers.dart';

/// Which step a screen shows: the API reads a step through its case.
typedef StepRef = ({int caseId, int stepId});

/// What happened when the student asked for a photo or X-ray.
enum StepPhotoPick {
  /// Queued; it shows "waiting to upload" until sent.
  added,

  /// The picker was closed without an image.
  cancelled,

  /// The step cannot be written now.
  notAllowed,

  /// The camera is not allowed (`uploadsCameraPermissionDenied`).
  cameraDenied,

  /// The image cannot be made small enough (`uploadsTooLarge`).
  tooLarge,
}

/// The answer to a submit.
sealed class StepSubmitOutcome {
  const StepSubmitOutcome();
}

/// The step is waiting for approval.
final class StepSubmitDone extends StepSubmitOutcome {
  const StepSubmitDone();
}

/// Something is missing or not uploaded, or the step cannot be sent; nothing was sent.
final class StepSubmitNotReady extends StepSubmitOutcome {
  const StepSubmitNotReady();
}

/// A submit is on its way already.
final class StepSubmitBusy extends StepSubmitOutcome {
  const StepSubmitBusy();
}

/// The API refused the step, or could not be reached.
final class StepSubmitFailed extends StepSubmitOutcome {
  const StepSubmitFailed(this.error);

  final ApiError error;
}

/// The case, the step being prepared (null when the case has no such step) and whether it
/// is being sent.
class StepSubmitState {
  const StepSubmitState({
    required this.file,
    required this.draft,
    this.busy = false,
  });

  final CaseFile file;
  final StepDraft? draft;
  final bool busy;

  bool get canSubmit => !busy && (draft?.canSubmit ?? false);
}

/// Step submit (ST-09, ST-11, US-06): the note, the photos and X-rays through the upload
/// queue, and sending the step once all of them are uploaded. A returned step is sent
/// again the same way.
class StepSubmitViewModel extends AsyncNotifier<StepSubmitState> {
  StepSubmitViewModel(this.stepRef);

  final StepRef stepRef;

  StreamSubscription<List<UploadItem>>? _uploads;
  List<UploadItem> _queued = const [];

  /// The note as typed; null until the student changes it, so it starts from the step's.
  String? _note;

  @override
  Future<StepSubmitState> build() async {
    ref.onDispose(() => _uploads?.cancel());
    _uploads?.cancel().ignore();
    _uploads = ref
        .read(stepPhotosProvider)
        .watch(stepRef.stepId)
        .listen(_onUploads);
    final photos = ref.read(stepPhotosProvider);
    final file = await ref.watch(caseViewModelProvider(stepRef.caseId).future);
    // What the step has on the server was submitted, also when that answer was lost.
    photos.release(file.step(stepRef.stepId)?.mediaIds ?? const []).ignore();
    return _stateOf(file, busy: state.value?.busy ?? false);
  }

  StepSubmitState _stateOf(CaseFile file, {required bool busy}) {
    final step = file.step(stepRef.stepId);
    if (step == null) return StepSubmitState(file: file, draft: null);
    final dropped = ref.read(droppedStepPhotosProvider);
    return StepSubmitState(
      file: file,
      draft: StepDraft.from(
        file: file,
        step: step,
        note: _note ?? step.note,
        uploads: [
          for (final item in _queued)
            if (!dropped.contains(item.id)) item,
        ],
      ),
      busy: busy,
    );
  }

  /// Draws the state again after a change of the note, the images or [busy].
  void _update({bool? busy}) {
    final s = state.value;
    if (s != null) state = AsyncData(_stateOf(s.file, busy: busy ?? s.busy));
  }

  void _onUploads(List<UploadItem> items) {
    _queued = items;
    _update();
  }

  /// Loads the case again after a failure.
  Future<void> refresh() =>
      ref.read(caseViewModelProvider(stepRef.caseId).notifier).refresh();

  void setNote(String note) {
    _note = note;
    _update();
  }

  /// Takes or chooses an image of [kind] and queues it for the step's patient.
  Future<StepPhotoPick> addPhoto(UploadKind kind, MediaSource source) => _add(
    (photos, patientId) => photos.pick(
      stepId: stepRef.stepId,
      patientId: patientId,
      kind: kind,
      source: source,
    ),
  );

  /// Queues an image of the X-ray sensor for the step's patient (ST-16).
  Future<StepPhotoPick> attachXray(Uint8List bytes) => _add(
    (photos, patientId) => photos.attachXray(
      bytes,
      stepId: stepRef.stepId,
      patientId: patientId,
    ),
  );

  Future<StepPhotoPick> _add(
    Future<UploadItem?> Function(StepPhotos photos, int patientId) add,
  ) async {
    final s = state.value;
    if (s == null || s.busy || !(s.draft?.canEdit ?? false)) {
      return StepPhotoPick.notAllowed;
    }
    try {
      final item = await add(
        ref.read(stepPhotosProvider),
        s.file.caseRecord.patientId,
      );
      return item == null ? StepPhotoPick.cancelled : StepPhotoPick.added;
    } on CameraPermissionDeniedException {
      return StepPhotoPick.cameraDenied;
    } on ImageCompressionException {
      return StepPhotoPick.tooLarge;
    }
  }

  /// Sends a failed image again.
  Future<void> retryPhoto(int id) => ref.read(stepPhotosProvider).retry(id);

  /// Takes image [id] off the step.
  Future<void> removePhoto(int id) async {
    if (state.value?.busy ?? true) return;
    ref.read(droppedStepPhotosProvider).add(id);
    _update();
    await ref.read(stepPhotosProvider).remove(id);
  }

  /// Sends the step for approval once every image is uploaded and the required ones are
  /// there. When the step or the case moved meanwhile (409, or gone), the case is loaded
  /// again: a first answer lost on a weak network shows as "waiting for approval".
  Future<StepSubmitOutcome> submit() async {
    final s = state.value;
    if (s != null && s.busy) return const StepSubmitBusy();
    final draft = s?.draft;
    if (draft == null || !draft.canSubmit) return const StepSubmitNotReady();
    _update(busy: true);
    // Read before the wait: when the answer comes this screen may be closed, with the case
    // still open under it.
    final caseViewModel = ref.read(
      caseViewModelProvider(stepRef.caseId).notifier,
    );
    final photos = ref.read(stepPhotosProvider);
    final request = draft.toRequest();
    try {
      final sent = await ref
          .read(casesRepositoryProvider)
          .submitStep(stepRef.stepId, request);
      photos.release(request.mediaIds ?? const []).ignore();
      caseViewModel.replaceStep(sent);
      if (!ref.mounted) return const StepSubmitDone();
      _note = null;
      final file = ref.read(caseViewModelProvider(stepRef.caseId)).value;
      state = AsyncData(_stateOf(file ?? s!.file, busy: false));
      return const StepSubmitDone();
    } on ApiError catch (error) {
      if (ref.mounted) _update(busy: false);
      if (error.statusCode == 409 || error.statusCode == 404) {
        await caseViewModel.refresh();
      }
      return StepSubmitFailed(error);
    }
  }
}

final stepSubmitViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<StepSubmitViewModel, StepSubmitState, StepRef>(
      StepSubmitViewModel.new,
      retry: noCasesRetry,
    );
