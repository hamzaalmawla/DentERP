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

  testWidgets('test_us11_a_student_fills_every_part_and_submits', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    void onStep(int number, String name) {
      expect(find.widgetWithText(AppBar, name), findsOneWidget);
      expect(
        find.bySemanticsLabel(ar.diagnosisPartOf(number, 7)),
        findsOneWidget,
      );
    }

    await tester.tap(find.text(ar.diagnosisStart));
    await tester.pumpAndSettle();

    onStep(1, ar.diagnosisStepComplaint);
    await wizard.enter('diagnosis.complaint', 'ألم');
    await wizard.tap('diagnosis.next');

    onStep(2, ar.diagnosisStepHistory);
    await wizard.tapIn('diagnosis.question.1', ar.diagnosisYes);
    await wizard.enter('diagnosis.question.1.details', 'بنسلين');
    await wizard.tap('diagnosis.question.next');
    await wizard.tapIn('diagnosis.question.2', ar.diagnosisNo);
    await wizard.tapIn('diagnosis.question.3', ar.diagnosisNo);
    await wizard.enter('diagnosis.question.4.text', 'وارفارين');
    await wizard.tap('diagnosis.question.next');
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
    await wizard.tap('diagnosis.site.next');
    await wizard.tap('diagnosis.next');

    onStep(5, ar.diagnosisStepIndices);
    await wizard.tap('diagnosis.gum.tooth.11');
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

    // Back on the checklist, which now asks for the supervisor.
    expect(wizard.state.step, WizardStep.review);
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
    await wizard.tap('diagnosis.gum.tooth.11');
    expect(score(2, '3'), findsOneWidget);
    expect(score(2, '4'), findsNothing);
  });

  group('a part with something missing marks it and stays', () {
    Future<void> next(WidgetTester tester, WizardStep step) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: step);
      await wizard.tap('diagnosis.next');
      expect(wizard.state.step, step);
    }

    // In the part itself: the message under it says the first one too.
    Finder marked(String text) =>
        find.descendant(of: find.byType(StepBody), matching: find.text(text));

    testWidgets('complaint', (tester) async {
      await next(tester, WizardStep.complaint);
      expect(marked(ar.diagnosisComplaintMissing), findsOneWidget);
    });

    testWidgets('diagnosis: the text and the plan', (tester) async {
      await next(tester, WizardStep.diagnosis);
      expect(marked(ar.diagnosisTextMissing), findsOneWidget);
      expect(marked(ar.diagnosisPlanMissing), findsOneWidget);
    });
  });

  group('medical history, one question at a time', () {
    testWidgets('no goes on; yes waits for the details', (tester) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.history);
      expect(find.text(ar.diagnosisCount(1, 4)), findsOneWidget);
      expect(byKey('diagnosis.question.1.details'), findsNothing);
      await wizard.tap('diagnosis.yes');
      expect(byKey('diagnosis.question.1.details'), findsOneWidget);
      await wizard.tap('diagnosis.no');
      expect(wizard.state.form.answerOf(1)!.answer, answerNo);
      expect(byKey('diagnosis.question.2'), findsOneWidget);
    });

    testWidgets('a double tap answers one question only', (tester) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.history);
      final no = tester.getCenter(byKey('diagnosis.no'));
      for (final wait in [40, 200, 100]) {
        await tester.tapAt(no);
        await tester.pump(Duration(milliseconds: wait));
      }
      await wizard.settle();
      expect(wizard.state.form.medicalHistory, hasLength(1));
      expect(byKey('diagnosis.question.2'), findsOneWidget);
    });

    testWidgets('there is no way on before every yes / no question', (
      tester,
    ) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.history);
      for (final id in [1, 2]) {
        expect(byKey('diagnosis.next'), findsNothing);
        await wizard.tapIn('diagnosis.question.$id', ar.diagnosisNo);
      }
      await wizard.tapIn('diagnosis.question.3', ar.diagnosisNo);
      await wizard.tap('diagnosis.question.next');
      expect(find.text(ar.diagnosisAnswersTitle), findsOneWidget);
      expect(byKey('diagnosis.next'), findsOneWidget);
    });

    testWidgets('an answer is changed from the list and comes back to it', (
      tester,
    ) async {
      repository.stored = aDiagnosis(filled: true);
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.history);
      await wizard.tap('diagnosis.answer.2');
      await wizard.tap('diagnosis.yes');
      expect(wizard.state.form.answerOf(2)!.answer, answerYes);
      expect(find.text(ar.diagnosisAnswersTitle), findsOneWidget);
    });
  });

  testWidgets('the mouth goes area by area, and back to an area left out', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.softTissue);
    await wizard.tap('diagnosis.finding');
    expect(byKey('diagnosis.site.1.note'), findsOneWidget);
    await wizard.tap('diagnosis.site.next');
    expect(byKey('diagnosis.next'), findsNothing);
    await wizard.tap('diagnosis.normal');
    expect(find.text(ar.diagnosisMouthTitle), findsOneWidget);
    await wizard.tap('diagnosis.area.1');
    await wizard.tap('diagnosis.normal');
    expect(
      wizard.state.form.softTissueFindings.every((f) => f.isNormal),
      isTrue,
    );
  });

  testWidgets('the checklist offers the next part, then the submission', (
    tester,
  ) async {
    repository.stored = aDiagnosis(filled: true).copyWith(diagnosisText: '');
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    expect(byKey('diagnosis.submit'), findsNothing);
    expect(
      find.text(ar.diagnosisContinue(ar.diagnosisStepDiagnosis)),
      findsOneWidget,
    );
    await wizard.tap('diagnosis.continue');
    await wizard.enter('diagnosis.text', 'التهاب لب');
    expect(find.text(ar.diagnosisSaveBack), findsOneWidget);
    await wizard.tap('diagnosis.next');
    expect(byKey('diagnosis.submit'), findsOneWidget);
  });

  testWidgets('a plan item is changed and removed; primary teeth are offered', (
    tester,
  ) async {
    repository.stored = aDiagnosis(filled: true);
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.diagnosis);
    await tester.tap(find.text('معالجة لبية'));
    await tester.pumpAndSettle();
    // The teeth marked in the chart come first; the others are one tap away.
    expect(byKey('diagnosis.plan.tooth.36'), findsOneWidget);
    expect(byKey('diagnosis.plan.tooth.37'), findsNothing);
    await wizard.tap('diagnosis.plan.otherTooth');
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
    await wizard.show(step: WizardStep.complaint);
    await wizard.enter('diagnosis.complaint', 'ألم');
    await wizard.tap('diagnosis.next');
    await wizard.goTo(WizardStep.complaint);
    expect(find.text('ألم'), findsOneWidget);
  });
}
