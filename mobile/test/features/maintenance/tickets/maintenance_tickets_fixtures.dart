import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets_repository.dart';
import 'package:spu_dental/features/maintenance/tickets/model/ticket_photos.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/maintenance_tickets_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

Map<String, Object?> chairJson(
  int id,
  int number, {
  String status = 'in_service',
}) => <String, Object?>{'id': id, 'number': number, 'status': status};

/// One clinic of GET /clinics/?with=chairstatus.
Map<String, Object?> clinicJson({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
  List<Map<String, Object?>>? chairs,
}) => <String, Object?>{
  'id': id,
  'number': number,
  'name': name,
  'type': type,
  'department_id': 1,
  'building': 'A',
  'floor': '1',
  'chairs_in_service': 2,
  'chairs_out_of_service': 1,
  'chairs':
      chairs ??
      [
        chairJson(13, 3, status: 'out_of_service'),
        chairJson(11, 1),
        chairJson(12, 2),
      ],
};

/// Clinic 2 (chairs 1–3) and clinic 10 (diagnosis, chair 1).
List<ClinicWithChairs> defaultClinics() => [
  ClinicWithChairs.fromJson(clinicJson()),
  ClinicWithChairs.fromJson(
    clinicJson(
      id: 9,
      number: '10',
      name: 'عيادة التشخيص',
      type: 'diagnosis',
      chairs: [chairJson(21, 1)],
    ),
  ),
];

Map<String, Object?> ticketJson({
  int id = 70,
  int clinicId = 4,
  int chairId = 13,
  int categoryId = 1,
  bool blocks = true,
  String status = 'open',
  bool external = false,
  int ageDays = 0,
  String description = 'الماء يتسرب من الخرطوم',
  String openedAt = '2026-12-06T07:00:00Z',
  String resolution = '',
  String? resolvedAt,
}) => <String, Object?>{
  'id': id,
  'clinic_id': clinicId,
  'chair_id': chairId,
  'category_id': categoryId,
  'blocks_chair': blocks,
  'status': status,
  'is_external': external,
  'description': description,
  'opened_by_id': 5,
  'opened_at': openedAt,
  'round_id': null,
  'chair_check_id': null,
  'resolved_by_id': status == 'resolved' ? 6 : null,
  'resolution': resolution,
  'resolved_at': status == 'resolved'
      ? (resolvedAt ?? '2026-12-12T10:00:00Z')
      : null,
  'age_days': ageDays,
};

Ticket ticket({
  int id = 70,
  int clinicId = 4,
  int chairId = 13,
  int categoryId = 1,
  bool blocks = true,
  String status = 'open',
  int ageDays = 0,
  String openedAt = '2026-12-06T07:00:00Z',
  String? resolvedAt,
}) => Ticket.fromJson(
  ticketJson(
    id: id,
    clinicId: clinicId,
    chairId: chairId,
    categoryId: categoryId,
    blocks: blocks,
    status: status,
    ageDays: ageDays,
    openedAt: openedAt,
    resolvedAt: resolvedAt,
  ),
);

/// GET /tickets/?unresolved=1: chair 3 of clinic 2 has a blocking leak (8 days old); clinic
/// 10's chair has a broken light in progress for 2 days.
List<Ticket> unresolvedTickets() => [
  ticket(
    id: 71,
    chairId: 21,
    clinicId: 9,
    categoryId: 2,
    blocks: false,
    status: 'in_progress',
    ageDays: 2,
    openedAt: '2026-12-12T07:00:00Z',
  ),
  ticket(ageDays: 8),
];

/// GET /tickets/?status=resolved: two repairs, the newer one second.
List<Ticket> resolvedTickets() => [
  ticket(
    id: 60,
    categoryId: 2,
    blocks: false,
    status: 'resolved',
    openedAt: '2026-12-01T07:00:00Z',
    resolvedAt: '2026-12-02T09:00:00Z',
  ),
  ticket(
    id: 61,
    chairId: 12,
    categoryId: 2,
    blocks: false,
    status: 'resolved',
    openedAt: '2026-12-03T07:00:00Z',
    resolvedAt: '2026-12-04T09:00:00Z',
  ),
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

/// The moves of a ticket in [status], newest first as the API may send them.
List<Map<String, Object?>> eventsFor(String status) => switch (status) {
  'open' => [eventJson(null, 'open')],
  'in_progress' => [
    eventJson('open', 'in_progress', at: '2026-12-07T08:00:00Z'),
    eventJson(null, 'open'),
  ],
  'external_repair' => [
    eventJson(
      'in_progress',
      'external_repair',
      note: 'أرسلت المضخة إلى الوكيل',
      at: '2026-12-08T09:00:00Z',
    ),
    eventJson('open', 'in_progress', at: '2026-12-07T08:00:00Z'),
    eventJson(null, 'open'),
  ],
  _ => [
    eventJson(
      'in_progress',
      'resolved',
      note: 'تم تبديل الخرطوم',
      at: '2026-12-09T10:00:00Z',
    ),
    eventJson('open', 'in_progress', at: '2026-12-07T08:00:00Z'),
    eventJson(null, 'open'),
  ],
};

/// Ticket 70 on chair 13 in [status], with its moves.
Map<String, Object?> ticketWithEventsJson({
  int id = 70,
  int chairId = 13,
  String status = 'open',
}) => {
  ...ticketJson(
    id: id,
    chairId: chairId,
    status: status,
    external: status == 'external_repair',
    ageDays: 8,
    resolution: status == 'resolved' ? 'تم تبديل الخرطوم' : '',
  ),
  'events': eventsFor(status),
};

/// GET /chairs/13/history/ with ticket [id] in [status] and an older resolved one.
ChairHistory historyWith({
  int id = 70,
  String status = 'open',
  int chairId = 13,
}) =>
    ChairHistory.fromJson(<String, Object?>{
      'chair_id': chairId,
      'clinic_id': 4,
      'status': 'out_of_service',
      'rounds': <Object?>[],
      'tickets': [
        {
          ...ticketJson(
            id: 60,
            chairId: chairId,
            categoryId: 2,
            blocks: false,
            status: 'resolved',
          ),
          'events': eventsFor('resolved'),
        },
        ticketWithEventsJson(id: id, chairId: chairId, status: status),
      ],
    });

/// The fault categories: a water leak blocks the chair, a broken light does not.
Lookups ticketLookups() => Lookups.fromJson(<String, Object?>{
  'version': 1,
  'departments': <Object?>[],
  'case_types': <Object?>[],
  'treatment_types': <Object?>[],
  'tooth_codes': <Object?>[],
  'medical_history_items': <Object?>[],
  'soft_tissue_sites': <Object?>[],
  'index_definitions': <Object?>[],
  'checklist_items': <Object?>[],
  'fault_categories': <Object?>[
    <String, Object?>{'id': 1, 'name': 'تسرب ماء', 'blocks_chair': true},
    <String, Object?>{'id': 2, 'name': 'إضاءة معطلة', 'blocks_chair': false},
  ],
  'sessions': <Object?>[],
  'settings': <String, Object?>{'photo_max_mb': 2},
  'grading_schemes': <Object?>[],
});

/// The API as the ticket screens see it: each ticket moves as the server would move it.
class FakeTicketsRepository implements MaintenanceTicketsRepository {
  FakeTicketsRepository({this.status = 'open'});

  /// The status of ticket 70 now.
  String status;

  List<ClinicWithChairs> clinicList = defaultClinics();
  List<Ticket> unresolved = unresolvedTickets();
  List<Ticket> resolved = resolvedTickets();

  /// Thrown by the call named in [failing] (every call when null).
  Object? error;
  String? failing;

  /// Holds the actions until completed.
  Completer<void>? gate;

  final listed = <TicketFilter>[];
  final found = <int>[];
  final histories = <int>[];
  final started = <int>[];
  final external = <(int, String)>[];
  final resolvedWith = <(int, TicketResolveRequest)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  Ticket _ticket70() => Ticket.fromJson(
    ticketJson(status: status, external: status == 'external_repair'),
  );

  @override
  Future<List<ClinicWithChairs>> clinics() =>
      _answer('clinics', () => clinicList);

  @override
  Future<List<Ticket>> tickets(TicketFilter filter) {
    listed.add(filter);
    return _answer(
      'tickets',
      () => filter == TicketFilter.resolved ? resolved : unresolved,
    );
  }

  @override
  Future<Ticket?> find(int ticketId) {
    found.add(ticketId);
    return _answer(
      'find',
      () => [
        ...unresolved,
        ...resolved,
      ].where((t) => t.id == ticketId).firstOrNull,
    );
  }

  /// Chair 21 has ticket 71, every other chair ticket 70.
  @override
  Future<ChairHistory> history(int chairId) {
    histories.add(chairId);
    return _answer(
      'history',
      () => historyWith(
        id: chairId == 21 ? 71 : 70,
        status: status,
        chairId: chairId,
      ),
    );
  }

  @override
  Future<Ticket> start(int ticketId) async {
    started.add(ticketId);
    await gate?.future;
    return _answer('start', () {
      status = 'in_progress';
      return _ticket70();
    });
  }

  @override
  Future<Ticket> markExternal(int ticketId, String note) async {
    external.add((ticketId, note));
    await gate?.future;
    return _answer('external', () {
      status = 'external_repair';
      return _ticket70();
    });
  }

  @override
  Future<Ticket> resolve(int ticketId, TicketResolveRequest request) async {
    resolvedWith.add((ticketId, request));
    await gate?.future;
    return _answer('resolve', () {
      status = 'resolved';
      return _ticket70();
    });
  }
}

/// The upload queue as the repair sees it: picking queues an item for its owner, and a test
/// moves it through its upload states with [setState].
class FakeTicketPhotos implements TicketPhotos {
  /// What the next pick does: queue a photo (true), cancel (false), or throw this.
  Object next = true;

  final picks = <(MediaSource, UploadOwner)>[];
  final retried = <int>[];
  final removed = <int>[];

  /// The media ids the queue need not keep.
  final released = <int>{};

  @override
  Future<void> release(List<int> mediaIds) async {
    released.addAll(mediaIds);
    for (final owner in _items.keys) {
      _items[owner]!.removeWhere((item) => mediaIds.contains(item.mediaId));
      _emit(owner);
    }
  }

  /// What the queue has; it stays when the form is closed.
  final _items = <UploadOwner, List<UploadItem>>{};
  final _controllers = <(UploadOwner, StreamController<List<UploadItem>>)>{};
  int _id = 0;

  List<UploadItem> itemsOf(UploadOwner owner) => _items[owner] ?? const [];

  void _emit(UploadOwner owner) {
    for (final (of, controller) in _controllers) {
      if (of == owner) controller.add(List.unmodifiable(itemsOf(owner)));
    }
  }

  /// A photo of [owner] left by a form that was closed before it was sent.
  int leftBehind(UploadOwner owner) {
    (_items[owner] ??= []).add(_item(++_id, UploadState.pending));
    return _id;
  }

  UploadItem _item(int id, UploadState state, {int? mediaId}) => UploadItem(
    id: id,
    kind: UploadKind.photo,
    patientId: noPatientId,
    state: state,
    attempts: state == UploadState.pending ? 0 : 1,
    mediaId: mediaId,
  );

  /// Moves photo [id] to [state] (with the server's [mediaId] once uploaded).
  void setState(int id, UploadState state, {int? mediaId}) {
    for (final entry in _items.entries) {
      final index = entry.value.indexWhere((i) => i.id == id);
      if (index < 0) continue;
      entry.value[index] = _item(id, state, mediaId: mediaId);
      _emit(entry.key);
    }
  }

  @override
  Future<UploadItem?> pick(MediaSource source, UploadOwner owner) async {
    picks.add((source, owner));
    final next = this.next;
    if (next == false) return null;
    if (next != true) throw next;
    final item = _item(++_id, UploadState.pending);
    (_items[owner] ??= []).add(item);
    _emit(owner);
    return item;
  }

  @override
  Stream<List<UploadItem>> watch(UploadOwner owner) {
    late final (UploadOwner, StreamController<List<UploadItem>>) entry;
    entry = (
      owner,
      StreamController(
        onListen: () => entry.$2.add(List.unmodifiable(itemsOf(owner))),
        onCancel: () => _controllers.remove(entry),
      ),
    );
    _controllers.add(entry);
    return entry.$2.stream;
  }

  @override
  Future<void> retry(int id) async {
    retried.add(id);
    setState(id, UploadState.pending);
  }

  @override
  Future<void> remove(int id) async {
    removed.add(id);
    for (final owner in _items.keys) {
      _items[owner]!.removeWhere((i) => i.id == id);
      _emit(owner);
    }
  }
}

/// The phone's "now" in every test: Monday 14 December 2026, 10:00.
final testNow = DateTime(2026, 12, 14, 10);

/// The overrides of every test: the fakes and the lookups.
List<Override> ticketOverrides(
  FakeTicketsRepository repository,
  FakeTicketPhotos photos, {
  bool lookupsFail = false,
}) {
  return [
    maintenanceTicketsRepositoryProvider.overrideWithValue(repository),
    ticketPhotosProvider.overrideWithValue(photos),
    lookupsProvider.overrideWith(
      (ref) => lookupsFail
          ? Future<Lookups>.error(StateError('offline'))
          : ticketLookups(),
    ),
  ];
}

ProviderContainer ticketContainer(
  FakeTicketsRepository repository,
  FakeTicketPhotos photos, {
  bool lookupsFail = false,
}) => ProviderContainer(
  overrides: ticketOverrides(repository, photos, lookupsFail: lookupsFail),
);
