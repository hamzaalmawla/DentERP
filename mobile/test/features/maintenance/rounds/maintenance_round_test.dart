import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/maintenance/rounds/model/maintenance_round.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

import 'maintenance_round_fixtures.dart';

UploadItem photo(int id, UploadState state, {int? mediaId}) => UploadItem(
  id: id,
  kind: UploadKind.photo,
  patientId: noPatientId,
  state: state,
  attempts: 0,
  mediaId: mediaId,
  localPath: '/p/$id.jpg',
);

void main() {
  final chairs = roundChairs(clinic());

  group('roundClinics and roundChairs', () {
    test('only diagnosis and treatment clinics, by number', () {
      expect(roundClinics(defaultClinics()).map((c) => c.id), [4, 9]);
    });

    test('chairs by number, out of service ones too', () {
      expect(chairs.map((c) => c.id), [11, 12, 13]);
      expect(roundChairs(null), isEmpty);
    });
  });

  group('RoundFault', () {
    const key = (chairId: 11, itemId: 1);

    test('needs a category and a note (US-18: a fault requires a note)', () {
      expect(const RoundFault(key: key).problems, {
        FaultProblem.category,
        FaultProblem.note,
      });
      expect(
        const RoundFault(key: key, categoryId: 1, note: '   ').problems,
        {FaultProblem.note},
      );
      expect(
        const RoundFault(key: key, categoryId: 1, note: 'مكسور').problems,
        isEmpty,
      );
    });

    test('a photo must have uploaded', () {
      RoundFault with_(UploadState state) => RoundFault(
        key: key,
        categoryId: 1,
        note: 'x',
        photos: [photo(1, state)],
      );
      expect(with_(UploadState.pending).problems, {FaultProblem.photoWaiting});
      expect(with_(UploadState.uploading).problems, {
        FaultProblem.photoWaiting,
      });
      expect(with_(UploadState.failed).problems, {FaultProblem.photoFailed});
      expect(with_(UploadState.uploaded).problems, isEmpty);
    });

    test('becomes a FailedCheckRequest with the trimmed note and media', () {
      final request = RoundFault(
        key: key,
        categoryId: 2,
        note: '  الضوء لا يعمل ',
        photos: [photo(1, UploadState.uploaded, mediaId: 501)],
      ).toRequest();
      expect(
        request,
        const FailedCheckRequest(
          chairId: 11,
          itemId: 1,
          note: 'الضوء لا يعمل',
          categoryId: 2,
          mediaIds: [501],
        ),
      );
      expect(
        const RoundFault(
          key: key,
          photos: [],
        ).canAddPhoto,
        isTrue,
      );
    });
  });

  group('RoundDraft', () {
    test('a chair is unchecked, OK or faulty', () {
      const draft = RoundDraft(
        clinicId: 4,
        kind: RoundKind.morning,
        okChairs: {11},
        faults: [RoundFault(key: (chairId: 12, itemId: 2))],
      );
      expect(draft.markOf(11), ChairMark.ok);
      expect(draft.markOf(12), ChairMark.fault);
      expect(draft.markOf(13), ChairMark.unchecked);
      expect(draft.unchecked(chairs).map((c) => c.id), [13]);
      expect(draft.hasMarks, isTrue);
      expect(draft.faultsOf(12), hasLength(1));
      expect(draft.fault((chairId: 12, itemId: 1)), isNull);
    });

    test('problems: no clinic, no chairs, unchecked chairs, faults', () {
      expect(const RoundDraft(kind: RoundKind.morning).problems(const []), {
        RoundProblem.clinic,
      });
      expect(
        const RoundDraft(clinicId: 4, kind: RoundKind.morning).problems(
          const [],
        ),
        {RoundProblem.noChairs},
      );
      expect(
        const RoundDraft(
          clinicId: 4,
          kind: RoundKind.morning,
          okChairs: {11, 13},
          faults: [RoundFault(key: (chairId: 12, itemId: 1))],
        ).problems(chairs),
        {RoundProblem.faults},
      );
      expect(
        const RoundDraft(
          clinicId: 4,
          kind: RoundKind.morning,
          okChairs: {11},
        ).problems(chairs),
        {RoundProblem.unchecked},
      );
    });

    test('an all-OK round sends no failed check', () {
      const draft = RoundDraft(
        clinicId: 4,
        kind: RoundKind.afternoon,
        okChairs: {11, 12, 13},
      );
      expect(draft.problems(chairs), isEmpty);
      expect(
        draft.toRequest().toJson(),
        <String, Object?>{
          'clinic_id': 4,
          'kind': 'afternoon',
          'failed': <Object?>[],
        },
      );
    });
  });

  group('round times', () {
    final settings = roundLookups().settings;

    test('minutesOf reads HH:MM and HH:MM:SS', () {
      expect(minutesOf('13:00:00'), 780);
      expect(minutesOf('08:30'), 510);
      expect(minutesOf(null), isNull);
      expect(minutesOf('soon'), isNull);
    });

    test('the afternoon round from the afternoon start, else the morning', () {
      expect(roundKindAt(DateTime(2026, 12, 14, 10), settings), RoundKind.morning);
      expect(
        roundKindAt(DateTime(2026, 12, 14, 12, 59), settings),
        RoundKind.morning,
      );
      expect(
        roundKindAt(DateTime(2026, 12, 14, 13), settings),
        RoundKind.afternoon,
      );
    });

    test('noon when the lookups give no afternoon start (To be confirmed)', () {
      final none = roundLookups(noTimes: true).settings;
      expect(roundKindAt(DateTime(2026, 12, 14, 11, 59), none), RoundKind.morning);
      expect(roundKindAt(DateTime(2026, 12, 14, 12), none), RoundKind.afternoon);
      expect(roundWindow(RoundKind.morning, none), isNull);
    });

    test('roundWindow and shortTime', () {
      expect(roundWindow(RoundKind.morning, settings), (
        '08:00:00',
        '10:30:00',
      ));
      expect(roundWindow(RoundKind.afternoon, settings), (
        '13:00:00',
        '15:00:00',
      ));
      expect(shortTime('13:00:00'), '13:00');
      expect(shortTime('13'), '13');
    });
  });
}
