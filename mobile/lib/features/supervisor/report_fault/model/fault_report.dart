import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/maintenance.dart';

/// The longest note the API takes (`TicketCreateRequest.description`).
const faultNoteMaxLength = 2000;

/// How many photos one report takes: SV-13 asks for "a photo". To be confirmed with the
/// clinic whether more are useful.
const maxFaultPhotos = 1;

/// What stops a fault report from being sent.
enum FaultProblem {
  /// No chair is chosen.
  chair,

  /// No fault category is chosen.
  category,

  /// The note is empty (SV-13: a fault needs a note).
  note,

  /// A photo has not reached the server yet ("waiting to upload").
  photoWaiting,

  /// A photo failed to upload: try it again or remove it.
  photoFailed,
}

/// A fault report being filled in: a chair, a category, a note and optional photos.
class FaultDraft {
  const FaultDraft({
    this.clinicId,
    this.chairId,
    this.categoryId,
    this.note = '',
    this.photos = const [],
  });

  final int? clinicId;
  final int? chairId;
  final int? categoryId;
  final String note;

  /// The photos picked for this report, in the order they were picked.
  final List<UploadItem> photos;

  bool get canAddPhoto => photos.length < maxFaultPhotos;

  /// Everything that stops the report from being sent; empty when it can be sent.
  Set<FaultProblem> get problems => {
    if (chairId == null) FaultProblem.chair,
    if (categoryId == null) FaultProblem.category,
    if (note.trim().isEmpty) FaultProblem.note,
    if (photos.any((p) => p.isWaiting)) FaultProblem.photoWaiting,
    if (photos.any((p) => p.isFailed)) FaultProblem.photoFailed,
  };

  /// The POST /tickets/ body, with the media ids of the uploaded photos. Call it only when
  /// [problems] is empty.
  TicketCreateRequest toRequest() => TicketCreateRequest(
    chairId: chairId!,
    categoryId: categoryId,
    description: note.trim(),
    mediaIds: [
      for (final photo in photos)
        if (photo.mediaId case final id?) id,
    ],
  );

  FaultDraft copyWith({
    int? Function()? clinicId,
    int? Function()? chairId,
    int? Function()? categoryId,
    String? note,
    List<UploadItem>? photos,
  }) => FaultDraft(
    clinicId: clinicId != null ? clinicId() : this.clinicId,
    chairId: chairId != null ? chairId() : this.chairId,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    note: note ?? this.note,
    photos: photos ?? this.photos,
  );
}

/// Clinics with chairs a supervisor may report on: the diagnosis and treatment clinics
/// (labs have no chairs in release 1), numbers in numeric order when both are numbers.
List<ClinicWithChairs> faultClinics(Iterable<ClinicWithChairs> clinics) =>
    [
      for (final clinic in clinics)
        if (clinic.type == ClinicType.diagnosis || clinic.type == ClinicType.treatment) clinic,
    ]..sort((a, b) {
      final x = int.tryParse(a.number);
      final y = int.tryParse(b.number);
      final byNumber = (x != null && y != null) ? x.compareTo(y) : a.number.compareTo(b.number);
      return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
    });

/// The chairs of [clinic] by number. A chair out of service can still get another fault.
List<Chair> faultChairs(ClinicWithChairs? clinic) =>
    [...?clinic?.chairs]..sort((a, b) => a.number.compareTo(b.number));
