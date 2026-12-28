import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/patients.dart';

/// A diagnosis clinic that has patients waiting, for the clinic filter.
class WaitingClinic {
  const WaitingClinic({
    required this.id,
    required this.number,
    required this.name,
    required this.waiting,
  });

  final int id;

  /// Empty when the clinic is not in the active clinics list.
  final String number;
  final String name;

  /// How many patients wait in this clinic.
  final int waiting;

  /// "number name", or just the id when the clinic is unknown.
  String get label {
    final text = '$number $name'.trim();
    return text.isEmpty ? '#$id' : text;
  }
}

/// The diagnosis queue (SV-03, US-10): the waiting patients in the server's order (oldest
/// first), filtered by clinic on the phone.
class DiagnosisQueue {
  const DiagnosisQueue({
    required this.entries,
    required this.clinics,
    this.clinicId,
    this.busyId,
  });

  /// Every waiting entry, whatever the filter.
  final List<QueueEntry> entries;

  /// The clinics that have waiting patients, by clinic number.
  final List<WaitingClinic> clinics;

  /// The clinic shown, or null for all of them.
  final int? clinicId;

  /// The entry being assigned or cancelled now, while its request runs; null otherwise.
  final int? busyId;

  /// The entries the filter keeps, in the server's order.
  List<QueueEntry> get visible => [
    for (final entry in entries)
      if (clinicId == null || entry.clinicId == clinicId) entry,
  ];

  /// The clinic of [entry], when it is known.
  WaitingClinic? clinicOf(QueueEntry entry) {
    for (final clinic in clinics) {
      if (clinic.id == entry.clinicId) return clinic;
    }
    return null;
  }

  DiagnosisQueue withClinic(int? clinicId) => DiagnosisQueue(
    entries: entries,
    clinics: clinics,
    clinicId: clinics.any((c) => c.id == clinicId) ? clinicId : null,
    busyId: busyId,
  );

  DiagnosisQueue withBusy(int? entryId) => DiagnosisQueue(
    entries: entries,
    clinics: clinics,
    clinicId: clinicId,
    busyId: entryId,
  );
}

/// Builds the queue from GET /diagnosis-queue/ and GET /clinics/. Only waiting entries
/// are kept, and only the clinics that have them become filter options. A clinic filter
/// for a clinic with nobody waiting any more falls back to all clinics.
DiagnosisQueue buildDiagnosisQueue({
  required List<QueueEntry> entries,
  required List<ClinicWithChairs> clinics,
  int? clinicId,
}) {
  final waitingEntries = [
    for (final entry in entries)
      if (entry.status == QueueEntryStatus.waiting) entry,
  ];
  final byId = {for (final clinic in clinics) clinic.id: clinic};
  final counts = <int, int>{};
  for (final entry in waitingEntries) {
    counts[entry.clinicId] = (counts[entry.clinicId] ?? 0) + 1;
  }
  final options = [
    for (final MapEntry(key: id, value: count) in counts.entries)
      WaitingClinic(
        id: id,
        number: byId[id]?.number ?? '',
        name: byId[id]?.name ?? '',
        waiting: count,
      ),
  ]..sort(_byClinicNumber);
  return DiagnosisQueue(
    entries: List.unmodifiable(waitingEntries),
    clinics: List.unmodifiable(options),
    clinicId: counts.containsKey(clinicId) ? clinicId : null,
  );
}

/// Clinic numbers in numeric order when both are numbers ("2" before "10"), else as text.
int _byClinicNumber(WaitingClinic a, WaitingClinic b) {
  final x = int.tryParse(a.number);
  final y = int.tryParse(b.number);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}

/// The server's limit for the reason of a cancellation.
const cancelReasonMax = 500;

/// A cancellation needs a reason, like the server's rule.
bool isCancelReasonValid(String reason) => reason.trim().isNotEmpty;
