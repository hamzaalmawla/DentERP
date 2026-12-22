import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_checks.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_form.dart';
import 'package:spu_dental/features/student/diagnosis/model/local_draft.dart';
import 'package:spu_dental/features/student/diagnosis/model/logged_in_user.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/patients.dart';

import 'diagnosis_fixtures.dart';

void main() {
  Set<DiagnosisProblem> problems(DiagnosisForm form) =>
      diagnosisProblems(form, wizardLookups);

  group('problems: what each step needs', () {
    test('an empty form misses every required section and nothing else', () {
      expect(problems(emptyForm()), {
        DiagnosisProblem.complaintMissing,
        DiagnosisProblem.historyUnanswered,
        DiagnosisProblem.softTissueUnexamined,
        DiagnosisProblem.diagnosisMissing,
        DiagnosisProblem.planMissing,
        DiagnosisProblem.supervisorMissing,
      });
    });

    test(
      'a complete form has none; chart, indices and X-rays may be empty',
      () {
        expect(problems(completeForm()), isEmpty);
        expect(
          problems(
            completeForm().copyWith(
              toothFindings: const [],
              indexScores: const [],
              xrayFindings: '',
            ),
          ),
          isEmpty,
        );
      },
    );

    test('blank text does not fill the complaint or the diagnosis', () {
      expect(problems(completeForm().copyWith(chiefComplaint: ' \n')), {
        DiagnosisProblem.complaintMissing,
      });
      expect(problems(completeForm().copyWith(diagnosisText: '  ')), {
        DiagnosisProblem.diagnosisMissing,
      });
    });

    test(
      'every yes / no question needs an answer; a text question does not',
      () {
        final form = emptyForm()
            .withAnswer(const HistoryAnswer(itemId: 1, answer: answerYes))
            .withAnswer(const HistoryAnswer(itemId: 2, answer: answerNo));
        expect(unansweredQuestions(form, wizardLookups), {3});
        expect(
          unansweredQuestions(
            form.withAnswer(const HistoryAnswer(itemId: 3, answer: answerNo)),
            wizardLookups,
          ),
          isEmpty,
        );
      },
    );

    test('every soft tissue site is examined', () {
      final form = emptyForm().withFinding(
        const SoftTissueFinding(siteId: 2, isNormal: true),
      );
      expect(unexaminedSites(form, wizardLookups), {1});
    });

    test('an X-ray waiting, failed or being prepared stops the submission', () {
      Set<DiagnosisProblem> of(UploadState state) => diagnosisProblems(
        completeForm(),
        wizardLookups,
        uploads: [FakeDiagnosisXrays.item(1, state)],
      );
      expect(of(UploadState.pending), {DiagnosisProblem.xrayWaiting});
      expect(of(UploadState.uploading), {DiagnosisProblem.xrayWaiting});
      expect(of(UploadState.failed), {DiagnosisProblem.xrayFailed});
      expect(of(UploadState.uploaded), isEmpty);
      expect(
        diagnosisProblems(completeForm(), wizardLookups, addingXray: true),
        {DiagnosisProblem.xrayWaiting},
      );
    });
  });

  group('the request', () {
    test('trims texts, sorts teeth and answers a blank text question', () {
      final form = completeForm().copyWith(
        chiefComplaint: ' ألم ',
        planItems: const [
          PlanEntryRequest(
            treatmentTypeId: 10,
            teeth: [46, 36],
            note: ' عاجل ',
          ),
        ],
      );
      final json = form.toRequest(wizardLookups).toJson();
      expect(json['chief_complaint'], 'ألم');
      expect(json['plan_items'], [
        {
          'treatment_type_id': 10,
          'teeth': [36, 46],
          'note': 'عاجل',
        },
      ]);
      expect(
        json['medical_history'],
        contains(equals({'item_id': 4, 'answer': '', 'details': ''})),
      );
    });

    test('keeps details only for a yes to a question that asks for them', () {
      HistoryAnswer sent(int itemId, String answer) => emptyForm()
          .withAnswer(
            HistoryAnswer(itemId: itemId, answer: answer, details: 'بنسلين'),
          )
          .toRequest(wizardLookups)
          .medicalHistory!
          .firstWhere((a) => a.itemId == itemId);
      expect(sent(allergy.id, answerYes).details, 'بنسلين');
      expect(sent(allergy.id, answerNo).details, '');
      expect(sent(smoking.id, answerYes).details, '');
    });

    test('drops the note of a site marked normal again', () {
      final form = emptyForm().withFinding(
        const SoftTissueFinding(siteId: 1, isNormal: true, note: 'قرحة'),
      );
      expect(form.toRequest(wizardLookups).softTissueFindings, const [
        SoftTissueFinding(siteId: 1, isNormal: true),
      ]);
    });

    test('leaves out rows whose lookup row is gone', () {
      final form = completeForm().copyWith(
        toothFindings: const [ToothFinding(tooth: 11, codeId: 99)],
        indexScores: const [IndexScore(definitionId: 99, score: 1)],
        softTissueFindings: const [
          SoftTissueFinding(siteId: 99, isNormal: true),
        ],
        medicalHistory: const [HistoryAnswer(itemId: 99, answer: answerYes)],
      );
      final request = form.toRequest(wizardLookups);
      expect(request.toothFindings, isEmpty);
      expect(request.indexScores, isEmpty);
      expect(request.softTissueFindings, isEmpty);
      expect(request.medicalHistory!.map((a) => a.itemId), [4]);
    });

    test(
      'test_us11_an_index_score_outside_the_configured_range_is_never_sent',
      () {
        final form = completeForm().copyWith(
          indexScores: const [
            IndexScore(
              definitionId: 1,
              score: 3,
            ), // site 1 is configured to 0–2
            IndexScore(definitionId: 2, score: 3),
            IndexScore(definitionId: 3, score: -1),
          ],
        );
        expect(form.toRequest(wizardLookups).indexScores, const [
          IndexScore(definitionId: 2, score: 3),
        ]);
      },
    );
  });

  // The other half of "a draft survives closing the app", storing it on the phone, is
  // P2.4e (T-DEKN1XH2PSDPH).
  test('test_us11_the_whole_draft_survives_being_stored_as_json', () {
    final form = completeForm().copyWith(
      step: WizardStep.indices,
      softTissueNotes: 'ملاحظة',
      xrayMediaIds: const [70, 71],
      removedMediaIds: const [69],
    );
    final stored = jsonEncode(form.toJson());
    final restored = DiagnosisForm.fromJson(
      jsonDecode(stored) as Map<String, dynamic>,
    );
    expect(restored, form);
    expect(restored.step, WizardStep.indices);
    expect(restored.supervisorId, 3);
    expect(restored.toRequest(wizardLookups), form.toRequest(wizardLookups));
  });

  group('medical alerts (US-12)', () {
    List<MedicalAlert> alerts(
      DiagnosisForm form, [
      List<MedicalAlert> recorded = const [],
    ]) => medicalAlerts(form, wizardLookups, recorded);

    test(
      'test_us12_a_yes_to_an_alert_question_is_an_alert_with_its_details',
      () {
        final form = emptyForm()
            .withAnswer(
              const HistoryAnswer(
                itemId: 1,
                answer: answerYes,
                details: 'بنسلين',
              ),
            )
            .withAnswer(const HistoryAnswer(itemId: 3, answer: answerYes));
        expect(alerts(form), [recordedAlert]);
      },
    );

    test('test_us12_any_text_for_an_alert_text_question_is_an_alert', () {
      final form = emptyForm().withAnswer(
        const HistoryAnswer(itemId: 4, answer: 'وارفارين'),
      );
      expect(alerts(form).single.details, 'وارفارين');
      expect(
        alerts(form.withAnswer(const HistoryAnswer(itemId: 4, answer: ' '))),
        isEmpty,
      );
    });

    test('a recorded alert stays until its question is answered no', () {
      expect(alerts(emptyForm(), const [recordedAlert]), [recordedAlert]);
      expect(
        alerts(
          emptyForm().withAnswer(
            const HistoryAnswer(itemId: 1, answer: answerNo),
          ),
          const [recordedAlert],
        ),
        isEmpty,
      );
    });

    test('a recorded alert whose question is no longer asked stays', () {
      const old = MedicalAlert(itemId: 99, question: 'قديم', details: '');
      expect(alerts(completeForm(), const [old]), contains(old));
    });
  });

  test('each section the API names has its step', () {
    expect(WizardStep.ofSection('plan_items'), WizardStep.diagnosis);
    expect(WizardStep.ofSection('soft_tissue_findings'), WizardStep.softTissue);
    expect(WizardStep.ofSection('supervisor_id'), WizardStep.review);
    expect(WizardStep.ofSection(null), isNull);
  });

  group('the draft on the phone', () {
    LocalDraft draft() => LocalDraft.ofServer(
      aDiagnosis(status: 'returned', filled: true, comment: 'أعد الفحص'),
      aPatient(withAlert: true),
    );

    test('is the same after storing it', () {
      final stored = draft().copyWith(
        form: completeForm(),
        sent: emptyForm(),
        synced: false,
        replaced: true,
      );
      final read = LocalDraft.fromJson(
        jsonDecode(jsonEncode(stored.toJson())) as Map<String, dynamic>,
      );
      expect(read.toJson(), stored.toJson());
      expect(read.alerts, [recordedAlert]);
      expect(read.status, DiagnosisStatus.returned);
    });

    test('the order of rows and plan item ids are no difference', () {
      final form = completeForm();
      final same = form.copyWith(
        toothFindings: form.toothFindings.reversed.toList(),
        planItems: [form.planItems.single.copyWith(id: null)],
        step: WizardStep.review,
      );
      expect(form.sameOnServer(same, wizardLookups), isTrue);
      expect(
        form.sameOnServer(form.copyWith(diagnosisText: 'غيره'), wizardLookups),
        isFalse,
      );
    });

    test('two equal new plan items get two ids', () {
      const item = PlanEntryRequest(treatmentTypeId: 10, teeth: [36]);
      final mine = emptyForm().copyWith(planItems: const [item, item]);
      final saved = emptyForm().copyWith(
        planItems: [item.copyWith(id: 100), item.copyWith(id: 101)],
      );
      expect(mine.withPlanIdsOf(saved).planItems, saved.planItems);
    });

    test('sent answers that may still arrive are remembered', () {
      final sending = draft().copyWith(form: emptyForm(), sent: emptyForm());
      final server = aDiagnosis(filled: true);
      final now = sending.reconciledWith(server, wizardLookups);
      expect(now.synced, isFalse);
      expect(now.sent, isNotNull);
    });
  });

  group('the user of a token', () {
    test('is its user_id claim', () {
      expect(userIdOfToken(tokensOf(42).access), 42);
    });

    test('is unknown for anything else', () {
      for (final token in [null, '', 'a', 'a.b.c', 'a.!!.c']) {
        expect(userIdOfToken(token), isNull, reason: '$token');
      }
    });
  });
}
