import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// US-12 on the screen: the red banner in the wizard.
void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  Finder inBanner(String text) => find.descendant(
    of: find.byType(PatientAlertBanner),
    matching: find.text(text),
  );

  testWidgets('test_us12_the_red_banner_is_on_every_step_of_the_wizard', (
    tester,
  ) async {
    repository.record = aPatient(withAlert: true);
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    for (final step in WizardStep.values) {
      await wizard.goTo(step);
      expect(byKey('diagnosis.step.${step.name}'), findsOneWidget);
      expect(inBanner('حساسية دوائية: بنسلين'), findsOneWidget);
    }
    final banner = tester.widget<Material>(
      find.descendant(
        of: find.byType(PatientAlertBanner),
        matching: find.byType(Material),
      ),
    );
    expect(banner.color, AppTheme.light().colorScheme.error);
  });

  testWidgets(
    'test_us12_a_yes_to_an_alert_question_shows_in_the_banner_at_once',
    (tester) async {
      final wizard = WizardDriver(tester, repository, xrays);
      await wizard.show(step: WizardStep.history);
      expect(inBanner(diabetes.question), findsNothing);
      await wizard.tapIn('diagnosis.question.1', ar.diagnosisNo);
      await wizard.tapIn('diagnosis.question.2', ar.diagnosisYes);
      expect(inBanner(diabetes.question), findsOneWidget);
      await wizard.tapIn('diagnosis.question.3', ar.diagnosisYes);
      expect(inBanner(smoking.question), findsNothing);
      await wizard.tap('diagnosis.previous');
      await wizard.tap('diagnosis.previous');
      await wizard.tapIn('diagnosis.question.2', ar.diagnosisNo);
      expect(inBanner(diabetes.question), findsNothing);
    },
  );

  testWidgets('test_us12_the_alert_questions_are_marked_in_the_history', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show(step: WizardStep.history);
    for (final item in [allergy, diabetes, smoking, medications]) {
      expect(byKey('diagnosis.question.${item.id}'), findsOneWidget);
      expect(
        byKey('diagnosis.question.${item.id}.alert'),
        item == smoking ? findsNothing : findsOneWidget,
      );
      if (item != medications) await wizard.tap('diagnosis.no');
    }
  });

  testWidgets('test_us12_the_banner_stays_on_a_submitted_diagnosis', (
    tester,
  ) async {
    repository.stored = aDiagnosis(status: 'submitted', filled: true);
    await WizardDriver(tester, repository, xrays).show();
    expect(inBanner('حساسية دوائية: بنسلين'), findsOneWidget);
    expect(find.text(ar.diagnosisLockedSubmitted), findsOneWidget);
    expect(byKey('diagnosis.next'), findsNothing);
  });
}
