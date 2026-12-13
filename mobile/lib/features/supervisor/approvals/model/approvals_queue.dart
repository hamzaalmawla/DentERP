import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';

/// A clinic that has work in my queue, for the clinic filter.
class QueueClinic {
  const QueueClinic({
    required this.id,
    required this.number,
    required this.name,
    required this.waiting,
  });

  final int id;

  /// Empty when the clinic is not in the active clinics list.
  final String number;
  final String name;

  /// How many items of this clinic wait.
  final int waiting;

  /// "number name", or just the id when the clinic is unknown.
  String get label {
    final text = '$number $name'.trim();
    return text.isEmpty ? '#$id' : text;
  }
}

/// The approvals queue (SV-04, SV-07): every waiting item in the server's order (oldest
/// first), filtered by clinic and by type on the phone.
class ApprovalsQueue {
  const ApprovalsQueue({
    required this.items,
    required this.clinics,
    this.clinicId,
    this.type,
  });

  /// Every item waiting for me, whatever the filter.
  final List<ApprovalItem> items;

  /// The clinics that have items, by clinic number.
  final List<QueueClinic> clinics;

  /// The clinic shown, or null for all of them.
  final int? clinicId;

  /// The type shown, or null for diagnoses and steps.
  final ApprovalItemType? type;

  /// The items the filter keeps, in the server's order.
  List<ApprovalItem> get visible => [
    for (final item in items)
      if ((clinicId == null || item.clinicId == clinicId) &&
          (type == null || item.type == type))
        item,
  ];

  ApprovalsQueue withClinic(int? clinicId) => ApprovalsQueue(
    items: items,
    clinics: clinics,
    clinicId: clinicId,
    type: type,
  );

  ApprovalsQueue withType(ApprovalItemType? type) => ApprovalsQueue(
    items: items,
    clinics: clinics,
    clinicId: clinicId,
    type: type,
  );
}

/// Builds the queue from GET /approvals/ and GET /clinics/. Only the clinics that have
/// items become filter options. A clinic filter for a clinic with nothing waiting any
/// more falls back to all clinics.
ApprovalsQueue buildApprovalsQueue({
  required List<ApprovalItem> items,
  required List<ClinicWithChairs> clinics,
  int? clinicId,
  ApprovalItemType? type,
}) {
  final byId = {for (final clinic in clinics) clinic.id: clinic};
  final waiting = <int, int>{};
  for (final item in items) {
    waiting[item.clinicId] = (waiting[item.clinicId] ?? 0) + 1;
  }
  final options = [
    for (final MapEntry(key: id, value: count) in waiting.entries)
      QueueClinic(
        id: id,
        number: byId[id]?.number ?? '',
        name: byId[id]?.name ?? '',
        waiting: count,
      ),
  ]..sort(_byClinicNumber);
  return ApprovalsQueue(
    items: List.unmodifiable(items),
    clinics: List.unmodifiable(options),
    clinicId: waiting.containsKey(clinicId) ? clinicId : null,
    type: type,
  );
}

/// Clinic numbers in numeric order when both are numbers ("2" before "10"), else as text.
int _byClinicNumber(QueueClinic a, QueueClinic b) {
  final x = int.tryParse(a.number);
  final y = int.tryParse(b.number);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}
