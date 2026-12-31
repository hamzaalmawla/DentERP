import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/maintenance/rounds/model/maintenance_round.dart';
import 'package:spu_dental/features/maintenance/rounds/viewmodel/maintenance_round_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

import 'maintenance_round_fixtures.dart';

void main() {
  late FakeRoundRepository repository;
  late FakeRoundPhotos photos;

  setUp(() {
    repository = FakeRoundRepository();
    photos = FakeRoundPhotos();
  });

  Future<(ProviderContainer, MaintenanceRoundViewModel)> open({
    Lookups? lookups,
    bool lookupsFail = false,
    DateTime? now,
  }) async {
    final container = roundContainer(
      repository,
      photos,
      lookups: lookups,
      lookupsFail: lookupsFail,
      now: now,
    );
    addTearDown(container.dispose);
    final sub = container.listen(maintenanceRoundViewModelProvider, (_, _) {});
    addTearDown(sub.close);
    try {
      await container.read(maintenanceRoundViewModelProvider.future);
    } on Object {
      // A load failure is checked from the state.
    }
    return (
      container,
      container.read(maintenanceRoundViewModelProvider.notifier),
    );
  }

  MaintenanceRoundState stateOf(ProviderContainer container) =>
      container.read(maintenanceRoundViewModelProvider).value!;

  const leak = (chairId: 12, itemId: 2);

  group('loading', () {
    test('the diagnosis and treatment clinics, the checklist, the categories '
        'and the morning round at 10:00', () async {
      final (container, _) = await open();
      final state = stateOf(container);

      expect(state.clinics.map((c) => c.id), [4, 9]);
      expect(state.checklist.map((i) => i.id), [1, 2]);
      expect(state.itemIds, [1, 2]);
      expect(state.categories.map((c) => c.id), [1, 2]);
      expect(state.draft.clinicId, isNull);
      expect(state.draft.kind, RoundKind.morning);
      expect(state.slot, isNull);
      expect(state.hasRestoredPhotos, isFalse);
    });

    test('the afternoon round from its start time', () async {
      final (container, _) = await open(now: DateTime(2026, 12, 14, 13, 30));
      expect(stateOf(container).draft.kind, RoundKind.afternoon);
    });

    test('a single clinic is chosen at once', () async {
      repository.clinicList = [clinic()];
      final (container, _) = await open();
      expect(stateOf(container).draft.clinicId, 4);
      expect(stateOf(container).chairs.map((c) => c.id), [11, 12, 13]);
    });

    test('a failure shows, and refresh loads again', () async {
      repository.error = const ApiError(code: 'network_error');
      final (container, viewModel) = await open();
      expect(
        container.read(maintenanceRoundViewModelProvider).error,
        isA<ApiError>(),
      );

      repository.error = null;
      await viewModel.refresh();
      expect(stateOf(container).clinics, hasLength(2));
      expect(repository.clinicLoads, 2);
    });

    test('a lookups failure shows too', () async {
      final (container, _) = await open(lookupsFail: true);
      expect(container.read(maintenanceRoundViewModelProvider).hasError, true);
    });
  });

  group('marking chairs', () {
    test(
      'test_us18_all_ok_marks_every_chair_in_one_tap_and_sends_one_request',
      () async {
        final (container, viewModel) = await open();
        viewModel
          ..selectClinic(4)
          ..allOk();
        final draft = stateOf(container).draft;
        for (final chair in const [11, 12, 13]) {
          expect(draft.markOf(chair), ChairMark.ok);
        }

        final outcome = await viewModel.submit();

        expect(outcome, isA<RoundSent>());
        expect(repository.submitted, [
          const RoundCreateRequest(
            clinicId: 4,
            kind: RoundKind.morning,
            failed: [],
          ),
        ]);
        final state = stateOf(container);
        expect(state.doneNow, isA<RoundSubmitted>());
        expect((state.doneNow! as RoundSubmitted).round.ticketIds, isEmpty);
        // The marks start again; the same clinic and kind are kept.
        expect(state.draft.hasMarks, isFalse);
        expect(state.draft.clinicId, 4);
      },
    );

    test('test_us18_twenty_chairs_all_ok_in_one_tap', () async {
      repository.clinicList = [clinic(chairs: manyChairs(20))];
      final (container, viewModel) = await open();
      viewModel.allOk();
      final state = stateOf(container);
      expect(state.chairs, hasLength(20));
      expect(state.draft.unchecked(state.chairs), isEmpty);
      expect(await viewModel.submit(), isA<RoundSent>());
      expect(repository.submitted, hasLength(1));
    });

    test('"All OK" keeps a chair with a fault faulty', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..toggleFault(12, 2)
        ..allOk();
      final draft = stateOf(container).draft;
      expect(draft.markOf(11), ChairMark.ok);
      expect(draft.markOf(12), ChairMark.fault);
      expect(draft.markOf(13), ChairMark.ok);
    });

    test(
      'toggleOk marks and clears one chair; a faulty chair is not OK',
      () async {
        final (container, viewModel) = await open();
        viewModel
          ..selectClinic(4)
          ..toggleOk(11);
        expect(stateOf(container).draft.markOf(11), ChairMark.ok);
        viewModel.toggleOk(11);
        expect(stateOf(container).draft.markOf(11), ChairMark.unchecked);

        viewModel
          ..toggleFault(12, 1)
          ..toggleOk(12)
          ..toggleOk(21); // a chair of another clinic
        expect(stateOf(container).draft.markOf(12), ChairMark.fault);
        expect(stateOf(container).draft.okChairs, isEmpty);
      },
    );

    test('a chair left unchecked stops the round', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..toggleOk(11);

      final outcome = await viewModel.submit();

      expect(outcome, isA<RoundInvalid>());
      expect((outcome as RoundInvalid).problems, {RoundProblem.unchecked});
      expect(stateOf(container).shownProblems, {RoundProblem.unchecked});
      expect(repository.submitted, isEmpty);
    });

    test('no clinic stops the round', () async {
      final (_, viewModel) = await open();
      final outcome = await viewModel.submit();
      expect((outcome as RoundInvalid).problems, {RoundProblem.clinic});
    });

    test(
      'changing the clinic clears the marks; changing the kind keeps them',
      () async {
        final (container, viewModel) = await open();
        viewModel
          ..selectClinic(4)
          ..allOk()
          ..selectKind(RoundKind.afternoon);
        expect(stateOf(container).draft.okChairs, {11, 12, 13});
        expect(stateOf(container).draft.kind, RoundKind.afternoon);

        viewModel
          ..selectKind(RoundKind.unknown)
          ..selectClinic(99) // not offered
          ..selectClinic(9);
        final draft = stateOf(container).draft;
        expect(draft.clinicId, 9);
        expect(draft.kind, RoundKind.afternoon);
        expect(draft.hasMarks, isFalse);
      },
    );
  });

  group('faults', () {
    test('test_us18_a_fault_row_needs_a_note', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..toggleFault(12, 2)
        ..allOk()
        ..setCategory(leak, 2);

      final outcome = await viewModel.submit();

      expect((outcome as RoundInvalid).problems, {RoundProblem.faults});
      final state = stateOf(container);
      expect(state.shownFaultProblems(state.draft.fault(leak)!), {
        FaultProblem.note,
      });
      expect(repository.submitted, isEmpty);

      viewModel.setNote(leak, '   ');
      expect(await viewModel.submit(), isA<RoundInvalid>());
      expect(repository.submitted, isEmpty);

      viewModel.setNote(leak, ' الشفط ضعيف ');
      expect(await viewModel.submit(), isA<RoundSent>());
      expect(repository.submitted.single.failed, [
        const FailedCheckRequest(
          chairId: 12,
          itemId: 2,
          note: 'الشفط ضعيف',
          categoryId: 2,
          mediaIds: [],
        ),
      ]);
    });

    test('a fault needs its category', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..toggleFault(12, 2)
        ..allOk()
        ..setNote(leak, 'x')
        ..setCategory(leak, 99); // not in the lookups
      await viewModel.submit();
      final state = stateOf(container);
      expect(state.shownFaultProblems(state.draft.fault(leak)!), {
        FaultProblem.category,
      });
    });

    test(
      'each failed item is its own fault; tapping it again takes it off',
      () async {
        final (container, viewModel) = await open();
        viewModel
          ..selectClinic(4)
          ..toggleOk(12)
          ..toggleFault(12, 1)
          ..toggleFault(12, 2)
          ..toggleFault(12, 3) // not a checklist item
          ..toggleFault(21, 1); // not a chair of this clinic
        var draft = stateOf(container).draft;
        expect(draft.markOf(12), ChairMark.fault);
        expect(draft.faults.map((f) => f.key), [
          (chairId: 12, itemId: 1),
          (chairId: 12, itemId: 2),
        ]);

        viewModel
          ..toggleFault(12, 1)
          ..toggleFault(12, 2);
        draft = stateOf(container).draft;
        expect(draft.faults, isEmpty);
        // Back to "not checked": the technician looks again.
        expect(draft.markOf(12), ChairMark.unchecked);
      },
    );

    test(
      'an empty checklist gives one fault per chair, with no item',
      () async {
        final (container, viewModel) = await open(
          lookups: roundLookups(emptyChecklist: true),
        );
        viewModel
          ..selectClinic(4)
          ..toggleFault(12, 1) // no such item
          ..toggleFault(12, null);
        expect(stateOf(container).itemIds, [null]);
        expect(stateOf(container).draft.faults.single.key, (
          chairId: 12,
          itemId: null,
        ));
      },
    );
  });

  group('fault photos', () {
    Future<(ProviderContainer, MaintenanceRoundViewModel)> withFault() async {
      final opened = await open();
      opened.$2
        ..selectClinic(4)
        ..toggleFault(12, 2)
        ..allOk()
        ..setCategory(leak, 1)
        ..setNote(leak, 'تسرب ماء من الخرطوم');
      return opened;
    }

    test('a photo is queued for the round and sent once uploaded', () async {
      final (container, viewModel) = await withFault();

      expect(
        await viewModel.addPhoto(leak, MediaSource.camera),
        RoundPhotoPick.added,
      );
      await pumpEventQueue();
      expect(photos.picks.single, (MediaSource.camera, leak));
      expect(stateOf(container).hasRestoredPhotos, isFalse);
      expect(stateOf(container).draft.fault(leak)!.photos.single.id, 1);
      expect(
        await viewModel.addPhoto(leak, MediaSource.gallery),
        RoundPhotoPick.full,
      );

      final waiting = await viewModel.submit();
      expect((waiting as RoundInvalid).problems, {RoundProblem.faults});

      photos.setState(1, UploadState.failed);
      await pumpEventQueue();
      final state = stateOf(container);
      expect(state.shownFaultProblems(state.draft.fault(leak)!), {
        FaultProblem.photoFailed,
      });
      await viewModel.retryPhoto(1);
      expect(photos.retried, [1]);

      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();
      expect(photos.released, isEmpty, reason: 'only the queue knows 501 so far');
      expect(await viewModel.submit(), isA<RoundSent>());
      expect(repository.submitted.single.failed!.single.mediaIds, [501]);
      expect(photos.released, {501});
    });

    test('the photo goes with its own fault only', () async {
      final (container, viewModel) = await withFault();
      viewModel.toggleFault(11, 1);
      await viewModel.addPhoto(leak, MediaSource.camera);
      await pumpEventQueue();
      final draft = stateOf(container).draft;
      expect(draft.fault(leak)!.photos, hasLength(1));
      expect(draft.fault((chairId: 11, itemId: 1))!.photos, isEmpty);
    });

    test('removing the photo or the fault drops the photo', () async {
      final (container, viewModel) = await withFault();
      await viewModel.addPhoto(leak, MediaSource.camera);
      await pumpEventQueue();
      await viewModel.removePhoto(1);
      await pumpEventQueue();
      expect(photos.removed, [1]);
      expect(stateOf(container).draft.fault(leak)!.photos, isEmpty);

      await viewModel.addPhoto(leak, MediaSource.camera);
      await pumpEventQueue();
      viewModel.toggleFault(12, 2);
      await pumpEventQueue();
      expect(photos.removed, [1, 2]);
      expect(stateOf(container).draft.fault(leak), isNull);
    });

    test(
      'a fault taken off while the picker is open drops its photo',
      () async {
        final (container, viewModel) = await withFault();
        photos.gate = Completer<void>();
        final pick = viewModel.addPhoto(leak, MediaSource.camera);
        viewModel.toggleFault(12, 2);
        photos.gate!.complete();
        expect(await pick, RoundPhotoPick.full);
        expect(photos.removed, [1]);
        expect(stateOf(container).draft.faults, isEmpty);
      },
    );

    test('cancel, camera refused, too large, no such fault', () async {
      final (_, viewModel) = await withFault();
      photos.next = false;
      expect(
        await viewModel.addPhoto(leak, MediaSource.gallery),
        RoundPhotoPick.cancelled,
      );
      photos.next = const CameraPermissionDeniedException();
      expect(
        await viewModel.addPhoto(leak, MediaSource.camera),
        RoundPhotoPick.cameraDenied,
      );
      photos.next = const ImageCompressionException('/p/x.jpg');
      expect(
        await viewModel.addPhoto(leak, MediaSource.gallery),
        RoundPhotoPick.tooLarge,
      );
      expect(
        await viewModel.addPhoto((chairId: 11, itemId: 1), MediaSource.camera),
        RoundPhotoPick.full,
      );
    });

    test(
      'the photo of a sent round is not on the next one',
      () async {
        final (container, viewModel) = await withFault();
        await viewModel.addPhoto(leak, MediaSource.camera);
        photos.setState(1, UploadState.uploaded, mediaId: 501);
        await pumpEventQueue();
        expect(await viewModel.submit(), isA<RoundSent>());
        viewModel
          ..selectKind(RoundKind.afternoon)
          ..toggleFault(12, 2);
        await pumpEventQueue();
        expect(stateOf(container).draft.fault(leak)!.photos, isEmpty);
      },
    );
  });

  group('a round closed before it was sent', () {
    test('its photo is on its chair when the round is opened again, and is '
        'sent with it', () async {
      final photo = photos.leftBehind(leak);
      final (container, viewModel) = await open();

      var state = stateOf(container);
      expect(state.draft.clinicId, 4, reason: 'the clinic of the photo');
      expect(state.draft.faults.single.key, leak);
      expect(state.draft.faults.single.photos.single.id, photo);
      expect(state.hasRestoredPhotos, isTrue);

      photos.setState(photo, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();
      viewModel
        ..setCategory(leak, 1)
        ..setNote(leak, 'تسرب ماء')
        ..allOk();
      expect(await viewModel.submit(), isA<RoundSent>());
      expect(repository.submitted.single.failed!.single.mediaIds, [501]);
      expect(photos.released, {501});
      await pumpEventQueue();
      state = stateOf(container);
      expect(state.draft.faults, isEmpty);
      expect(state.hasRestoredPhotos, isFalse);
    });

    test('taking the fault off drops the photo', () async {
      photos.leftBehind(leak);
      final (container, viewModel) = await open();
      viewModel.toggleFault(12, 2);
      await pumpEventQueue();
      expect(photos.items, isEmpty);
      expect(stateOf(container).hasRestoredPhotos, isFalse);
    });

    test('a photo of another clinic waits for that clinic', () async {
      photos
        ..leftBehind(leak)
        ..leftBehind((chairId: 21, itemId: 1));
      final (container, viewModel) = await open();
      expect(stateOf(container).draft.faults.single.key, leak);

      // The screen asked first: the marks and photos of clinic 4 go.
      viewModel.selectClinic(9);
      final fault = stateOf(container).draft.faults.single;
      expect(fault.key, (chairId: 21, itemId: 1));
      expect(fault.photos.single.id, 2);
      expect(photos.removed, [1]);
    });

    test('a chair or checklist item that is gone brings no fault, and the '
        'photo is not deleted', () async {
      photos
        ..leftBehind((chairId: 99, itemId: 1))
        ..leftBehind((chairId: 12, itemId: 99));
      final (container, _) = await open();
      expect(stateOf(container).draft.clinicId, isNull);
      expect(stateOf(container).draft.faults, isEmpty);
      expect(photos.items, hasLength(2));
    });
  });

  group('submitting', () {
    test(
      'test_us18_a_second_round_shows_the_already_submitted_message',
      () async {
        repository
          ..error = const ApiError(code: 'round_exists', statusCode: 409)
          ..failing = 'submit';
        final (container, viewModel) = await open();
        viewModel
          ..selectClinic(4)
          ..allOk();

        final outcome = await viewModel.submit();

        expect(outcome, isA<RoundExists>());
        final state = stateOf(container);
        expect(state.doneNow, isA<RoundAlreadySubmitted>());
        expect(state.submitting, isFalse);
        // Nothing more is sent for this clinic, kind and day.
        expect(await viewModel.submit(), isA<RoundBusy>());
        expect(repository.submitted, hasLength(1));

        // The afternoon round of the same clinic can still be done.
        viewModel.selectKind(RoundKind.afternoon);
        expect(stateOf(container).doneNow, isNull);
        expect(stateOf(container).draft.okChairs, {11, 12, 13});
      },
    );

    test('a sent round stays done after a reload', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..allOk();
      await viewModel.submit();
      await viewModel.refresh();
      expect(stateOf(container).doneNow, isA<RoundSubmitted>());
      expect(stateOf(container).draft.clinicId, 4);
    });

    test('another refusal keeps the marks', () async {
      repository
        ..error = const ApiError(code: 'chair_not_in_clinic')
        ..failing = 'submit';
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..allOk();

      final outcome = await viewModel.submit();

      expect(outcome, isA<RoundFailed>());
      expect((outcome as RoundFailed).error.code, 'chair_not_in_clinic');
      final state = stateOf(container);
      expect(state.doneNow, isNull);
      expect(state.submitting, isFalse);
      expect(state.draft.okChairs, {11, 12, 13});
    });

    test('a second tap while sending does nothing', () async {
      final (container, viewModel) = await open();
      viewModel
        ..selectClinic(4)
        ..allOk();
      repository.gate = Completer<void>();

      final first = viewModel.submit();
      expect(stateOf(container).submitting, isTrue);
      expect(await viewModel.submit(), isA<RoundBusy>());
      repository.gate!.complete();
      expect(await first, isA<RoundSent>());
      expect(repository.submitted, hasLength(1));
    });
  });
}
