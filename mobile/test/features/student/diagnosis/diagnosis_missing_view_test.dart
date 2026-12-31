import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';

import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// ST-05, gap G9: whatever is missing, the form says it where the student is looking.
void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  // A short phone: the first question is out of view at the bottom of the page.
  const phone = Size(1080, 1500);

  Finder inSnackBar(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  for (final l10n in [ar, en]) {
    testWidgets('test_st05_history_opens_at_the_first_question_not_answered_'
        '${l10n.localeName}', (tester) async {
      repository.stored = aDiagnosis(filled: true).copyWith(
        medicalHistory: const [
          HistoryAnswer(itemId: 1, answer: 'no'),
          HistoryAnswer(itemId: 3, answer: 'no'),
        ],
      );
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(locale: Locale(l10n.localeName), size: phone);
      await wizard.tap('diagnosis.continue');

      expect(wizard.state.step, WizardStep.history);
      expect(find.text(diabetes.question), findsOneWidget);
      expect(find.text(l10n.diagnosisCount(2, 4)), findsOneWidget);
    });
  }

  testWidgets('next names what is missing', (tester) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.complaint, size: phone);

    await tester.tap(byKey('diagnosis.next'));
    await tester.pumpAndSettle();

    expect(inSnackBar(ar.diagnosisComplaintMissing), findsOneWidget);
  });

  testWidgets('next says nothing when the step is complete', (tester) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.chart);

    await tester.tap(byKey('diagnosis.next'));
    await tester.pumpAndSettle();

    expect(wizard.state.step, WizardStep.softTissue);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets(
    'test_st06_submit_names_the_supervisor_when_only_they_are_missing',
    (tester) async {
      final wizard = WizardDriver(
        tester,
        FakeDiagnosisRepository(diagnosis: aDiagnosis(filled: true)),
        xrays,
      );
      await wizard.show(step: WizardStep.review, size: phone);

      await tester.tap(byKey('diagnosis.submit'));
      await tester.pumpAndSettle();

      expect(inSnackBar(ar.diagnosisSupervisorMissing), findsOneWidget);
      expect(
        byKey('diagnosis.problem.supervisorMissing').hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets('a step left empty has no tick in the review', (tester) async {
    final wizard = WizardDriver(
      tester,
      FakeDiagnosisRepository(
        diagnosis: aDiagnosis(filled: true).copyWith(toothFindings: const []),
      ),
      xrays,
    );
    await wizard.show(step: WizardStep.review);

    Finder icon(String step, IconData data) => find.descendant(
      of: byKey('diagnosis.review.$step'),
      matching: find.byIcon(data),
    );
    expect(icon('complaint', Icons.check), findsOneWidget);
    expect(icon('chart', Icons.check), findsNothing);
    expect(
      find.descendant(
        of: byKey('diagnosis.review.chart'),
        matching: find.text(ar.diagnosisOptional),
      ),
      findsOneWidget,
    );
  });
}
