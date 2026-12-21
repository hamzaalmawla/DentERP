import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/student/cases/model/case_file.dart';
import 'package:spu_dental/features/student/cases/model/step_draft.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import 'cases_fixtures.dart';

void main() {
  UploadItem upload(
    int id,
    UploadState state, {
    UploadKind kind = UploadKind.photo,
    int? mediaId,
  }) => UploadItem(
    id: id,
    kind: kind,
    patientId: 51,
    state: state,
    attempts: 0,
    mediaId: mediaId,
    localPath: '',
  );

  CaseFile fileOf(CaseDetail detail) =>
      CaseFile(detail: detail, patient: null, caseTypeName: null);

  StepDraft draftOf(
    Map<String, Object?> step, {
    List<UploadItem> uploads = const [],
    String caseStatus = 'open',
  }) {
    final file = fileOf(aCase(second: step, status: caseStatus));
    return StepDraft.from(
      file: file,
      step: file.step(21)!,
      note: '',
      uploads: uploads,
    );
  }

  group('CaseFile', () {
    test('test_us08_a_case_is_done_only_when_it_is_complete', () {
      final open = fileOf(aCase());
      final ready = fileOf(aCase(second: approvedStepJson(id: 21, order: 2)));
      final done = fileOf(
        aCase(second: approvedStepJson(id: 21, order: 2), status: 'completed'),
      );

      expect((open.approvedSteps, open.isDone), (1, false));
      expect((ready.approvedSteps, ready.isDone), (2, false));
      expect(ready.waitsForConfirmation, isTrue);
      expect((done.approvedSteps, done.isDone), (2, true));
      expect(done.waitsForConfirmation, isFalse);
    });

    test('steps come in template order', () {
      final file = fileOf(
        aCase(first: approvedStepJson(order: 2), second: stepJson(order: 1)),
      );

      expect(file.steps.map((s) => s.order), [1, 2]);
    });

    test('an earlier step that is not approved is found', () {
      final file = fileOf(
        aCase(first: stepJson(id: 20, order: 1), second: stepJson()),
      );

      expect(file.earlierStepWaiting(file.step(21)!), isTrue);
      expect(file.earlierStepWaiting(file.step(20)!), isFalse);
    });
  });

  group('StepDraft', () {
    test('test_us06_a_photo_is_required_when_the_template_says_so', () {
      expect(draftOf(stepJson()).problems, {StepProblem.photoMissing});
      expect(draftOf(stepJson(photo: false)).problems, isEmpty);
      expect(draftOf(stepJson(photo: false, xray: true)).problems, {
        StepProblem.xrayMissing,
      });
    });

    test('an X-ray does not stand in for a photo', () {
      final draft = draftOf(
        stepJson(),
        uploads: [
          upload(1, UploadState.uploaded, kind: UploadKind.xray, mediaId: 5),
        ],
      );

      expect(draft.problems, {StepProblem.photoMissing});
    });

    test('test_us06_every_image_must_be_uploaded_before_sending', () {
      final waiting = draftOf(
        stepJson(),
        uploads: [
          upload(1, UploadState.uploaded, mediaId: 5),
          upload(2, UploadState.uploading),
        ],
      );
      final failed = draftOf(
        stepJson(),
        uploads: [
          upload(1, UploadState.uploaded, mediaId: 5),
          upload(2, UploadState.failed),
        ],
      );

      expect(waiting.problems, {StepProblem.uploadWaiting});
      expect(failed.problems, {StepProblem.uploadFailed});
    });

    test('images already on the step are not sent twice', () {
      final draft = draftOf(
        returnedStepJson(),
        uploads: [
          upload(1, UploadState.uploaded, mediaId: 80),
          upload(2, UploadState.uploaded, mediaId: 81),
        ],
      );

      expect(draft.uploads.map((u) => u.id), [2]);
      expect(draft.toRequest().mediaIds, [81]);
    });

    test('a returned step keeps its first photo, so none is required', () {
      expect(draftOf(returnedStepJson()).problems, isEmpty);
      expect(draftOf(returnedStepJson()).canSubmit, isTrue);
    });

    test('only a pending or returned step of an open case can be sent', () {
      for (final status in ['submitted', 'approved']) {
        final draft = draftOf(stepJson(status: status, photo: false));
        expect(draft.canSubmit, isFalse, reason: status);
        expect(draft.canEdit, isFalse, reason: status);
      }
      expect(
        draftOf(stepJson(photo: false), caseStatus: 'cancelled').canEdit,
        isFalse,
      );
    });
  });
}
