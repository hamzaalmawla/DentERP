import '../../../../core/db/tables.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import 'case_file.dart';

/// Longest note the API takes with a step.
const stepNoteMaxLength = 2000;

/// Why a step cannot be sent yet.
enum StepProblem {
  /// An image is waiting to upload or being uploaded.
  uploadWaiting,

  /// The server refused an image: retry or remove it.
  uploadFailed,

  /// The step template asks for a photo.
  photoMissing,

  /// The step template asks for an X-ray.
  xrayMissing,
}

/// A step as the student prepares it (ST-09): the note, and the photos and X-rays that go
/// with it once uploaded.
class StepDraft {
  const StepDraft({
    required this.step,
    required this.note,
    required this.uploads,
    this.sensorXrays = const [],
    required this.caseOpen,
    required this.earlierStepWaiting,
  });

  /// [uploads] is everything the queue holds for the step, [sensorXrays] what was taken for
  /// it from the sensor images; the images the step already has on the server are left out.
  factory StepDraft.from({
    required CaseFile file,
    required CaseStep step,
    required String note,
    required List<UploadItem> uploads,
    List<int> sensorXrays = const [],
  }) => StepDraft(
    step: step,
    note: note,
    uploads: List.unmodifiable([
      for (final item in uploads)
        if (!step.mediaIds.contains(item.mediaId)) item,
    ]),
    sensorXrays: List.unmodifiable([
      for (final id in sensorXrays)
        if (!step.mediaIds.contains(id)) id,
    ]),
    caseOpen: file.isOpen,
    earlierStepWaiting: file.earlierStepWaiting(step),
  );

  final CaseStep step;
  final String note;

  /// The images added since the step was last sent.
  final List<UploadItem> uploads;

  /// The media ids of the X-rays taken from the sensor images since then (ST-16).
  final List<int> sensorXrays;

  final bool caseOpen;

  /// See [CaseFile.earlierStepWaiting].
  final bool earlierStepWaiting;

  bool get isReturned => step.status == StepStatus.returned;

  /// Only a pending or returned step of an open case can be written and sent.
  bool get canEdit =>
      caseOpen && (step.status == StepStatus.pending || isReturned);

  List<UploadItem> uploadsOf(UploadKind kind) =>
      uploads.where((u) => u.kind == kind).toList(growable: false);

  /// The template asks for an image of [kind].
  bool requires(UploadKind kind) => switch (kind) {
    UploadKind.photo => step.photoRequired,
    UploadKind.xray => step.xrayRequired,
  };

  /// A required image not added yet. A returned step was already sent with what its
  /// template asks for, and the server keeps those files on it.
  bool _misses(UploadKind kind) =>
      requires(kind) &&
      !isReturned &&
      !uploads.any((u) => u.kind == kind) &&
      !(kind == UploadKind.xray && sensorXrays.isNotEmpty);

  /// What keeps the step from being sent (US-06): every image is uploaded first, and the
  /// required ones are there.
  Set<StepProblem> get problems => {
    if (uploads.any((u) => u.isWaiting)) StepProblem.uploadWaiting,
    if (uploads.any((u) => u.isFailed)) StepProblem.uploadFailed,
    if (_misses(UploadKind.photo)) StepProblem.photoMissing,
    if (_misses(UploadKind.xray)) StepProblem.xrayMissing,
  };

  bool get canSubmit => canEdit && problems.isEmpty;

  /// The body of the submit, with the media ids of the new images.
  StepSubmitRequest toRequest() => StepSubmitRequest(
    note: note.trim(),
    mediaIds: [for (final item in uploads) ?item.mediaId, ...sensorXrays],
  );
}
