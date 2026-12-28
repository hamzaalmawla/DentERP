import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_form.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/student/diagnosis/view/step_widgets.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';

import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// US-11 on the screen: every section, step by step.
void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  testWidgets('test_us11_a_student_fills_all_eight_steps_and_submits', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    void onStep(int number, String name) =>
        expect(find.text(ar.diagnosisStepOf(number, 8, name)), findsOneWidget);

    onStep(1, ar.diagnosisStepComplaint);
    await wizard.enter('diagnosis.complaint', 'ألم');
    await wizard.tap('diagnosis.next');

    onStep(2, ar.diagnosisStepHistory);
    await wizard.tapIn('diagnosis.question.1', ar.diagnosisYes);
    await wizard.enter('diagnosis.question.1.details', 'بنسلين');
    await wizard.tapIn('diagnosis.question.2', ar.diagnosisNo);
    await wizard.tapIn('diagnosis.question.3', ar.diagnosisNo);
    await wizard.enter('diagnosis.question.4.text', 'وارفارين');
    await wizard.tap('diagnosis.next');

    onStep(3, ar.diagnosisStepChart);
    await wizard.tap('tooth-36');
    await wizard.tap('tooth-code-1');
    await tester.tap(find.text(ar.clinicalDone));
    await tester.pumpAndSettle();
    await wizard.tap('diagnosis.next');

    onStep(4, ar.diagnosisStepSoftTissue);
    await wizard.tapIn('diagnosis.site.1', ar.diagnosisNormal);
    await wizard.tapIn('diagnosis.site.2', ar.diagnosisFinding);
    await wizard.enter('diagnosis.site.2.note', 'التهاب');
    await wizard.tap('diagnosis.next');

    onStep(5, ar.diagnosisStepIndices);
    await wizard.tapIn('index-site-2', '3');
    await wizard.tap('diagnosis.next');

    onStep(6, ar.diagnosisStepXrays);
    await wizard.enter('diagnosis.xrayFindings', 'آفة ذروية');
    await wizard.tap('diagnosis.next');

    onStep(7, ar.diagnosisStepDiagnosis);
    await wizard.enter('diagnosis.text', 'التهاب لب');
    await wizard.tap('diagnosis.plan.add');
    await wizard.tap('diagnosis.plan.type.10');
    await wizard.tap('diagnosis.plan.tooth.36');
    await wizard.tap('diagnosis.plan.save');
    expect(find.text(ar.diagnosisTeeth('36')), findsOneWidget);
    await wizard.tap('diagnosis.next');

    onStep(8, ar.diagnosisStepReview);
    await wizard.tap('diagnosis.supervisor.3');
    await wizard.tap('diagnosis.submit');

    expect(repository.saved.single.toJson(), {
      'chief_complaint': 'ألم',
      'medical_history': [
        {'item_id': 1, 'answer': 'yes', 'details': 'بنسلين'},
        {'item_id': 2, 'answer': 'no', 'details': ''},
        {'item_id': 3, 'answer': 'no', 'details': ''},
        {'item_id': 4, 'answer': 'وارفارين', 'details': ''},
      ],
      'tooth_findings': [
        {'tooth': 36, 'code_id': 1},
      ],
      'soft_tissue_findings': [
        {'site_id': 1, 'is_normal': true, 'note': ''},
        {'site_id': 2, 'is_normal': false, 'note': 'التهاب'},
      ],
      'soft_tissue_notes': '',
      'index_scores': [
        {'definition_id': 2, 'score': 3},
      ],
      'xray_findings': 'آفة ذروية',
      'xray_media_ids': <int>[],
      'diagnosis_text': 'التهاب لب',
      'plan_items': [
        {
          'treatment_type_id': 10,
          'teeth': [36],
          'note': '',
        },
      ],
    });
    expect(repository.calls.last, 'submit (12, 3)');
    expect(find.text(ar.diagnosisSubmitted), findsOneWidget);
    expect(byKey('open'), findsOneWidget, reason: 'the wizard closed itself');
  });

  testWidgets('test_us11_tapping_a_tooth_opens_its_codes_and_takes_several', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.chart);
    expect(byKey('tooth-code-1'), findsNothing);
    await wizard.tap('tooth-16');
    await wizard.tap('tooth-code-1');
    await wizard.tap('tooth-code-2');
    expect(wizard.state.form.toothFindings, const [
      ToothFinding(tooth: 16, codeId: 1),
      ToothFinding(tooth: 16, codeId: 2),
    ]);
  });

  testWidgets('test_us11_an_index_offers_only_its_configured_scores', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.indices);
    Finder score(int site, String value) => find.descendant(
      of: byKey('index-site-$site'),
      matching: find.text(value),
    );
    // Site 1 is configured to 0–2, site 2 to 0–3.
    expect(score(1, '2'), findsOneWidget);
    expect(score(1, '3'), findsNothing);
    expect(score(2, '3'), findsOneWidget);
    expect(score(2, '4'), findsNothing);
  });

  group('each step marks what is missing and stays', () {
    Future<WizardDriver> next(WidgetTester tester, WizardStep step) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: step);
      await wizard.tap('diagnosis.next');
      expect(wizard.state.step, step);
      return wizard;
    }

    // In the step itself: the message under it says the first one too.
    Finder marked(String text) =>
        find.descendant(of: find.byType(StepBody), matching: find.text(text));

    testWidgets('complaint', (tester) async {
      await next(tester, WizardStep.complaint);
      expect(marked(ar.diagnosisComplaintMissing), findsOneWidget);
    });

    testWidgets('medical history: the three yes / no questions', (
      tester,
    ) async {
      await next(tester, WizardStep.history);
      expect(marked(ar.diagnosisHistoryMissing), findsOneWidget);
      expect(marked(ar.diagnosisNotAnswered), findsNWidgets(3));
    });

    testWidgets('soft tissue: both sites', (tester) async {
      await next(tester, WizardStep.softTissue);
      expect(marked(ar.diagnosisSoftTissueMissing), findsOneWidget);
      expect(marked(ar.diagnosisNotExamined), findsNWidgets(2));
    });

    testWidgets('diagnosis: the text and the plan', (tester) async {
      await next(tester, WizardStep.diagnosis);
      expect(marked(ar.diagnosisTextMissing), findsOneWidget);
      expect(marked(ar.diagnosisPlanMissing), findsOneWidget);
    });
  });

  testWidgets('the details of an answer are asked only after a yes', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.history);
    expect(byKey('diagnosis.question.1.details'), findsNothing);
    await wizard.tapIn('diagnosis.question.1', ar.diagnosisYes);
    expect(byKey('diagnosis.question.1.details'), findsOneWidget);
    await wizard.tapIn('diagnosis.question.1', ar.diagnosisNo);
    expect(byKey('diagnosis.question.1.details'), findsNothing);
    expect(wizard.state.form.answerOf(1)!.answer, answerNo);
  });

  testWidgets('a plan item is changed and removed; primary teeth are offered', (
    tester,
  ) async {
    repository.stored = aDiagnosis(filled: true);
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.diagnosis);
    await tester.tap(find.text('معالجة لبية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.clinicalDentitionPrimary));
    await tester.pumpAndSettle();
    await wizard.tap('diagnosis.plan.tooth.75');
    await wizard.tap('diagnosis.plan.save');
    expect(
      wizard.state.form.planItems.single,
      const PlanEntryRequest(id: 5, treatmentTypeId: 10, teeth: [36, 75]),
    );
    await tester.tap(find.byTooltip(ar.diagnosisPlanRemove));
    await tester.pumpAndSettle();
    expect(wizard.state.form.planItems, isEmpty);
  });

  testWidgets('a treatment without a type cannot be saved', (tester) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.diagnosis);
    await wizard.tap('diagnosis.plan.add');
    final save = tester.widget<FilledButton>(byKey('diagnosis.plan.save'));
    expect(save.onPressed, isNull);
  });

  testWidgets('text typed in a step is there when the student comes back', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    await wizard.enter('diagnosis.complaint', 'ألم');
    await wizard.tap('diagnosis.next');
    await wizard.tap('diagnosis.back');
    expect(find.text('ألم'), findsOneWidget);
  });
}
