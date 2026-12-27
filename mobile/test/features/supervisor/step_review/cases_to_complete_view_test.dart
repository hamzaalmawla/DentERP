import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/step_review/view/cases_to_complete_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../shared/widgets/harness.dart';
import 'step_review_fixtures.dart';

/// Gap G14: the finished cases a supervisor still has to confirm (SV-08).
void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeStepReviewRepository repository, {
    Widget view = const CasesToCompleteView(),
    Locale locale = const Locale('ar'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: stepReviewOverrides(repository),
        child: harness(view, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('test_sv08_lists_the_cases_and_opens_one_at_its_last_step', (
    tester,
  ) async {
    final opened = <(int, int)>[];
    final repository = FakeStepReviewRepository()
      ..toComplete = [
        caseToComplete(),
        caseToComplete(id: 10, patientName: '', tooth: null),
      ];
    await show(
      tester,
      repository,
      view: CasesToCompleteView(
        onOpen: (_, caseId, stepId) async => opened.add((caseId, stepId)),
      ),
    );

    expect(
      Directionality.of(tester.element(find.byType(CasesToCompleteView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.casesToCompleteTitle), findsOneWidget);
    expect(
      find.text(ar.approvalsPatient('سامر الخطيب', '2026-000051')),
      findsOneWidget,
    );
    expect(find.text(ar.approvalsPatientNo(51)), findsOneWidget);
    expect(find.text(ar.stepReviewTooth(36)), findsOneWidget);
    expect(find.text(ar.approvalsStudent('ليلى حداد')), findsNWidgets(2));

    repository.toComplete = [caseToComplete(id: 10)];
    await tester.tap(find.byKey(const ValueKey('casesToComplete.item.9')));
    await tester.pumpAndSettle();

    expect(opened, [(9, 21)]);
    expect(repository.toCompleteLoads, 2);
    expect(find.byKey(const ValueKey('casesToComplete.item.9')), findsNothing);
  });

  testWidgets('an empty list says so', (tester) async {
    await show(tester, FakeStepReviewRepository()..toComplete = const []);

    expect(find.byKey(const ValueKey('casesToComplete.empty')), findsOneWidget);
    expect(find.text(ar.casesToCompleteEmpty), findsOneWidget);
  });

  testWidgets('a failure is shown localized and retried', (tester) async {
    const refused = ApiError(code: 'permission_denied');
    final repository = FakeStepReviewRepository()..error = refused;
    await show(tester, repository);

    expect(find.text(refused.localizedMessage(ar)), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('casesToComplete.item.9')),
      findsOneWidget,
    );
  });

  testWidgets('the list reads in English', (tester) async {
    await show(tester, FakeStepReviewRepository(), locale: const Locale('en'));

    expect(find.text(en.casesToCompleteTitle), findsOneWidget);
    expect(find.text(en.approvalsStudent('Layla Haddad')), findsOneWidget);
  });
}
