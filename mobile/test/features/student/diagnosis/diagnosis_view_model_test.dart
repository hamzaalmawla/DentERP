import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_checks.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_form.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'diagnosis_fixtures.dart';

void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;
  late ProviderContainer container;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
    container = ProviderContainer(
      overrides: diagnosisOverrides(repository, xrays),
    );
    addTearDown(container.dispose);
  });

  const target = DiagnosisTarget.ofPatient(patientId);
  final provider = diagnosisWizardViewModelProvider(target);

  DiagnosisWizardState current() => container.read(provider).requireValue;

  Future<DiagnosisWizardViewModel> start({bool filled = false}) async {
    if (filled) repository.stored = aDiagnosis(filled: true);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await pumpEventQueue();
    return container.read(provider.notifier);
  }

  group('opening', () {
    test('a patient: reads the patient, then opens their diagnosis', () async {
      await start();
      expect(repository.calls, ['patient 51', 'open 51']);
      expect(current().step, WizardStep.review);
      expect(current().canEdit, isTrue);
      expect(current().hasChanges, isFalse);
    });

    test('a diagnosis by id: reads it, then its patient', () async {
      final byId = diagnosisWizardViewModelProvider(
        const DiagnosisTarget.ofDiagnosis(diagnosisId),
      );
      container.listen(byId, (_, _) {});
      await container.read(byId.future);
      expect(repository.calls, ['diagnosis 12', 'patient 51']);
    });

    test('no diagnosis is started when the patient cannot be read', () async {
      repository
        ..error = const ApiError(code: 'not_found', statusCode: 404)
        ..failing = 'patient';
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
      expect(repository.calls, ['patient 51']);
    });

    test('retry loads it again after a failure', () async {
      repository.error = const ApiError(code: ApiError.networkError);
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
      repository.error = null;
      container.read(provider.notifier).retry();
      await container.read(provider.future);
      expect(current().form.diagnosisId, diagnosisId);
    });

    test('a submitted diagnosis is locked', () async {
      repository.stored = aDiagnosis(status: 'submitted', filled: true);
      final viewModel = await start();
      viewModel.setComplaint('غيره');
      expect(current().canEdit, isFalse);
      expect(current().form.chiefComplaint, isNot('غيره'));
      expect(await viewModel.submit(), isA<DiagnosisSubmitBusy>());
      expect(await viewModel.addXray(MediaSource.camera), XrayPick.cancelled);
    });
  });

  group('each step is checked before the next', () {
    test(
      'test_us11_the_wizard_goes_through_every_f1_section_in_order',
      () async {
        final viewModel = await start();
        viewModel.goTo(WizardStep.complaint);
        final visited = [current().step];
        while (!current().step.isChecklist) {
          switch (current().step) {
            case WizardStep.complaint:
              viewModel.setComplaint('ألم');
            case WizardStep.history:
              for (final id in [1, 2, 3]) {
                viewModel.setAnswer(id, answerNo);
              }
            case WizardStep.softTissue:
              viewModel
                ..setSite(1, isNormal: true)
                ..setSite(2, isNormal: true);
            case WizardStep.diagnosis:
              viewModel
                ..setDiagnosisText('التهاب لب')
                ..addPlanItem(const PlanEntryRequest(treatmentTypeId: 10));
            default:
          }
          expect(viewModel.next(), isTrue);
          visited.add(current().step);
        }
        expect(visited, WizardStep.values);
        expect(current().nextPart, isNull);
      },
    );

    test('a part passed over for a later one is done only when optional', () async {
      final viewModel = await start();
      viewModel
        ..setComplaint('ألم')
        ..setDiagnosisText('التهاب لب');
      expect(current().isDone(WizardStep.chart), isTrue);
      expect(current().isFilled(WizardStep.chart), isFalse);
      expect(current().isDone(WizardStep.softTissue), isFalse);
      expect(current().nextPart, WizardStep.history);
    });

    test('complaint: stays and marks it until it has a text', () async {
      final viewModel = await start();
      viewModel.goTo(WizardStep.complaint);
      expect(current().shownProblemsOf(WizardStep.complaint), isEmpty);
      expect(viewModel.next(), isFalse);
      expect(current().step, WizardStep.complaint);
      expect(current().shownProblemsOf(WizardStep.complaint), {
        DiagnosisProblem.complaintMissing,
      });
      viewModel.setComplaint('ألم');
      expect(viewModel.next(), isTrue);
      expect(current().step, WizardStep.history);
    });

    test('medical history: every yes / no question', () async {
      final viewModel = await start();
      viewModel
        ..goTo(WizardStep.history)
        ..setAnswer(1, answerYes)
        ..setAnswerDetails(1, 'بنسلين')
        ..setAnswer(2, answerNo);
      expect(viewModel.next(), isFalse);
      viewModel.setAnswer(3, answerNo);
      expect(viewModel.next(), isTrue);
      expect(current().form.answerOf(1)!.details, 'بنسلين');
    });

    test('dental chart and indices may be left empty', () async {
      final viewModel = await start();
      viewModel.goTo(WizardStep.chart);
      expect(viewModel.next(), isTrue);
      viewModel.goTo(WizardStep.indices);
      expect(viewModel.next(), isTrue);
    });

    test('soft tissue: every site', () async {
      final viewModel = await start();
      viewModel
        ..goTo(WizardStep.softTissue)
        ..setSite(1, isNormal: true);
      expect(viewModel.next(), isFalse);
      viewModel
        ..setSite(2, isNormal: false)
        ..setSiteNote(2, 'التهاب');
      expect(viewModel.next(), isTrue);
      expect(
        current().form.findingOf(2),
        const SoftTissueFinding(siteId: 2, isNormal: false, note: 'التهاب'),
      );
    });

    test(
      'X-rays: one still uploading does not hold the student back',
      () async {
        final viewModel = await start();
        viewModel.goTo(WizardStep.xrays);
        await viewModel.addXray(MediaSource.camera);
        await pumpEventQueue();
        expect(current().problemsOf(WizardStep.xrays), {
          DiagnosisProblem.xrayWaiting,
        });
        expect(viewModel.next(), isTrue);
      },
    );

    test('diagnosis: a text and at least one plan item', () async {
      final viewModel = await start();
      viewModel
        ..goTo(WizardStep.diagnosis)
        ..setDiagnosisText('التهاب لب');
      expect(viewModel.next(), isFalse);
      viewModel.addPlanItem(const PlanEntryRequest(treatmentTypeId: 10));
      expect(viewModel.next(), isTrue);
      expect(current().step, WizardStep.review);
    });

    test('back returns to the checklist', () async {
      final viewModel = await start();
      viewModel
        ..goTo(WizardStep.chart)
        ..back();
      expect(current().step, WizardStep.review);
      expect(current().hasChanges, isFalse, reason: 'moving changes nothing');
    });
  });

  test('plan items are changed and removed by their place', () async {
    final viewModel = await start();
    viewModel
      ..addPlanItem(const PlanEntryRequest(treatmentTypeId: 10))
      ..addPlanItem(const PlanEntryRequest(treatmentTypeId: 11))
      ..replacePlanItem(
        0,
        const PlanEntryRequest(treatmentTypeId: 10, teeth: [36]),
      )
      ..removePlanItem(1);
    expect(current().form.planItems, const [
      PlanEntryRequest(treatmentTypeId: 10, teeth: [36]),
    ]);
  });

  group('X-rays', () {
    test('an X-ray joins the diagnosis once it has uploaded', () async {
      final viewModel = await start();
      expect(await viewModel.addXray(MediaSource.camera), XrayPick.added);
      await pumpEventQueue();
      expect(xrays.picks, [(MediaSource.camera, diagnosisId, patientId)]);
      expect(current().queued.single.isWaiting, isTrue);
      expect(current().form.xrayMediaIds, isEmpty);

      xrays.setState(1, UploadState.uploaded, mediaId: 70);
      await pumpEventQueue();
      expect(current().queued, isEmpty);
      expect(current().form.xrayMediaIds, [70]);
    });

    test('an uploaded X-ray taken off does not come back', () async {
      final viewModel = await start();
      await viewModel.addXray(MediaSource.gallery);
      await viewModel.addXray(MediaSource.gallery);
      xrays.setState(1, UploadState.uploaded, mediaId: 70);
      await pumpEventQueue();
      viewModel.removeXray(70);
      xrays.setState(2, UploadState.uploaded, mediaId: 71);
      await pumpEventQueue();
      expect(current().form.xrayMediaIds, [71]);
    });

    test('a failed X-ray can be sent again or removed', () async {
      final viewModel = await start();
      await viewModel.addXray(MediaSource.camera);
      xrays.setState(1, UploadState.failed);
      await pumpEventQueue();
      expect(current().problems, contains(DiagnosisProblem.xrayFailed));
      await viewModel.retryXray(1);
      await pumpEventQueue();
      expect(current().queued.single.isWaiting, isTrue);
      await viewModel.removeQueuedXray(1);
      await pumpEventQueue();
      expect(current().queued, isEmpty);
    });

    test('a refused camera, a large image and a cancel say so', () async {
      final viewModel = await start();
      xrays.next = const CameraPermissionDeniedException();
      expect(
        await viewModel.addXray(MediaSource.camera),
        XrayPick.cameraDenied,
      );
      xrays.next = const ImageCompressionException('x.jpg');
      expect(await viewModel.addXray(MediaSource.gallery), XrayPick.tooLarge);
      xrays.next = false;
      expect(await viewModel.addXray(MediaSource.gallery), XrayPick.cancelled);
      expect(current().addingXray, isFalse);
    });

    test(
      'nothing is submitted while a picked X-ray is being prepared',
      () async {
        final viewModel = await start(filled: true);
        viewModel.chooseSupervisor(3);
        xrays.gate = Completer<void>();
        final picking = viewModel.addXray(MediaSource.camera);
        expect(await viewModel.submit(), isA<DiagnosisIncomplete>());
        xrays.gate!.complete();
        await picking;
        expect(repository.saved, isEmpty);
      },
    );
  });

  group('submit', () {
    test('sends the right payload, then the chosen supervisor', () async {
      repository.stored = aDiagnosis(filled: true, xrays: [70]);
      final viewModel = await start();
      viewModel
        ..addPlanItem(
          const PlanEntryRequest(treatmentTypeId: 11, teeth: [21, 11]),
        )
        ..chooseSupervisor(3);
      final outcome = await viewModel.submit();

      expect(outcome, isA<DiagnosisSubmitted>());
      expect(repository.calls.skip(2), [
        'diagnosis 12', // is the server's draft still the one we know?
        'save 12',
        'submit (12, 3)',
      ]);
      expect(repository.saved.single.toJson(), {
        'chief_complaint': 'ألم في الرحى السفلية',
        'medical_history': [
          {'item_id': 1, 'answer': 'yes', 'details': 'بنسلين'},
          {'item_id': 2, 'answer': 'no', 'details': ''},
          {'item_id': 3, 'answer': 'no', 'details': ''},
          {'item_id': 4, 'answer': '', 'details': ''},
        ],
        'tooth_findings': [
          {'tooth': 36, 'code_id': 1},
          {'tooth': 36, 'code_id': 2},
        ],
        'soft_tissue_findings': [
          {'site_id': 1, 'is_normal': true, 'note': ''},
          {'site_id': 2, 'is_normal': false, 'note': 'التهاب'},
        ],
        'soft_tissue_notes': '',
        'index_scores': [
          {'definition_id': 1, 'score': 2},
        ],
        'xray_findings': 'آفة ذروية على 36',
        'xray_media_ids': [70],
        'diagnosis_text': 'التهاب لب غير ردود',
        'plan_items': [
          {
            'id': 5,
            'treatment_type_id': 10,
            'teeth': [36],
            'note': '',
          },
          {
            'treatment_type_id': 11,
            'teeth': [11, 21],
            'note': '',
          },
        ],
      });
      expect(current().status, DiagnosisStatus.submitted);
      expect(current().canEdit, isFalse);
      expect(current().hasChanges, isFalse);
    });

    test('with something missing sends nothing and marks every step', () async {
      final viewModel = await start();
      final outcome = await viewModel.submit();
      expect(
        (outcome as DiagnosisIncomplete).problems,
        contains(DiagnosisProblem.planMissing),
      );
      expect(repository.saved, isEmpty);
      expect(current().shownProblemsOf(WizardStep.diagnosis), hasLength(2));
    });

    test('a refusal keeps the answers and opens the step it names', () async {
      final viewModel = await start(filled: true);
      viewModel.chooseSupervisor(3);
      repository
        ..failing = 'submit'
        ..error = const ApiError(
          code: 'sections_missing',
          statusCode: 400,
          details: {
            'sections': ['medical_history'],
          },
        );
      final outcome = await viewModel.submit();
      expect((outcome as DiagnosisSubmitFailed).error.code, 'sections_missing');
      expect(current().step, WizardStep.history);
      expect(current().submitting, isFalse);
      expect(current().canEdit, isTrue);
    });

    test('a second try changes the plan items the first one saved', () async {
      final viewModel = await start(filled: true);
      viewModel
        ..removePlanItem(0)
        ..addPlanItem(const PlanEntryRequest(treatmentTypeId: 11))
        ..chooseSupervisor(3);
      repository
        ..failing = 'submit'
        ..error = const ApiError(code: ApiError.timeout);
      await viewModel.submit();
      repository.error = null;
      expect(await viewModel.submit(), isA<DiagnosisSubmitted>());
      expect(repository.saved.first.planItems!.single.id, isNull);
      expect(repository.saved.last.planItems!.single.id, 100);
    });

    test(
      'a second tap while sending does nothing, and nothing can be changed',
      () async {
        final viewModel = await start(filled: true);
        viewModel.chooseSupervisor(3);
        repository.gate = Completer<void>();
        final first = viewModel.submit();
        expect(await viewModel.submit(), isA<DiagnosisSubmitBusy>());
        viewModel.setComplaint('غيره');
        expect(current().form.chiefComplaint, isNot('غيره'));
        repository.gate!.complete();
        expect(await first, isA<DiagnosisSubmitted>());
        expect(repository.saved, hasLength(1));
      },
    );
  });
}
