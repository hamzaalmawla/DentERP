import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/student/diagnosis/view/diagnosis_wizard_view.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../shared/widgets/harness.dart';
import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// The offline draft and the returned diagnosis on the screen (ST-05, NFR-10).
void main() {
  const soon = Duration(seconds: 2);
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  testWidgets('closing it through the router, as the Patients tab does, loses '
      'nothing', (tester) async {
    final router = GoRouter(
      initialLocation: '/patients/diagnosis',
      routes: [
        GoRoute(
          path: '/patients',
          builder: (_, _) => const Text('patients'),
          routes: [
            GoRoute(
              path: 'diagnosis',
              builder: (_, _) =>
                  const DiagnosisWizardView(target: wizardTarget),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: diagnosisOverrides(repository, xrays),
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(byKey('diagnosis.continue'));
    await tester.pumpAndSettle();
    await tester.enterText(byKey('diagnosis.complaint'), 'ألم');
    router.go('/patients');
    await tester.pumpAndSettle();
    expect(find.byType(DiagnosisWizardView), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);

    router.go('/patients/diagnosis');
    await tester.pumpAndSettle();
    expect(find.text('ألم'), findsOneWidget);
  });

  testWidgets('nfr10_the_wizard_says_where_the_answers_are', (tester) async {
    final wizard = WizardDriver(tester, repository, xrays, syncDelay: soon);
    await wizard.show(step: WizardStep.complaint);
    for (final status in DraftStatus.values) {
      expect(byKey('diagnosis.draft.${status.name}'), findsNothing);
    }
    repository.offline();
    await wizard.enter('diagnosis.complaint', 'ألم');
    await tester.pump(soon);
    await tester.pumpAndSettle();
    expect(find.text(ar.diagnosisDraftOnPhone), findsOneWidget);

    repository.online();
    await wizard.enter('diagnosis.complaint', 'ألم شديد');
    await tester.pump(soon);
    await tester.pumpAndSettle();
    expect(find.text(ar.diagnosisDraftSent), findsOneWidget);
    expect(repository.stored.chiefComplaint, 'ألم شديد');
  });

  testWidgets('a refused draft says why and is tried again', (tester) async {
    final wizard = WizardDriver(tester, repository, xrays, syncDelay: soon);
    await wizard.show(step: WizardStep.complaint);
    repository
      ..failing = 'save'
      ..error = const ApiError(code: 'media_wrong_patient', statusCode: 400);
    await wizard.enter('diagnosis.complaint', 'ألم');
    await tester.pump(soon);
    await tester.pumpAndSettle();
    expect(
      find.text(ar.diagnosisDraftRefused(ar.apiErrorMediaWrongPatient)),
      findsOneWidget,
    );
    repository.online();
    await wizard.tap('diagnosis.draft.retry');
    expect(find.text(ar.diagnosisDraftSent), findsOneWidget);
  });

  testWidgets('a newer server draft fills the open fields and is announced', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays, syncDelay: soon);
    await wizard.show(step: WizardStep.complaint);
    await wizard.enter('diagnosis.complaint', 'على الهاتف');
    repository.stored = repository.stored.copyWith(
      chiefComplaint: 'على الخادم',
    );
    await tester.pump(soon);
    await tester.pumpAndSettle();
    expect(find.text('على الخادم'), findsOneWidget);
    expect(find.text('على الهاتف'), findsNothing);
    expect(find.text(ar.diagnosisReplaced), findsOneWidget);
    await wizard.tap('diagnosis.replaced.read');
    expect(find.text(ar.diagnosisReplaced), findsNothing);
  });

  testWidgets('test_st05_a_returned_diagnosis_shows_the_comment_on_every_step '
      'and is resubmitted', (tester) async {
    repository.stored = aDiagnosis(
      status: 'returned',
      filled: true,
      comment: 'أعد فحص اللثة',
    );
    final wizard = WizardDriver(tester, repository, xrays);
    await wizard.show();
    for (final step in WizardStep.values) {
      await wizard.goTo(step);
      expect(find.text(ar.diagnosisReturnedTitle), findsOneWidget);
      expect(find.text('أعد فحص اللثة'), findsOneWidget);
    }
    await wizard.goTo(WizardStep.softTissue);
    await wizard.tap('diagnosis.area.2');
    await wizard.enter('diagnosis.site.2.note', 'التهاب معمم');
    await wizard.goTo(WizardStep.review);
    await wizard.tap('diagnosis.supervisor.3');
    await wizard.tap('diagnosis.submit');
    expect(find.text(ar.diagnosisSubmitted), findsOneWidget);
    expect(repository.stored.status, DiagnosisStatus.submitted);
    expect(repository.stored.softTissueFindings.last.note, 'التهاب معمم');
  });

  testWidgets('a draft that was not returned shows no comment', (tester) async {
    await WizardDriver(tester, repository, xrays).show();
    expect(byKey('diagnosis.returned'), findsNothing);
  });

  for (final (locale, direction) in locales) {
    testWidgets('a long comment and the notices fit a small phone in '
        '${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      final comment = List.filled(100, 'ملاحظة').join(' ');
      repository
        ..record = aPatient(withAlert: true)
        ..stored = aDiagnosis(
          status: 'returned',
          filled: true,
          comment: comment,
        );
      final wizard = WizardDriver(tester, repository, xrays, syncDelay: soon);
      // 360 × 640: an overflow fails the test.
      await wizard.show(locale: locale, size: const Size(900, 1600), step: WizardStep.complaint);
      await wizard.enter('diagnosis.complaint', 'على الهاتف');
      repository.stored = repository.stored.copyWith(
        chiefComplaint: 'على الخادم',
      );
      await tester.pump(soon);
      await tester.pumpAndSettle();
      expect(find.text(l10n.diagnosisReplaced), findsOneWidget);
      expect(
        Directionality.of(tester.element(byKey('diagnosis.returned'))),
        direction,
      );
      await wizard.tap('diagnosis.returned.open');
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(comment),
        ),
        findsOneWidget,
      );
    });
  }
}
