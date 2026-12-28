import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/supervisor/queue/view/assign_student_view.dart';
import 'package:spu_dental/features/supervisor/queue/view/diagnosis_queue_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../shared/widgets/harness.dart';
import 'diagnosis_queue_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeDiagnosisQueueRepository repository, {
    Locale locale = const Locale('ar'),
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: diagnosisQueueOverrides(repository),
        child: harness(const DiagnosisQueueView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeDiagnosisQueueRepository twoClinics() => FakeDiagnosisQueueRepository(
    entries: [
      queueEntry(clinicId: 9),
      queueEntry(id: 2, name: 'رنا سليمان'),
      queueEntry(id: 3, clinicId: 9, name: 'هادي يوسف'),
    ],
    clinics: [
      clinic(),
      clinic(id: 9, number: '10', name: 'عيادة التشخيص ٢'),
    ],
  );

  testWidgets('test_us10_queue_lists_waiting_patients_in_arabic_rtl', (
    tester,
  ) async {
    await show(tester, twoClinics());

    expect(
      Directionality.of(tester.element(find.byType(DiagnosisQueueView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.diagnosisQueueTitle), findsOneWidget);
    for (final id in [1, 2, 3]) {
      expect(find.byKey(ValueKey('diagnosisQueue.entry.$id')), findsOneWidget);
    }
    expect(find.text('سامر الخطيب'), findsOneWidget);
    expect(find.text(ar.diagnosisQueueFileNo('2026-0051')), findsOneWidget);
    expect(
      find.text(ar.diagnosisQueueClinicChip('2 عيادة التشخيص', 1)),
      findsOneWidget,
    );
    expect(
      find.text(ar.diagnosisQueueClinicChip('10 عيادة التشخيص ٢', 2)),
      findsOneWidget,
    );
  });

  testWidgets('the clinic filter shows that clinic only', (tester) async {
    await show(tester, twoClinics());

    final chip = find.byKey(const ValueKey('diagnosisQueue.clinic.9'));
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('diagnosisQueue.entry.2')), findsNothing);
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.3')),
      findsOneWidget,
    );
  });

  testWidgets('test_us10_assign_chooses_a_student_confirms_and_refreshes', (
    tester,
  ) async {
    final repository = FakeDiagnosisQueueRepository();
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.assign.1')));
    await tester.pumpAndSettle();
    expect(find.byType(AssignStudentView), findsOneWidget);
    expect(find.text(ar.diagnosisQueueChooseStudent), findsOneWidget);
    expect(find.text(ar.diagnosisQueueUniversityId('202107')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.student.7')));
    await tester.pumpAndSettle();
    expect(find.text(ar.diagnosisQueueConfirmTitle), findsOneWidget);
    expect(
      find.text(ar.diagnosisQueueConfirmMessage('سامر الخطيب', 'ليلى حداد')),
      findsOneWidget,
    );

    await tester.tap(find.text(ar.diagnosisQueueAssign).last);
    await tester.pumpAndSettle();

    expect(repository.assigned, [(1, 7)]);
    expect(repository.queueLoads, 2);
    expect(find.byKey(const ValueKey('diagnosisQueue.entry.1')), findsNothing);
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.2')),
      findsOneWidget,
    );
    expect(
      find.text(ar.diagnosisQueueAssigned('سامر الخطيب', 'ليلى حداد')),
      findsOneWidget,
    );
  });

  for (final (locale, l10n) in [
    (const Locale('ar'), ar),
    (const Locale('en'), en),
  ]) {
    testWidgets('test_db20_a_patient_who_left_is_taken_out_with_a_reason_'
        '${locale.languageCode}', (tester) async {
      final repository = FakeDiagnosisQueueRepository();
      await show(tester, repository, locale: locale);

      await tester.tap(find.byKey(const ValueKey('diagnosisQueue.cancel.1')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.diagnosisQueueCancelMessage('سامر الخطيب')),
        findsOneWidget,
      );
      final send = find.byKey(const ValueKey('diagnosisQueue.cancelSend'));
      expect(tester.widget<FilledButton>(send).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('diagnosisQueue.cancelReason')),
        ' غادر المريض ',
      );
      await tester.pump();
      await tester.tap(send);
      await tester.pumpAndSettle();

      expect(repository.cancelled, [(1, 'غادر المريض')]);
      expect(repository.queueLoads, 2);
      expect(
        find.byKey(const ValueKey('diagnosisQueue.entry.1')),
        findsNothing,
      );
      expect(
        find.text(l10n.diagnosisQueueCancelled('سامر الخطيب')),
        findsOneWidget,
      );
    });
  }

  testWidgets('closing the reason dialog sends nothing', (tester) async {
    final repository = FakeDiagnosisQueueRepository();
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.cancel.1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();

    expect(repository.cancelled, isEmpty);
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.1')),
      findsOneWidget,
    );
  });

  testWidgets('a refused cancellation shows the server message', (
    tester,
  ) async {
    const error = ApiError(code: 'queue_entry_not_waiting', message: 'x');
    final repository = FakeDiagnosisQueueRepository()
      ..error = error
      ..failing = 'cancel';
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.cancel.1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('diagnosisQueue.cancelReason')),
      'غادر',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.cancelSend')));
    await tester.pumpAndSettle();

    expect(find.text(error.localizedMessage(ar)), findsOneWidget);
    expect(repository.queueLoads, 2);
  });

  testWidgets('cancelling the confirmation sends nothing', (tester) async {
    final repository = FakeDiagnosisQueueRepository();
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.assign.1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.student.7')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();

    expect(repository.assigned, isEmpty);
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.1')),
      findsOneWidget,
    );
  });

  testWidgets('a refused assignment shows the localized error', (tester) async {
    final repository = FakeDiagnosisQueueRepository()
      ..error = const ApiError(code: 'student_not_in_clinic')
      ..failing = 'assign';
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.assign.1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.student.7')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.diagnosisQueueAssign).last);
    await tester.pumpAndSettle();

    expect(
      find.text(apiErrorMessageFor(ar, 'student_not_in_clinic')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.1')),
      findsOneWidget,
    );
  });

  testWidgets('the student search asks the server and shows the matches', (
    tester,
  ) async {
    final repository = FakeDiagnosisQueueRepository();
    await show(tester, repository);

    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.assign.1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('diagnosisQueue.search')),
      'عمر',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(repository.searches.last, (4, 'عمر'));
    expect(
      find.byKey(const ValueKey('diagnosisQueue.student.8')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('diagnosisQueue.student.7')),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const ValueKey('diagnosisQueue.search')),
      'لا أحد',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('diagnosisQueue.students.empty')),
      findsOneWidget,
    );
  });

  testWidgets('an empty queue says nobody waits', (tester) async {
    await show(tester, FakeDiagnosisQueueRepository(entries: []));

    expect(find.byKey(const ValueKey('diagnosisQueue.empty')), findsOneWidget);
    expect(find.text(ar.diagnosisQueueEmpty), findsOneWidget);
  });

  testWidgets('a failed load shows the error and retries', (tester) async {
    final repository = FakeDiagnosisQueueRepository()
      ..error = const ApiError(code: ApiError.networkError)
      ..failing = 'queue';
    await show(tester, repository);

    expect(find.byKey(const ValueKey('diagnosisQueue.error')), findsOneWidget);
    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('diagnosisQueue.entry.1')),
      findsOneWidget,
    );
  });

  testWidgets('English is left to right with English student names', (
    tester,
  ) async {
    await show(
      tester,
      FakeDiagnosisQueueRepository(),
      locale: const Locale('en'),
    );

    expect(
      Directionality.of(tester.element(find.byType(DiagnosisQueueView))),
      TextDirection.ltr,
    );
    expect(find.text(en.diagnosisQueueTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('diagnosisQueue.assign.1')));
    await tester.pumpAndSettle();
    expect(find.text('Layla Haddad'), findsOneWidget);
  });
}
