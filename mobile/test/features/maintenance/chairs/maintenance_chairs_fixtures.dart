import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/maintenance/chairs/model/maintenance_chairs_repository.dart';
import 'package:spu_dental/features/maintenance/chairs/viewmodel/maintenance_chairs_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

Map<String, Object?> chairJson(
  int id,
  int number, {
  String status = 'in_service',
}) => <String, Object?>{'id': id, 'number': number, 'status': status};

/// One clinic of GET /clinics/?with=chair_status.
Map<String, Object?> clinicJson({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
  int? inService = 2,
  int? outOfService = 1,
  List<Map<String, Object?>>? chairs,
}) => <String, Object?>{
  'id': id,
  'number': number,
  'name': name,
  'type': type,
  'department_id': 1,
  'building': 'A',
  'floor': '1',
  'chairs_in_service': inService,
  'chairs_out_of_service': outOfService,
  'chairs':
      chairs ??
      [
        chairJson(13, 3, status: 'out_of_service'),
        chairJson(11, 1),
        chairJson(12, 2),
      ],
};

ClinicWithChairs clinic({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
  int? inService = 2,
  int? outOfService = 1,
  List<Map<String, Object?>>? chairs,
}) => ClinicWithChairs.fromJson(
  clinicJson(
    id: id,
    number: number,
    name: name,
    type: type,
    inService: inService,
    outOfService: outOfService,
    chairs: chairs,
  ),
);

/// Clinic 10 (diagnosis, one chair), a lab, and clinic 2 (treatment, chairs 1–3, chair 3
/// out of service), out of number order.
List<ClinicWithChairs> defaultClinics() => [
  clinic(
    id: 9,
    number: '10',
    name: 'عيادة التشخيص',
    type: 'diagnosis',
    inService: 1,
    outOfService: 0,
    chairs: [chairJson(21, 1)],
  ),
  clinic(
    id: 3,
    number: '1',
    name: 'المخبر',
    type: 'lab',
    inService: 0,
    outOfService: 0,
    chairs: const [],
  ),
  clinic(),
];

Map<String, Object?> ticketJson({
  int id = 70,
  int clinicId = 4,
  int chairId = 13,
  int categoryId = 1,
  bool blocks = true,
  String status = 'open',
  int ageDays = 0,
  String description = 'الماء يتسرب من الخرطوم',
  String openedAt = '2026-12-14T07:00:00Z',
  String resolution = '',
}) => <String, Object?>{
  'id': id,
  'clinic_id': clinicId,
  'chair_id': chairId,
  'category_id': categoryId,
  'blocks_chair': blocks,
  'status': status,
  'is_external': false,
  'description': description,
  'opened_by_id': 5,
  'opened_at': openedAt,
  'round_id': null,
  'chair_check_id': null,
  'resolved_by_id': status == 'resolved' ? 6 : null,
  'resolution': resolution,
  'resolved_at': status == 'resolved' ? '2026-12-12T10:00:00Z' : null,
  'age_days': ageDays,
};

Ticket ticket({
  int id = 70,
  int clinicId = 4,
  int chairId = 13,
  bool blocks = true,
  String status = 'open',
  int ageDays = 0,
}) => Ticket.fromJson(
  ticketJson(
    id: id,
    clinicId: clinicId,
    chairId: chairId,
    blocks: blocks,
    status: status,
    ageDays: ageDays,
  ),
);

/// GET /tickets/?unresolved=1: chair 3 of clinic 2 has a blocking leak (8 days old) and a
/// broken light (today); clinic 10's chair has one in progress for 2 days; one 4 days old.
List<Ticket> defaultTickets() => [
  ticket(ageDays: 8),
  ticket(id: 71, chairId: 21, clinicId: 9, status: 'in_progress', ageDays: 2),
  ticket(id: 72, chairId: 12, blocks: false, ageDays: 4),
  ticket(id: 73, blocks: false),
];

Map<String, Object?> eventJson(
  String? from,
  String to, {
  String note = '',
  String at = '2026-12-06T07:00:00Z',
}) => <String, Object?>{
  'from_status': from,
  'to_status': to,
  'by_id': 6,
  'note': note,
  'at': at,
};

Map<String, Object?> checkJson({
  int id = 500,
  int chairId = 13,
  int? itemId = 1,
  bool ok = true,
  String note = '',
}) => <String, Object?>{
  'id': id,
  'chair_id': chairId,
  'item_id': itemId,
  'ok': ok,
  'note': note,
  'ticket_id': null,
};

Map<String, Object?> roundJson({
  int id = 40,
  String day = '2026-12-06',
  String kind = 'morning',
  String submittedAt = '2026-12-06T06:30:00Z',
  bool late = false,
  List<Map<String, Object?>>? checks,
}) => <String, Object?>{
  'round_id': id,
  'day': day,
  'kind': kind,
  'by_id': 6,
  'submitted_at': submittedAt,
  'late': late,
  'checks': checks ?? [checkJson(), checkJson(id: 501, itemId: 2)],
};

/// GET /chairs/{id}/history/ of chair 3: out of service, with an open blocking leak, a
/// resolved light and two rounds (the afternoon one found the leak).
Map<String, Object?> historyJson({
  int chairId = 13,
  String status = 'out_of_service',
  List<Map<String, Object?>>? tickets,
  List<Map<String, Object?>>? rounds,
}) => <String, Object?>{
  'chair_id': chairId,
  'clinic_id': 4,
  'status': status,
  'rounds':
      rounds ??
      [
        roundJson(),
        roundJson(
          id: 41,
          kind: 'afternoon',
          submittedAt: '2026-12-06T12:30:00Z',
          late: true,
          checks: [
            checkJson(id: 502, ok: false, note: 'تسرب تحت الكرسي'),
            checkJson(id: 503, itemId: 2),
          ],
        ),
      ],
  'tickets':
      tickets ??
      [
        {
          ...ticketJson(
            id: 60,
            categoryId: 2,
            blocks: false,
            status: 'resolved',
            description: 'الضوء لا يعمل',
            openedAt: '2026-12-01T07:00:00Z',
            resolution: 'تم تبديل المصباح',
          ),
          'events': [
            eventJson(null, 'open', at: '2026-12-01T07:00:00Z'),
            eventJson('open', 'in_progress', at: '2026-12-02T07:00:00Z'),
            eventJson(
              'in_progress',
              'resolved',
              note: 'تم تبديل المصباح',
              at: '2026-12-02T09:00:00Z',
            ),
          ],
        },
        {
          ...ticketJson(ageDays: 8, openedAt: '2026-12-06T12:30:00Z'),
          'events': [eventJson(null, 'open', at: '2026-12-06T12:30:00Z')],
        },
      ],
};

ChairHistory historyOf({
  int chairId = 13,
  String status = 'out_of_service',
  List<Map<String, Object?>>? tickets,
  List<Map<String, Object?>>? rounds,
}) => ChairHistory.fromJson(
  historyJson(
    chairId: chairId,
    status: status,
    tickets: tickets,
    rounds: rounds,
  ),
);

/// Chair 3 in service with nothing on record.
ChairHistory quietHistory({String status = 'in_service'}) =>
    historyOf(status: status, tickets: const [], rounds: const []);

Map<String, Object?> statusResultJson({
  int chairId = 13,
  String status = 'out_of_service',
  String reason = 'صيانة دورية',
}) => <String, Object?>{
  'id': chairId,
  'clinic_id': 4,
  'number': 3,
  'display_name': 'C3',
  'status': status,
  'status_reason': reason,
  'status_since': '2026-12-14T08:00:00Z',
};

/// The fault categories (a water leak blocks the chair) and checklist items.
Lookups chairLookups() => Lookups.fromJson(<String, Object?>{
  'version': 1,
  'departments': <Object?>[],
  'case_types': <Object?>[],
  'treatment_types': <Object?>[],
  'tooth_codes': <Object?>[],
  'medical_history_items': <Object?>[],
  'soft_tissue_sites': <Object?>[],
  'index_definitions': <Object?>[],
  'checklist_items': <Object?>[
    <String, Object?>{'id': 1, 'name': 'الماء'},
    <String, Object?>{'id': 2, 'name': 'الإضاءة'},
  ],
  'fault_categories': <Object?>[
    <String, Object?>{'id': 1, 'name': 'تسرب ماء', 'blocks_chair': true},
    <String, Object?>{'id': 2, 'name': 'إضاءة معطلة', 'blocks_chair': false},
  ],
  'sessions': <Object?>[],
  'settings': <String, Object?>{
    'photo_max_mb': 2,
    'round_morning_start': null,
    'round_morning_end': null,
    'round_afternoon_start': null,
    'round_afternoon_end': null,
  },
  'grading_schemes': <Object?>[],
});

/// A [MaintenanceChairsRepository] in memory. [error] is thrown by every call, or only by
/// the call named [failing] (`clinics`, `tickets`, `history`, `status`). A status change
/// makes the history show the new status unless [afterStatus] says otherwise.
class FakeMaintenanceChairsRepository implements MaintenanceChairsRepository {
  FakeMaintenanceChairsRepository({
    List<ClinicWithChairs>? clinics,
    List<Ticket>? tickets,
    ChairHistory? chairHistory,
  }) : clinicList = clinics ?? defaultClinics(),
       ticketList = tickets ?? defaultTickets(),
       historyValue = chairHistory ?? historyOf();

  List<ClinicWithChairs> clinicList;
  List<Ticket> ticketList;
  ChairHistory historyValue;
  ChairHistory? afterStatus;
  Object? error;
  String? failing;
  Completer<void>? gate;
  int clinicLoads = 0;
  final historyLoads = <int>[];
  final statusChanges = <(int, ChairStatus, String)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<ClinicWithChairs>> clinics() {
    clinicLoads++;
    return _answer('clinics', () => clinicList);
  }

  @override
  Future<List<Ticket>> openTickets() => _answer('tickets', () => ticketList);

  @override
  Future<ChairHistory> history(int chairId) {
    historyLoads.add(chairId);
    return _answer('history', () => historyValue);
  }

  @override
  Future<ChairStatusResult> setStatus(
    int chairId,
    ChairStatus status,
    String reason,
  ) async {
    statusChanges.add((chairId, status, reason));
    await gate?.future;
    return _answer('status', () {
      historyValue = afterStatus ?? historyValue.copyWith(status: status);
      return ChairStatusResult.fromJson(
        statusResultJson(chairId: chairId, status: status.json, reason: reason),
      );
    });
  }
}

/// The overrides of every test: the fake and the lookups (or a failure when
/// [lookupsFail]).
List<Override> maintenanceChairsOverrides(
  FakeMaintenanceChairsRepository repository, {
  bool lookupsFail = false,
}) => [
  maintenanceChairsRepositoryProvider.overrideWithValue(repository),
  lookupsProvider.overrideWith(
    (ref) => lookupsFail
        ? Future<Lookups>.error(StateError('offline'))
        : Future.value(chairLookups()),
  ),
];

ProviderContainer maintenanceChairsContainer(
  FakeMaintenanceChairsRepository repository, {
  bool lookupsFail = false,
}) => ProviderContainer(
  overrides: maintenanceChairsOverrides(repository, lookupsFail: lookupsFail),
);
