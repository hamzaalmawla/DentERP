import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/transfer/view/patient_transfer_view.dart';
import 'package:spu_dental/features/supervisor/transfer/view/transfer_patients_view.dart';
import 'package:spu_dental/features/supervisor/transfer/view/transfer_student_picker_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

import '../../../shared/widgets/harness.dart';
import 'transfer_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> show(
    WidgetTester tester,
    FakeTransferRepository repository, {
    Locale locale = const Locale('ar'),
    SeatableStudent? chosen,
  }) async {
    tall(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: transferOverrides(repository),
        child: harness(
          PatientTransferView(
            patientId: 51,
            onChooseStudent: (_, _, _) async => chosen ?? student(),
          ),
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Chooses clinic 4 and the new student (Omar, 8).
  Future<void> choose(WidgetTester tester) async {
    await tapKey(tester, 'transfer.clinic.4');
    await tapKey(tester, 'transfer.toStudent');
  }

  FilledButton submitButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.byKey(const ValueKey('transfer.submit')),
  );

  testWidgets('test_us17_transfer_screen_in_arabic_rtl', (tester) async {
    await show(tester, FakeTransferRepository());

    expect(
      Directionality.of(tester.element(find.byType(PatientTransferView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.transferTitle), findsOneWidget);
    expect(find.text('سامر الخطيب'), findsOneWidget);
    expect(find.text(ar.transferFileNo('2026-0051')), findsOneWidget);
    // The name is not known before a clinic's students are loaded.
    expect(find.text(ar.transferStudentNo(7)), findsOneWidget);
    expect(find.text(ar.transferHolds('yes', 1)), findsOneWidget);
    expect(find.text(ar.transferWhatMoves), findsOneWidget);
    expect(find.byKey(const ValueKey('transfer.clinic.4')), findsOneWidget);
    expect(find.byKey(const ValueKey('transfer.clinic.9')), findsOneWidget);
    expect(find.byKey(const ValueKey('transfer.clinic.3')), findsNothing);
    expect(find.text(ar.transferChooseClinicFirst), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);
  });

  group('the current student by name (P1.17)', () {
    FakeTransferRepository named({String nameEn = 'Hiba Sleiman'}) =>
        FakeTransferRepository(
          patientRecord: record(
            assignments: [
              assignmentJson(
                purpose: 'diagnosis',
                caseId: null,
                nameAr: 'هبة سليمان',
                nameEn: nameEn,
              ),
              assignmentJson(id: 2, nameAr: 'هبة سليمان', nameEn: nameEn),
            ],
          ),
        );

    testWidgets('test_p1_17_transfer_names_the_current_student_in_arabic', (
      tester,
    ) async {
      await show(tester, named());

      expect(find.text('هبة سليمان'), findsOneWidget);
      expect(find.text(ar.transferStudentNo(7)), findsNothing);
    });

    testWidgets('test_p1_17_transfer_names_the_current_student_in_english', (
      tester,
    ) async {
      await show(tester, named(), locale: const Locale('en'));

      expect(find.text('Hiba Sleiman'), findsOneWidget);
      expect(find.text(en.transferStudentNo(7)), findsNothing);
    });

    testWidgets('test_p1_17_an_empty_english_name_falls_back_to_arabic', (
      tester,
    ) async {
      await show(tester, named(nameEn: ''), locale: const Locale('en'));

      expect(find.text('هبة سليمان'), findsOneWidget);
    });
  });

  testWidgets('test_us17_reason_required_shows_its_message_and_sends_nothing', (
    tester,
  ) async {
    final repository = FakeTransferRepository();
    await show(tester, repository);
    await choose(tester);

    expect(find.text('عمر نجار'), findsOneWidget);
    // The clinic's students name the current student.
    expect(find.text('ليلى حداد'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const ValueKey('transfer.reason')),
      '   ',
    );
    await tapKey(tester, 'transfer.submit');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(ar.apiErrorReasonRequired), findsOneWidget);
    expect(repository.transfers, isEmpty);
  });

  testWidgets(
    'test_us17_transfer_after_confirmation_shows_what_moved_and_the_date',
    (tester) async {
      final repository = FakeTransferRepository();
      await show(tester, repository);
      await choose(tester);
      await tester.enterText(
        find.byKey(const ValueKey('transfer.reason')),
        'الطالب في إجازة مرضية',
      );
      await tapKey(tester, 'transfer.submit');

      expect(find.text(ar.transferConfirmTitle), findsOneWidget);
      expect(
        find.text(
          ar.transferConfirmMessage('سامر الخطيب', 'ليلى حداد', 'عمر نجار'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(ar.transferSubmit),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.transfers, hasLength(1));
      expect(repository.transfers.single.$2.reason, 'الطالب في إجازة مرضية');
      expect(find.byKey(const ValueKey('transfer.done')), findsOneWidget);
      expect(find.text(ar.transferDone('عمر نجار', 1)), findsOneWidget);
      expect(find.byKey(const ValueKey('transfer.submit')), findsNothing);
    },
  );

  testWidgets('cancelling the confirmation sends nothing', (tester) async {
    final repository = FakeTransferRepository();
    await show(tester, repository);
    await choose(tester);
    await tester.enterText(
      find.byKey(const ValueKey('transfer.reason')),
      'سبب',
    );
    await tapKey(tester, 'transfer.submit');
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();

    expect(repository.transfers, isEmpty);
    expect(find.byKey(const ValueKey('transfer.done')), findsNothing);
  });

  testWidgets('a refused transfer shows the localized message', (tester) async {
    final repository = FakeTransferRepository()
      ..error = const ApiError(code: 'student_not_in_scope')
      ..failing = 'transfer';
    await show(tester, repository);
    await choose(tester);
    await tester.enterText(
      find.byKey(const ValueKey('transfer.reason')),
      'سبب',
    );
    await tapKey(tester, 'transfer.submit');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(ar.transferSubmit),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(ar.apiErrorStudentNotInScope), findsOneWidget);
    expect(submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('test_us17_several_students_ask_which_one_gives_the_patient_up', (
    tester,
  ) async {
    final repository = FakeTransferRepository(
      patientRecord: record(
        assignments: [
          assignmentJson(purpose: 'diagnosis', caseId: null),
          assignmentJson(id: 3, studentId: 5, caseId: 31),
        ],
      ),
    );
    await show(tester, repository);
    await choose(tester);

    expect(find.text(ar.transferChooseFrom), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);

    await tapKey(tester, 'transfer.from.5');
    expect(submitButton(tester).onPressed, isNotNull);
    await tester.enterText(
      find.byKey(const ValueKey('transfer.reason')),
      'سبب',
    );
    await tapKey(tester, 'transfer.submit');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(ar.transferSubmit),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.transfers.single.$2.fromStudentId, 5);
  });

  testWidgets('a patient no student has says so', (tester) async {
    await show(
      tester,
      FakeTransferRepository(patientRecord: record(assignments: const [])),
    );

    expect(find.text(ar.transferNoStudent), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);
  });

  testWidgets('the transfer screen in English is left to right', (
    tester,
  ) async {
    await show(tester, FakeTransferRepository(), locale: const Locale('en'));
    await choose(tester);

    expect(
      Directionality.of(tester.element(find.byType(PatientTransferView))),
      TextDirection.ltr,
    );
    expect(find.text(en.transferTitle), findsOneWidget);
    expect(find.text('Omar Najjar'), findsOneWidget);
    expect(find.text('Layla Haddad'), findsOneWidget);
  });

  testWidgets(
    'the student list disables the current student and returns the one tapped',
    (tester) async {
      tall(tester);
      final repository = FakeTransferRepository();
      SeatableStudent? picked;
      await tester.pumpWidget(
        ProviderScope(
          overrides: transferOverrides(repository),
          child: harness(
            Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  picked = await Navigator.of(context).push<SeatableStudent>(
                    MaterialPageRoute(
                      builder: (_) => const TransferStudentPickerView(
                        clinicId: 4,
                        fromStudentId: 7,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text(ar.transferChooseStudent), findsOneWidget);
      expect(find.textContaining(ar.transferCurrentStudentTag), findsOneWidget);
      final current = tester.widget<ListTile>(
        find.byKey(const ValueKey('transfer.student.7')),
      );
      expect(current.enabled, isFalse);

      await tester.tap(find.byKey(const ValueKey('transfer.student.7')));
      await tester.pumpAndSettle();
      expect(picked, isNull);
      expect(find.byType(TransferStudentPickerView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('transfer.student.8')));
      await tester.pumpAndSettle();
      expect(picked?.id, 8);
      expect(repository.studentSearches, [(4, null)]);
    },
  );

  testWidgets('the patient search lists my patients and opens one', (
    tester,
  ) async {
    tall(tester);
    final repository = FakeTransferRepository();
    final opened = <int>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: transferOverrides(repository),
        child: harness(
          TransferPatientsView(onOpenPatient: (_, id) => opened.add(id)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سامر الخطيب'), findsOneWidget);
    expect(find.text('رنا سليمان'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('transfer.patients.search')),
      'رنا',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('سامر الخطيب'), findsNothing);
    expect(repository.patientSearches, [null, 'رنا']);

    await tester.tap(find.byKey(const ValueKey('transfer.patient.52')));
    expect(opened, [52]);
  });

  testWidgets('an empty patient search says so', (tester) async {
    tall(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: transferOverrides(FakeTransferRepository(patients: [])),
        child: harness(const TransferPatientsView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(ar.transferPatientsEmpty), findsOneWidget);
  });
}
