import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/supervisor/report_fault/model/fault_photos.dart';
import 'package:spu_dental/features/supervisor/report_fault/model/fault_report.dart';
import 'package:spu_dental/features/supervisor/report_fault/viewmodel/report_fault_view_model.dart';

import 'report_fault_fixtures.dart';

void main() {
  late FakeReportFaultRepository repository;
  late FakeFaultPhotos photos;

  setUp(() {
    repository = FakeReportFaultRepository();
    photos = FakeFaultPhotos();
  });

  Future<(ProviderContainer, ReportFaultViewModel)> open({
    bool lookupsFail = false,
  }) async {
    final container = reportFaultContainer(
      repository,
      photos,
      lookupsFail: lookupsFail,
    );
    addTearDown(container.dispose);
    final sub = container.listen(reportFaultViewModelProvider, (_, _) {});
    addTearDown(sub.close);
    try {
      await container.read(reportFaultViewModelProvider.future);
    } on Object {
      // A load failure is checked from the state.
    }
    return (container, container.read(reportFaultViewModelProvider.notifier));
  }

  ReportFaultState stateOf(ProviderContainer container) =>
      container.read(reportFaultViewModelProvider).value!;

  /// A draft for chair 11 of clinic 4, a leak, with [note].
  Future<(ProviderContainer, ReportFaultViewModel)> filled({
    String note = 'الكرسي يسرب ماء',
  }) async {
    final (container, viewModel) = await open();
    viewModel
      ..selectClinic(4)
      ..selectChair(11)
      ..selectCategory(1)
      ..setNote(note);
    return (container, viewModel);
  }

  group('loading', () {
    test(
      'offers the diagnosis and treatment clinics and the fault categories',
      () async {
        final (container, _) = await open();

        final state = stateOf(container);
        expect(state.clinics.map((c) => c.id), [4, 9]);
        expect(state.categories.map((c) => c.id), [1, 2]);
        expect(state.draft.clinicId, isNull);
        expect(state.chairs, isEmpty);
      },
    );

    test('a supervisor with one clinic gets it chosen', () async {
      repository.clinicList = [clinic()];
      final (container, _) = await open();

      expect(stateOf(container).draft.clinicId, 4);
      expect(stateOf(container).chairs.map((c) => c.number), [1, 2, 3]);
    });

    test('a failed load is an error, and refresh loads again', () async {
      repository.error = const ApiError(code: ApiError.networkError);
      final (container, viewModel) = await open();
      expect(container.read(reportFaultViewModelProvider).hasError, isTrue);

      repository.error = null;
      await viewModel.refresh();

      expect(
        container.read(reportFaultViewModelProvider).value!.clinics,
        hasLength(2),
      );
    });

    test('lookups that cannot be loaded are an error', () async {
      final (container, _) = await open(lookupsFail: true);

      expect(container.read(reportFaultViewModelProvider).hasError, isTrue);
    });
  });

  group('choosing', () {
    test('the chairs of the chosen clinic, by number; another clinic drops the chair', () async {
      final (container, viewModel) = await open();

      viewModel
        ..selectClinic(4)
        ..selectChair(13);
      expect(stateOf(container).chairs.map((c) => c.id), [11, 12, 13]);
      expect(stateOf(container).draft.chairId, 13);

      viewModel.selectClinic(9);
      expect(stateOf(container).draft.chairId, isNull);
      expect(stateOf(container).chairs.map((c) => c.id), [21]);
    });

    test('a chair or clinic not offered is ignored', () async {
      final (container, viewModel) = await open();

      viewModel
        ..selectClinic(3) // a lab
        ..selectChair(11); // no clinic chosen
      expect(stateOf(container).draft.clinicId, isNull);
      expect(stateOf(container).draft.chairId, isNull);

      viewModel
        ..selectClinic(4)
        ..selectChair(21) // clinic 9's chair
        ..selectCategory(99);
      expect(stateOf(container).draft.chairId, isNull);
      expect(stateOf(container).draft.categoryId, isNull);
    });

    test(
      'the chosen category says whether it takes the chair out of service',
      () async {
        final (container, viewModel) = await open();

        viewModel.selectCategory(1);
        expect(stateOf(container).category!.blocksChair, isTrue);
        viewModel.selectCategory(2);
        expect(stateOf(container).category!.blocksChair, isFalse);
      },
    );
  });

  group('the note is required', () {
    test('an empty or blank note is not sent', () async {
      final (container, viewModel) = await filled(note: '   ');

      final outcome = await viewModel.submit();

      expect(outcome, isA<ReportFaultInvalid>());
      expect((outcome as ReportFaultInvalid).problems, {FaultProblem.note});
      expect(repository.reports, isEmpty);
      expect(stateOf(container).showProblems, isTrue);
    });

    test('a report with nothing chosen names every missing part', () async {
      final (_, viewModel) = await open();

      final outcome = await viewModel.submit() as ReportFaultInvalid;

      expect(outcome.problems, {
        FaultProblem.chair,
        FaultProblem.category,
        FaultProblem.note,
      });
      expect(repository.reports, isEmpty);
    });

    test(
      'with a note it opens a ticket once, the note trimmed, no photos',
      () async {
        final (_, viewModel) = await filled(note: '  الكرسي يسرب ماء \n');

        final outcome = await viewModel.submit();

        expect(outcome, isA<ReportFaultSent>());
        expect((outcome as ReportFaultSent).ticket.id, 70);
        final request = repository.reports.single;
        expect(request.chairId, 11);
        expect(request.categoryId, 1);
        expect(request.description, 'الكرسي يسرب ماء');
        expect(request.mediaIds, isEmpty);
      },
    );
  });

  group('the photo goes through the upload queue', () {
    test(
      'a picked photo is queued for this report and shown waiting',
      () async {
        final (container, viewModel) = await filled();

        final result = await viewModel.addPhoto(MediaSource.camera);
        await pumpEventQueue();

        expect(result, PhotoPick.added);
        expect(photos.picks.single, (MediaSource.camera, faultPhotosOwner));
        final photo = stateOf(container).draft.photos.single;
        expect(photo.isWaiting, isTrue);
        expect(photo.patientId, noPatientId);
      },
    );

    test(
      'a waiting photo holds the report; once uploaded its media id is sent',
      () async {
        final (container, viewModel) = await filled();
        await viewModel.addPhoto(MediaSource.gallery);
        await pumpEventQueue();

        final waiting = await viewModel.submit() as ReportFaultInvalid;
        expect(waiting.problems, {FaultProblem.photoWaiting});
        expect(repository.reports, isEmpty);

        photos.setState(1, UploadState.uploaded, mediaId: 501);
        await pumpEventQueue();
        expect(stateOf(container).draft.problems, isEmpty);

        expect(photos.released, isEmpty, reason: 'only the queue knows 501');
        expect(await viewModel.submit(), isA<ReportFaultSent>());
        expect(repository.reports.single.mediaIds, [501]);
        expect(photos.released, {501});
      },
    );

    test('a failed photo holds the report until retried or removed', () async {
      final (container, viewModel) = await filled();
      await viewModel.addPhoto(MediaSource.camera);
      photos.setState(1, UploadState.failed);
      await pumpEventQueue();

      expect((await viewModel.submit() as ReportFaultInvalid).problems, {
        FaultProblem.photoFailed,
      });

      await viewModel.retryPhoto(1);
      await pumpEventQueue();
      expect(photos.retried, [1]);
      expect(stateOf(container).draft.photos.single.isWaiting, isTrue);

      await viewModel.removePhoto(1);
      await pumpEventQueue();
      expect(photos.removed, [1]);
      expect(stateOf(container).draft.photos, isEmpty);
      expect(await viewModel.submit(), isA<ReportFaultSent>());
      expect(repository.reports.single.mediaIds, isEmpty);
    });

    test('an uploaded photo removed from the report is not sent', () async {
      final (container, viewModel) = await filled();
      await viewModel.addPhoto(MediaSource.camera);
      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();

      await viewModel.removePhoto(1);
      await pumpEventQueue();

      expect(stateOf(container).draft.photos, isEmpty);
      await viewModel.submit();
      expect(repository.reports.single.mediaIds, isEmpty);
    });

    test('one photo per report; a cancelled picker queues nothing', () async {
      final (container, viewModel) = await filled();

      photos.next = false;
      expect(await viewModel.addPhoto(MediaSource.camera), PhotoPick.cancelled);
      expect(stateOf(container).draft.photos, isEmpty);

      photos.next = true;
      await viewModel.addPhoto(MediaSource.camera);
      await pumpEventQueue();
      expect(await viewModel.addPhoto(MediaSource.camera), PhotoPick.full);
      expect(photos.picks, hasLength(2));
    });

    test('a refused camera and an image too large are told apart', () async {
      final (_, viewModel) = await filled();

      photos.next = const CameraPermissionDeniedException();
      expect(
        await viewModel.addPhoto(MediaSource.camera),
        PhotoPick.cameraDenied,
      );

      photos.next = const ImageCompressionException('/tmp/big.jpg');
      expect(await viewModel.addPhoto(MediaSource.gallery), PhotoPick.tooLarge);
    });
  });

  group('sending', () {
    test('after a report the form starts again, in the same clinic, without its photo', () async {
      final (container, viewModel) = await filled();
      await viewModel.addPhoto(MediaSource.camera);
      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();

      await viewModel.submit();
      await pumpEventQueue();

      final draft = stateOf(container).draft;
      expect(draft.clinicId, 4);
      expect(draft.chairId, isNull);
      expect(draft.categoryId, isNull);
      expect(draft.note, isEmpty);
      expect(draft.photos, isEmpty);
      expect(stateOf(container).showProblems, isFalse);

      expect(stateOf(container).hasRestoredPhoto, isFalse);
      await viewModel.addPhoto(MediaSource.camera);
      await pumpEventQueue();
      expect(stateOf(container).draft.photos.single.id, 2);
    });

    test('the photo of a report closed before it was sent is on the next one', () async {
      final photo = photos.leftBehind(faultPhotosOwner);
      final (container, viewModel) = await filled();
      expect(stateOf(container).draft.photos.single.id, photo);
      expect(stateOf(container).hasRestoredPhoto, isTrue);

      photos.setState(photo, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();
      expect(await viewModel.submit(), isA<ReportFaultSent>());
      expect(repository.reports.single.mediaIds, [501]);
      expect(photos.released, {501});
      expect(stateOf(container).hasRestoredPhoto, isFalse);
    });

    test('or it is removed', () async {
      final photo = photos.leftBehind(faultPhotosOwner);
      final (container, viewModel) = await filled();
      await viewModel.removePhoto(photo);
      await pumpEventQueue();
      expect(photos.itemsOf(faultPhotosOwner), isEmpty);
      expect(stateOf(container).draft.photos, isEmpty);
      expect(stateOf(container).hasRestoredPhoto, isFalse);
    });

    test('sends once while a report is on its way', () async {
      final (container, viewModel) = await filled();
      repository.gate = Completer<void>();

      final first = viewModel.submit();
      expect(stateOf(container).submitting, isTrue);
      final second = await viewModel.submit();
      repository.gate!.complete();

      expect(await first, isA<ReportFaultSent>());
      expect(second, isA<ReportFaultBusy>());
      expect(repository.reports, hasLength(1));
      expect(stateOf(container).submitting, isFalse);
    });

    test('an API refusal keeps the draft and returns the error', () async {
      final (container, viewModel) = await filled();
      repository
        ..error = const ApiError(code: 'not_found', statusCode: 404)
        ..failing = 'report';

      final outcome = await viewModel.submit();

      expect((outcome as ReportFaultFailed).error.code, 'not_found');
      final draft = stateOf(container).draft;
      expect(draft.chairId, 11);
      expect(draft.note, 'الكرسي يسرب ماء');
      expect(stateOf(container).submitting, isFalse);
    });
  });
}
