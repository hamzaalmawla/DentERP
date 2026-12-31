import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/maintenance/rounds/model/maintenance_round.dart';
import 'package:spu_dental/features/maintenance/rounds/model/round_photos.dart';
import 'package:spu_dental/features/maintenance/rounds/model/round_repository.dart';
import 'package:spu_dental/features/maintenance/rounds/viewmodel/maintenance_round_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

/// The phone's "now" in every test: Monday 14 December 2026, 10:00 (the morning round).
final testNow = DateTime(2026, 12, 14, 10);

Map<String, Object?> chairJson(
  int id,
  int number, {
  String status = 'in_service',
}) => <String, Object?>{'id': id, 'number': number, 'status': status};

/// One clinic of GET /clinics/?with=chair_status.
ClinicWithChairs clinic({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
  List<Map<String, Object?>>? chairs,
}) => ClinicWithChairs.fromJson(<String, Object?>{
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
});

/// [count] chairs numbered from 1, ids from 100.
List<Map<String, Object?>> manyChairs(int count) => [
  for (var n = 1; n <= count; n++) chairJson(99 + n, n),
];

/// Clinic 9 (diagnosis, chair 1), a lab, and clinic 4 (treatment, chairs 1–3).
List<ClinicWithChairs> defaultClinics() => [
  clinic(
    id: 9,
    number: '10',
    name: 'عيادة التشخيص',
    type: 'diagnosis',
    chairs: [chairJson(21, 1)],
  ),
  clinic(id: 3, number: '1', name: 'المخبر', type: 'lab', chairs: const []),
  clinic(),
];

/// The checklist (light, suction), the fault categories (a water leak blocks the chair, a
/// broken light does not) and the round times.
Lookups roundLookups({
  bool emptyChecklist = false,
  String? afternoonStart = '13:00:00',
  bool noTimes = false,
}) => Lookups.fromJson(<String, Object?>{
  'version': 1,
  'departments': <Object?>[],
  'case_types': <Object?>[],
  'treatment_types': <Object?>[],
  'tooth_codes': <Object?>[],
  'medical_history_items': <Object?>[],
  'soft_tissue_sites': <Object?>[],
  'index_definitions': <Object?>[],
  'checklist_items': emptyChecklist
      ? <Object?>[]
      : <Object?>[
          <String, Object?>{'id': 1, 'name': 'الإضاءة'},
          <String, Object?>{'id': 2, 'name': 'الشفط'},
        ],
  'fault_categories': <Object?>[
    <String, Object?>{'id': 1, 'name': 'تسرب ماء', 'blocks_chair': true},
    <String, Object?>{'id': 2, 'name': 'إضاءة معطلة', 'blocks_chair': false},
  ],
  'sessions': <Object?>[],
  'settings': <String, Object?>{
    'photo_max_mb': 2,
    'round_morning_start': noTimes ? null : '08:00:00',
    'round_morning_end': noTimes ? null : '10:30:00',
    'round_afternoon_start': noTimes ? null : afternoonStart,
    'round_afternoon_end': noTimes ? null : '15:00:00',
  },
  'grading_schemes': <Object?>[],
});

/// The round the API stores for [request]: every chair of [chairIds] against items 1 and 2;
/// each failed check opens a ticket.
Round roundFor(
  RoundCreateRequest request, {
  List<int> chairIds = const [11, 12, 13],
  int id = 30,
  bool late = false,
}) {
  final failed = request.failed ?? const <FailedCheckRequest>[];
  var checkId = 0;
  var ticketId = 70;
  final checks = <Map<String, Object?>>[];
  final tickets = <int>[];
  for (final chair in chairIds) {
    for (final item in const [1, 2]) {
      final bad = failed
          .where((f) => f.chairId == chair && f.itemId == item)
          .firstOrNull;
      if (bad != null) tickets.add(++ticketId);
      checks.add(<String, Object?>{
        'id': ++checkId,
        'chair_id': chair,
        'item_id': item,
        'ok': bad == null,
        'note': bad?.note ?? '',
        'ticket_id': bad == null ? null : ticketId,
      });
    }
  }
  return Round.fromJson(<String, Object?>{
    'id': id,
    'clinic_id': request.clinicId,
    'day': '2026-12-14',
    'kind': request.kind.json,
    'by_id': 6,
    'submitted_at': '2026-12-14T08:05:00Z',
    'late': late,
    'failed_checks': failed.length,
    'checks': checks,
    'ticket_ids': tickets,
  });
}

class FakeRoundRepository implements MaintenanceRoundRepository {
  FakeRoundRepository({List<ClinicWithChairs>? clinics})
    : clinicList = clinics ?? defaultClinics();

  /// Whether the server finds the round late.
  bool late = false;

  List<ClinicWithChairs> clinicList;

  /// Thrown by the call named in [failing] (every call when null).
  Object? error;
  String? failing;

  /// Holds [submit] until completed.
  Completer<void>? gate;

  int clinicLoads = 0;
  final submitted = <RoundCreateRequest>[];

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
  Future<Round> submit(RoundCreateRequest request) async {
    submitted.add(request);
    await gate?.future;
    return _answer('submit', () => roundFor(request, late: late));
  }
}

/// The upload queue as the round sees it: picking queues an item for its owner, and a test
/// moves it through its upload states with [setState].
class FakeRoundPhotos implements RoundPhotos {
  /// What the next pick does: queue a photo (true), cancel (false), or throw this.
  Object next = true;

  /// Holds the next pick until completed.
  Completer<void>? gate;

  final picks = <(MediaSource, CheckKey)>[];
  final retried = <int>[];
  final removed = <int>[];

  /// The media ids the queue need not keep.
  final released = <int>{};

  @override
  Future<void> release(List<int> mediaIds) async {
    released.addAll(mediaIds);
    items.removeWhere((item) => mediaIds.contains(item.mediaId));
    _emit();
  }

  /// What the queue has; it stays when a round is closed.
  final items = <UploadItem>[];
  final _controllers = <StreamController<List<UploadItem>>>{};
  int _id = 0;

  void _emit() {
    for (final controller in _controllers) {
      controller.add(List.unmodifiable(items));
    }
  }

  UploadItem _item(int id, UploadState state, CheckKey key, {int? mediaId}) =>
      UploadItem(
        id: id,
        kind: UploadKind.photo,
        patientId: noPatientId,
        state: state,
        attempts: state == UploadState.pending ? 0 : 1,
        mediaId: mediaId,
        owner: roundPhotoOwner(key),
      );

  /// A photo of [key] left by a round that was closed before it was sent.
  int leftBehind(CheckKey key) {
    items.add(_item(++_id, UploadState.pending, key));
    return _id;
  }

  /// Moves photo [id] to [state] (with the server's [mediaId] once uploaded).
  void setState(int id, UploadState state, {int? mediaId}) {
    final index = items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    items[index] = _item(
      id,
      state,
      checkOfPhoto(items[index])!,
      mediaId: mediaId,
    );
    _emit();
  }

  @override
  Future<UploadItem?> pick(MediaSource source, CheckKey key) async {
    picks.add((source, key));
    await gate?.future;
    final next = this.next;
    if (next == false) return null;
    if (next != true) throw next;
    final item = _item(++_id, UploadState.pending, key);
    items.add(item);
    _emit();
    return item;
  }

  @override
  Stream<List<UploadItem>> watch() {
    late final StreamController<List<UploadItem>> controller;
    controller = StreamController(
      onListen: () => controller.add(List.unmodifiable(items)),
      onCancel: () => _controllers.remove(controller),
    );
    _controllers.add(controller);
    return controller.stream;
  }

  @override
  Future<void> retry(int id) async {
    retried.add(id);
    setState(id, UploadState.pending);
  }

  @override
  Future<void> remove(int id) async {
    removed.add(id);
    items.removeWhere((i) => i.id == id);
    _emit();
  }
}

/// The overrides of every test: the fakes, the lookups and the clock.
List<Override> roundOverrides(
  FakeRoundRepository repository,
  FakeRoundPhotos photos, {
  Lookups? lookups,
  bool lookupsFail = false,
  DateTime? now,
}) {
  var tick = 0;
  final start = now ?? testNow;
  return [
    maintenanceRoundRepositoryProvider.overrideWithValue(repository),
    roundPhotosProvider.overrideWithValue(photos),
    maintenanceRoundClockProvider.overrideWithValue(
      () => start.add(Duration(seconds: tick++)),
    ),
    lookupsProvider.overrideWith(
      (ref) => lookupsFail
          ? Future<Lookups>.error(StateError('offline'))
          : (lookups ?? roundLookups()),
    ),
  ];
}

ProviderContainer roundContainer(
  FakeRoundRepository repository,
  FakeRoundPhotos photos, {
  Lookups? lookups,
  bool lookupsFail = false,
  DateTime? now,
}) => ProviderContainer(
  overrides: roundOverrides(
    repository,
    photos,
    lookups: lookups,
    lookupsFail: lookupsFail,
    now: now,
  ),
);
