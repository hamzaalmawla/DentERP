import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/student/cases/model/step_draft.dart';
import 'package:spu_dental/features/student/cases/viewmodel/case_view_model.dart';
import 'package:spu_dental/features/student/cases/viewmodel/step_submit_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'cases_fixtures.dart';

void main() {
  late FakeCasesRepository repository;
  late FakeStepPhotos photos;
  late ProviderContainer container;

  final caseProvider = caseViewModelProvider(9);
  final stepProvider = stepSubmitViewModelProvider((caseId: 9, stepId: 21));

  void open(FakeCasesRepository fake, {bool lookupsFail = false}) {
    repository = fake;
    photos = FakeStepPhotos();
    container = ProviderContainer(
      overrides: casesOverrides(repository, photos, lookupsFail: lookupsFail),
    );
    addTearDown(container.dispose);
  }

  group('CaseViewModel', () {
    test('loads the case, the patient and the case type', () async {
      open(FakeCasesRepository());
      container.listen(caseProvider, (_, _) {});

      final file = await container.read(caseProvider.future);

      expect(file.patient!.patient.fullName, 'سامر الخطيب');
      expect(file.patient!.alerts, hasLength(1));
      expect(file.caseTypeName, 'معالجة لبية');
      expect(file.steps, hasLength(2));
    });

    test('a patient no longer assigned leaves the case readable', () async {
      open(
        FakeCasesRepository(aCase(status: 'completed'))
          ..errors['patient'] = const ApiError(
            code: 'not_found',
            statusCode: 404,
          ),
      );
      container.listen(caseProvider, (_, _) {});

      final file = await container.read(caseProvider.future);

      expect(file.patient, isNull);
      expect(file.steps, hasLength(2));
    });

    test(
      'alerts that could not be read are an error, never left out',
      () async {
        open(
          FakeCasesRepository()
            ..errors['patient'] = const ApiError(code: ApiError.networkError),
        );
        container.listen(caseProvider, (_, _) {});

        await expectLater(
          container.read(caseProvider.future),
          throwsA(isA<ApiError>()),
        );
      },
    );

    test('without the lookups the case type has no name', () async {
      open(FakeCasesRepository(), lookupsFail: true);
      container.listen(caseProvider, (_, _) {});

      expect((await container.read(caseProvider.future)).caseTypeName, isNull);
    });

    test('refresh after a failure loads the case again', () async {
      open(
        FakeCasesRepository()
          ..errors['case'] = const ApiError(code: ApiError.networkError),
      );
      container.listen(caseProvider, (_, _) {});
      await expectLater(
        container.read(caseProvider.future),
        throwsA(isA<ApiError>()),
      );

      repository.errors.clear();
      await container.read(caseProvider.notifier).refresh();

      expect(container.read(caseProvider).hasValue, isTrue);
      expect(repository.caseLoads, 2);
    });
  });

  group('StepSubmitViewModel', () {
    late StepSubmitViewModel viewModel;

    Future<void> openStep(FakeCasesRepository fake) async {
      open(fake);
      container.listen(stepProvider, (_, _) {});
      await container.read(stepProvider.future);
      await pumpEventQueue();
      viewModel = container.read(stepProvider.notifier);
    }

    StepSubmitState state() => container.read(stepProvider).requireValue;

    test(
      'test_us06_submit_waits_until_the_required_photo_is_uploaded',
      () async {
        await openStep(FakeCasesRepository());
        expect(state().canSubmit, isFalse);
        expect(await viewModel.submit(), isA<StepSubmitNotReady>());

        final pick = await viewModel.addPhoto(
          UploadKind.photo,
          MediaSource.camera,
        );
        await pumpEventQueue();
        expect(pick, StepPhotoPick.added);
        expect(photos.picks.single, (
          source: MediaSource.camera,
          kind: UploadKind.photo,
          patientId: 51,
        ));
        expect(state().draft!.problems, {StepProblem.uploadWaiting});
        expect(await viewModel.submit(), isA<StepSubmitNotReady>());
        expect(repository.submitted, isEmpty);

        photos.setState(1, UploadState.uploaded, mediaId: 501);
        await pumpEventQueue();
        expect(state().canSubmit, isTrue);
      },
    );

    test('test_us06_a_sent_step_is_waiting_for_approval', () async {
      await openStep(FakeCasesRepository());
      photos.seed(21, UploadState.uploaded, mediaId: 501);
      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();
      viewModel.setNote('  تم التحضير  ');

      expect(await viewModel.submit(), isA<StepSubmitDone>());
      await pumpEventQueue();

      final (stepId, request) = repository.submitted.single;
      expect(stepId, 21);
      expect(request.note, 'تم التحضير');
      expect(request.mediaIds, [501]);
      expect(photos.released, contains(501));
      expect(state().draft!.step.status, StepStatus.submitted);
      expect(state().draft!.uploads, isEmpty);
      final file = container.read(caseProvider).requireValue;
      expect(file.step(21)!.status, StepStatus.submitted);
      // The answer is enough: the case is not loaded again.
      expect(repository.caseLoads, 1);
    });

    test('a returned step starts from its note and is sent again', () async {
      await openStep(FakeCasesRepository(aCase(second: returnedStepJson())));
      expect(state().draft!.note, 'تم التحضير');
      expect(state().draft!.step.comment, 'الصورة غير واضحة، أعد التصوير');

      photos.seed(21, UploadState.uploaded, mediaId: 90);
      photos.setState(1, UploadState.uploaded, mediaId: 90);
      await pumpEventQueue();
      expect(await viewModel.submit(), isA<StepSubmitDone>());

      expect(repository.submitted.single.$2.mediaIds, [90]);
      expect(repository.stored.steps.last.mediaIds, [80, 90]);
    });

    test('a second tap while sending sends nothing', () async {
      await openStep(FakeCasesRepository(aCase(second: returnedStepJson())));
      repository.gate = Completer<void>();

      final first = viewModel.submit();
      expect(state().busy, isTrue);
      expect(state().canSubmit, isFalse);
      expect(await viewModel.submit(), isA<StepSubmitBusy>());
      repository.gate!.complete();

      expect(await first, isA<StepSubmitDone>());
      expect(repository.submitted, hasLength(1));
      expect(state().busy, isFalse);
    });

    test('leaving the screen while sending still updates the case', () async {
      open(FakeCasesRepository(aCase(second: returnedStepJson())));
      container.listen(caseProvider, (_, _) {});
      final screen = container.listen(stepProvider, (_, _) {});
      await container.read(stepProvider.future);
      repository.gate = Completer<void>();

      final sending = container.read(stepProvider.notifier).submit();
      screen.close();
      await pumpEventQueue();
      repository.gate!.complete();
      await sending;

      final file = container.read(caseProvider).requireValue;
      expect(file.step(21)!.status, StepStatus.submitted);
    });

    test('a refusal keeps the note and the photos', () async {
      await openStep(FakeCasesRepository(aCase(second: returnedStepJson())));
      repository.errors['submit'] = const ApiError(
        code: 'step_out_of_order',
        statusCode: 400,
      );
      viewModel.setNote('ملاحظة جديدة');

      final outcome = await viewModel.submit();

      expect((outcome as StepSubmitFailed).error.code, 'step_out_of_order');
      expect(state().draft!.note, 'ملاحظة جديدة');
      expect(state().canSubmit, isTrue);
      expect(repository.caseLoads, 1);
    });

    test('a step that moved on the server is loaded again', () async {
      // The first answer was lost: the server has the step already.
      await openStep(FakeCasesRepository(aCase(second: returnedStepJson())));
      repository
        ..stored = aCase(second: stepJson(status: 'submitted'))
        ..errors['submit'] = const ApiError(
          code: 'step_status',
          statusCode: 409,
        );

      expect(await viewModel.submit(), isA<StepSubmitFailed>());
      await pumpEventQueue();

      expect(repository.caseLoads, 2);
      expect(state().draft!.step.status, StepStatus.submitted);
    });

    test('the note survives a reload of the case', () async {
      await openStep(FakeCasesRepository());
      viewModel.setNote('مسودة');

      await container.read(caseProvider.notifier).refresh();
      await container.read(stepProvider.future);

      expect(state().draft!.note, 'مسودة');
    });

    test('an uploaded image taken off stays off when reopened', () async {
      await openStep(FakeCasesRepository());
      photos.seed(21, UploadState.uploaded, mediaId: 501);
      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await pumpEventQueue();
      expect(state().draft!.uploads, hasLength(1));

      await viewModel.removePhoto(1);
      expect(state().draft!.uploads, isEmpty);
      container.invalidate(stepProvider);
      await container.read(stepProvider.future);
      await pumpEventQueue();

      expect(state().draft!.uploads, isEmpty);
      expect(state().canSubmit, isFalse);
    });

    test('a failed image is sent again on retry', () async {
      await openStep(FakeCasesRepository());
      photos.seed(21, UploadState.failed);
      photos.setState(1, UploadState.failed);
      await pumpEventQueue();
      expect(state().draft!.problems, contains(StepProblem.uploadFailed));

      await viewModel.retryPhoto(1);
      await pumpEventQueue();

      expect(photos.retried, [1]);
      expect(state().draft!.problems, {StepProblem.uploadWaiting});
    });

    test('the picker says why there is no image', () async {
      await openStep(FakeCasesRepository());
      Future<StepPhotoPick> pick(Object next) {
        photos.next = next;
        return viewModel.addPhoto(UploadKind.xray, MediaSource.gallery);
      }

      expect(await pick(false), StepPhotoPick.cancelled);
      expect(
        await pick(const CameraPermissionDeniedException()),
        StepPhotoPick.cameraDenied,
      );
      expect(
        await pick(const ImageCompressionException('x')),
        StepPhotoPick.tooLarge,
      );
    });

    test('no image is added to a step that cannot be sent', () async {
      await openStep(
        FakeCasesRepository(aCase(second: stepJson(status: 'submitted'))),
      );

      expect(
        await viewModel.addPhoto(UploadKind.photo, MediaSource.camera),
        StepPhotoPick.notAllowed,
      );
      expect(photos.picks, isEmpty);
    });

    test('a step the case does not have gives no draft', () async {
      open(FakeCasesRepository());
      final missing = stepSubmitViewModelProvider((caseId: 9, stepId: 99));
      container.listen(missing, (_, _) {});

      expect((await container.read(missing.future)).draft, isNull);
    });
  });
}
