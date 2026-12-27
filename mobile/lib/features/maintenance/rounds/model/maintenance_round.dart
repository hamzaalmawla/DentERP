import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';

/// The longest note the API takes (`FailedCheckRequest.note`).
const roundNoteMaxLength = 2000;

/// How many photos one fault takes: MT-03 asks for "an optional photo". To be confirmed with
/// the clinic whether more are useful.
const maxRoundFaultPhotos = 1;

/// One check of a round: chair [chairId] against checklist item [itemId] (null when the
/// checklist is empty: one check per chair).
typedef CheckKey = ({int chairId, int? itemId});

/// How far a chair of the round is checked.
enum ChairMark {
  /// Not looked at yet.
  unchecked,

  /// Every checklist item is OK.
  ok,

  /// At least one checklist item failed; the others are OK.
  fault,
}

/// What stops one failed check from being sent.
enum FaultProblem {
  /// No fault category is chosen (`category_required`).
  category,

  /// The note is empty (US-18: a fault requires a note).
  note,

  /// A photo has not reached the server yet ("waiting to upload").
  photoWaiting,

  /// A photo failed to upload: try it again or remove it.
  photoFailed,
}

/// What stops the round from being sent.
enum RoundProblem {
  /// No clinic is chosen.
  clinic,

  /// The clinic has no chair to check.
  noChairs,

  /// A chair is neither OK nor faulty yet.
  unchecked,

  /// A failed check misses its category or note, or its photo is not uploaded.
  faults,
}

/// A failed check being filled in: the kind of fault, what is wrong, an optional photo.
class RoundFault {
  const RoundFault({
    required this.key,
    this.categoryId,
    this.note = '',
    this.photos = const [],
  });

  final CheckKey key;
  final int? categoryId;
  final String note;

  /// The photos picked for this fault, in the order they were picked.
  final List<UploadItem> photos;

  bool get canAddPhoto => photos.length < maxRoundFaultPhotos;

  /// Everything that stops this fault from being sent; empty when it can be sent.
  Set<FaultProblem> get problems => {
    if (categoryId == null) FaultProblem.category,
    if (note.trim().isEmpty) FaultProblem.note,
    if (photos.any((p) => p.isWaiting)) FaultProblem.photoWaiting,
    if (photos.any((p) => p.isFailed)) FaultProblem.photoFailed,
  };

  FailedCheckRequest toRequest() => FailedCheckRequest(
    chairId: key.chairId,
    itemId: key.itemId,
    note: note.trim(),
    categoryId: categoryId,
    mediaIds: [for (final photo in photos) ?photo.mediaId],
  );

  RoundFault copyWith({
    int? Function()? categoryId,
    String? note,
    List<UploadItem>? photos,
  }) => RoundFault(
    key: key,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    note: note ?? this.note,
    photos: photos ?? this.photos,
  );
}

/// A round being done: the clinic, morning or afternoon, the chairs marked OK and the
/// failed checks. Chairs neither OK nor faulty are still to be checked.
class RoundDraft {
  const RoundDraft({
    this.clinicId,
    required this.kind,
    this.okChairs = const {},
    this.faults = const [],
  });

  final int? clinicId;
  final RoundKind kind;

  /// The chairs whose every checklist item is OK.
  final Set<int> okChairs;

  /// The failed checks, in the order they were marked.
  final List<RoundFault> faults;

  /// The failed checks of chair [chairId].
  List<RoundFault> faultsOf(int chairId) => [
    for (final fault in faults)
      if (fault.key.chairId == chairId) fault,
  ];

  RoundFault? fault(CheckKey key) {
    for (final fault in faults) {
      if (fault.key == key) return fault;
    }
    return null;
  }

  ChairMark markOf(int chairId) => okChairs.contains(chairId)
      ? ChairMark.ok
      : faults.any((f) => f.key.chairId == chairId)
      ? ChairMark.fault
      : ChairMark.unchecked;

  /// Something was marked, so changing the clinic throws work away.
  bool get hasMarks => okChairs.isNotEmpty || faults.isNotEmpty;

  /// The chairs of [chairs] still to be checked.
  List<Chair> unchecked(List<Chair> chairs) => [
    for (final chair in chairs)
      if (markOf(chair.id) == ChairMark.unchecked) chair,
  ];

  /// Everything that stops the round of [chairs] from being sent; empty when it can be sent.
  Set<RoundProblem> problems(List<Chair> chairs) => {
    if (clinicId == null) RoundProblem.clinic,
    if (clinicId != null && chairs.isEmpty) RoundProblem.noChairs,
    if (unchecked(chairs).isNotEmpty) RoundProblem.unchecked,
    if (faults.any((f) => f.problems.isNotEmpty)) RoundProblem.faults,
  };

  /// The POST /rounds/ body: only the failed checks; an empty list is "all OK". Call it only
  /// when [problems] is empty.
  RoundCreateRequest toRequest() => RoundCreateRequest(
    clinicId: clinicId!,
    kind: kind,
    failed: [for (final fault in faults) fault.toRequest()],
  );

  RoundDraft copyWith({
    int? Function()? clinicId,
    RoundKind? kind,
    Set<int>? okChairs,
    List<RoundFault>? faults,
  }) => RoundDraft(
    clinicId: clinicId != null ? clinicId() : this.clinicId,
    kind: kind ?? this.kind,
    okChairs: okChairs ?? this.okChairs,
    faults: faults ?? this.faults,
  );
}

/// The round of [clinicId] and [kind] today, as far as this phone knows it.
typedef RoundSlot = ({int clinicId, RoundKind kind});

/// Clinics with chairs a technician does rounds in: the diagnosis and treatment clinics
/// (labs have no chairs in release 1), numbers in numeric order when both are numbers.
List<ClinicWithChairs> roundClinics(Iterable<ClinicWithChairs> clinics) =>
    [
      for (final clinic in clinics)
        if (clinic.type == ClinicType.diagnosis ||
            clinic.type == ClinicType.treatment)
          clinic,
    ]..sort((a, b) {
      final x = int.tryParse(a.number);
      final y = int.tryParse(b.number);
      final byNumber = (x != null && y != null)
          ? x.compareTo(y)
          : a.number.compareTo(b.number);
      return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
    });

/// The chairs of [clinic] by number. A chair out of service is checked too.
List<Chair> roundChairs(ClinicWithChairs? clinic) =>
    [...?clinic?.chairs]..sort((a, b) => a.number.compareTo(b.number));

/// Minutes since midnight of an API time (`"13:00"` or `"13:00:00"`); null when absent or
/// not a time.
int? minutesOf(String? time) {
  if (time == null) return null;
  final parts = time.split(':');
  if (parts.length < 2) return null;
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null || minutes == null) return null;
  return hours * 60 + minutes;
}

/// The hour the afternoon round starts when the lookups give no round times. To be
/// confirmed with the clinic.
const defaultAfternoonStartMinutes = 12 * 60;

/// The round a technician most likely does at [now]: the afternoon one from the start of
/// the afternoon window (`round_afternoon_start`, noon when not set), else the morning one.
RoundKind roundKindAt(DateTime now, LookupSettings settings) {
  final afternoon =
      minutesOf(settings.roundAfternoonStart) ?? defaultAfternoonStartMinutes;
  return now.hour * 60 + now.minute >= afternoon
      ? RoundKind.afternoon
      : RoundKind.morning;
}

/// The window of round [kind] as `(start, end)` API times, or null when the lookups set
/// neither.
(String?, String?)? roundWindow(RoundKind kind, LookupSettings settings) {
  final (start, end) = switch (kind) {
    RoundKind.morning => (settings.roundMorningStart, settings.roundMorningEnd),
    RoundKind.afternoon => (
      settings.roundAfternoonStart,
      settings.roundAfternoonEnd,
    ),
    RoundKind.unknown => (null, null),
  };
  return start == null && end == null ? null : (start, end);
}

/// Whether the hours of round [kind] are over at [now]. The last minute still counts, as on
/// the server.
bool roundIsOver(RoundKind kind, LookupSettings settings, DateTime now) {
  final end = roundWindow(kind, settings)?.$2;
  final minutes = end == null ? null : minutesOf(end);
  return minutes != null && now.hour * 60 + now.minute > minutes;
}

/// `"13:00:00"` as `"13:00"`.
String shortTime(String time) {
  final parts = time.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : time;
}
