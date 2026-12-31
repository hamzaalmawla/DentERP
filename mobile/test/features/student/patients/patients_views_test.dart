import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/features/student/patients/model/patient_file.dart';
import 'package:spu_dental/features/student/patients/view/my_patients_view.dart';
import 'package:spu_dental/features/student/patients/view/patient_media_view.dart';
import 'package:spu_dental/features/student/patients/view/patient_record_view.dart';
import 'package:spu_dental/features/student/patients/viewmodel/patients_providers.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import 'patients_fixtures.dart';

class _Lookups implements LookupsRepository {
  @override
  Future<Lookups> load() async => lookupsWith();

  @override
  Future<Lookups> refresh() => load();
}

final _alert = [alertJson('Anticoagulants', 'Warfarin')];

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  FakePatientsRepository repository, {
  Locale locale = const Locale('ar'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        patientsRepositoryProvider.overrideWithValue(repository),
        lookupsRepositoryProvider.overrideWithValue(_Lookups()),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  FakePatientsRepository fullRepository() => FakePatientsRepository(
    pages: {
      1: page([row(1, 'Amal'), row(2, 'Bassel', alerts: _alert)]),
    },
    files: {
      2: PatientFile(
        record: record(2, 'Bassel', alerts: _alert),
        diagnoses: [
          diagnosis(
            1,
            plan: [planItem(1, PlanItemStatus.referred), planItem(2, PlanItemStatus.done)],
          ),
        ],
        referrals: [referral(1, ReferralStatus.inTreatment)],
        media: [media(1, MediaKind.xray), media(2, MediaKind.photo)],
      ),
      1: patientFile(record(1, 'Amal')),
    },
  );

  group('My patients', () {
    testWidgets('test_st03_list_shows_alert_patients_first_in_arabic_rtl', (tester) async {
      int? opened;
      await _pump(tester, MyPatientsView(onOpen: (id) => opened = id), fullRepository());

      expect(find.widgetWithText(AppBar, ar.navPatients), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(MyPatientsView))), TextDirection.rtl);
      final top = tester.getTopLeft(find.text('Bassel')).dy;
      expect(top, lessThan(tester.getTopLeft(find.text('Amal')).dy));
      expect(find.byKey(const ValueKey('patients.alert.2')), findsOneWidget);
      expect(find.byKey(const ValueKey('patients.alert.1')), findsNothing);
      expect(find.bySemanticsLabel(RegExp(ar.patientsAlertCount(1))), findsOneWidget);

      await tester.tap(find.text('Bassel'));
      expect(opened, 2);
    });

    testWidgets('no patients shows the empty state', (tester) async {
      await _pump(tester, MyPatientsView(onOpen: (_) {}), FakePatientsRepository());

      expect(find.text(ar.patientsEmpty), findsOneWidget);
    });

    testWidgets('a failed load shows the error and retries', (tester) async {
      final repository = fullRepository()..failWith = const ApiError(code: ApiError.networkError);
      await _pump(tester, MyPatientsView(onOpen: (_) {}), repository);
      expect(find.text(ar.apiErrorNetworkError), findsOneWidget);

      repository.failWith = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.text('Bassel'), findsOneWidget);
    });

    testWidgets('searching sends the text to the server', (tester) async {
      final repository = fullRepository();
      await _pump(tester, MyPatientsView(onOpen: (_) {}), repository);

      await tester.enterText(find.byKey(const ValueKey('patients.search')), 'Am');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(repository.listCalls.last, (1, 'Am'));
      expect(find.text('Bassel'), findsNothing);
      expect(find.text('Amal'), findsOneWidget);
    });
  });

  group('Patient record', () {
    testWidgets('test_us12_alert_banner_on_the_patient_record_in_both_languages', (tester) async {
      for (final (locale, l10n) in [(const Locale('ar'), ar), (const Locale('en'), en)]) {
        await _pump(
          tester,
          const PatientRecordView(patientId: 2),
          fullRepository(),
          locale: locale,
        );

        expect(find.byType(PatientAlertBanner), findsOneWidget, reason: '$locale');
        await tester.tap(find.text('Anticoagulants: Warfarin'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.widgetsPatientAlertsTitle), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the alert banner stays on screen while the record scrolls', (tester) async {
      await _pump(tester, const PatientRecordView(patientId: 2), fullRepository());

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.byType(PatientAlertBanner).hitTestable(), findsOneWidget);
    });

    testWidgets('test_st04_record_shows_details_assignments_plan_referrals_and_media', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, const PatientRecordView(patientId: 2), fullRepository());

      expect(Directionality.of(tester.element(find.byType(PatientRecordView))), TextDirection.rtl);
      expect(find.widgetWithText(AppBar, 'Bassel'), findsOneWidget);
      expect(find.textContaining('F-2'), findsOneWidget);
      expect(find.text(ar.patientsPurposeDiagnosis), findsOneWidget);
      // The rows say the main thing, so most visits need no sheet.
      expect(find.text('Pulpitis'), findsOneWidget);
      expect(find.text(ar.patientsMediaCount(2)), findsOneWidget);
      expect(find.text(ar.patientsReferralCount(1)), findsOneWidget);

      Future<void> open(String part) async {
        await tester.tap(find.byKey(ValueKey('patients.part.$part')));
        await tester.pumpAndSettle();
      }

      Future<void> close() async {
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
      }

      await open('details');
      expect(
        find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('09330002')),
        findsOneWidget,
      );
      await close();

      await open('diagnoses');
      expect(find.text(ar.patientsDiagnosisStatusApproved), findsOneWidget);
      expect(find.text('Endodontic treatment'), findsNWidgets(2));
      expect(find.text(ar.patientsPlanStatusReferred), findsOneWidget);
      expect(find.text(ar.patientsPlanStatusDone), findsOneWidget);
      await close();

      await open('referrals');
      expect(find.text(ar.patientsReferralStatusInTreatment), findsOneWidget);
      expect(find.text('Root canal'), findsOneWidget);
      await close();

      await open('media');
      expect(find.text(ar.patientsMediaKindXray), findsOneWidget);
      expect(find.text(ar.patientsMediaKindPhoto), findsOneWidget);
    });

    testWidgets('test_st04_only_my_own_case_opens', (tester) async {
      final opened = <int>[];
      final base = record(1, 'Amal');
      Assignment treatment(int id, int student, int caseId) => base.assignments.single.copyWith(
        id: id,
        studentId: student,
        caseId: caseId,
        purpose: AssignmentPurpose.treatment,
      );
      await _pump(
        tester,
        PatientRecordView(patientId: 1, myUserId: 7, onOpenCase: opened.add),
        FakePatientsRepository(
          files: {
            1: patientFile(base.copyWith(assignments: [treatment(1, 7, 21), treatment(2, 8, 22)])),
          },
        ),
      );

      await tester.tap(find.byKey(const ValueKey('patients.assignment.1')));
      await tester.tap(find.byKey(const ValueKey('patients.assignment.2')), warnIfMissed: false);
      expect(opened, [21]);
    });

    testWidgets('test_st04_an_empty_list_shows_the_empty_text_in_both_languages', (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (locale, l10n) in [(const Locale('ar'), ar), (const Locale('en'), en)]) {
        await _pump(
          tester,
          const PatientRecordView(patientId: 1),
          fullRepository(),
          locale: locale,
        );

        expect(find.byType(PatientAlertBanner), findsOneWidget);
        expect(find.text(l10n.patientsNone), findsNWidgets(3), reason: '$locale');
      }
    });

    group('a photo', () {
      /// The record of patient 2, tall enough to show every section.
      Future<void> openRecord(
        WidgetTester tester,
        FakePatientsRepository repository, {
        Locale locale = const Locale('ar'),
      }) async {
        tester.view.physicalSize = const Size(1080, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(tester, const PatientRecordView(patientId: 2), repository, locale: locale);
        await tester.tap(find.byKey(const ValueKey('patients.part.media')));
        await tester.pumpAndSettle();
      }

      Future<void> open(WidgetTester tester, int mediaId) async {
        await tester.tap(find.byKey(ValueKey('patients.media.$mediaId')));
        await tester.pumpAndSettle();
      }

      String shownUrl(WidgetTester tester) =>
          (tester.widget<Image>(find.byType(Image)).image as NetworkImage).url;

      testWidgets('test_st04_opens_from_its_signed_link_asked_for_when_opened', (tester) async {
        final repository = fullRepository();
        await openRecord(tester, repository);
        // The record itself asks for no link: they are valid ten minutes only.
        expect(repository.linkCalls, isEmpty);

        await open(tester, 1);

        expect(repository.linkCalls, [1]);
        expect(shownUrl(tester), 'https://files.test/media/1?signature=1');
        expect(find.widgetWithText(AppBar, ar.patientsMediaKindXray), findsOneWidget);
        expect(Directionality.of(tester.element(find.byType(PatientMediaView))), TextDirection.rtl);
      });

      testWidgets('asks for a new link each time it is opened', (tester) async {
        final repository = fullRepository();
        await openRecord(tester, repository);
        await open(tester, 2);
        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();
        expect(find.byType(PatientMediaView), findsNothing);

        await open(tester, 2);

        expect(repository.linkCalls, [2, 2]);
        expect(shownUrl(tester), 'https://files.test/media/2?signature=2');
      });

      testWidgets('test_us12_shows_the_alert_banner', (tester) async {
        await openRecord(tester, fullRepository());
        await open(tester, 1);

        expect(find.byType(PatientAlertBanner), findsOneWidget);
        expect(find.text('Anticoagulants: Warfarin'), findsOneWidget);
      });

      testWidgets('a failed link shows the localized error and retries', (tester) async {
        for (final (locale, l10n) in [(const Locale('ar'), ar), (const Locale('en'), en)]) {
          final repository = fullRepository()
            ..linksFailWith = const ApiError(code: 'not_found', statusCode: 404);
          await openRecord(tester, repository, locale: locale);
          await open(tester, 1);

          expect(find.text(l10n.apiErrorNotFound), findsOneWidget, reason: '$locale');
          expect(find.byType(Image), findsNothing);

          repository.linksFailWith = null;
          await tester.tap(find.text(l10n.widgetsRetry));
          await tester.pumpAndSettle();
          expect(repository.linkCalls, [1, 1]);
          expect(shownUrl(tester), 'https://files.test/media/1?signature=2');
          await tester.tap(find.byType(CloseButton));
          await tester.pumpAndSettle();
          await tester.pumpWidget(const SizedBox());
        }
      });

      testWidgets('an image that does not load says so and asks for a new link', (tester) async {
        final repository = fullRepository();
        await openRecord(tester, repository);
        await open(tester, 1);

        // As when the link is over its ten minutes.
        final image = tester.widget<Image>(find.byType(Image));
        final context = tester.element(find.byType(Image));
        final failed = image.errorBuilder!(context, Exception('403'), null) as ErrorState;
        expect(failed.message, ar.patientsMediaLoadFailed);
        failed.onRetry!();
        await tester.pumpAndSettle();

        expect(repository.linkCalls, [1, 1]);
      });
    });

    group('the diagnosis button', () {
      final button = find.byKey(const ValueKey('patients.openDiagnosis'));

      /// Patient 1 with one active assignment of [purpose] held by student [holder].
      FakePatientsRepository assigned(
        AssignmentPurpose purpose, {
        int holder = 7,
        List<Diagnosis> diagnoses = const [],
      }) {
        final base = record(1, 'Amal');
        return FakePatientsRepository(
          files: {
            1: patientFile(
              base.copyWith(
                assignments: [
                  base.assignments.single.copyWith(studentId: holder, purpose: purpose),
                ],
              ),
              diagnoses: diagnoses,
            ),
          },
        );
      }

      Future<void> show(
        WidgetTester tester,
        FakePatientsRepository repository, {
        int? me = 7,
        VoidCallback? onOpen,
        Locale locale = const Locale('ar'),
      }) => _pump(
        tester,
        PatientRecordView(patientId: 1, myUserId: me, onOpenDiagnosis: onOpen),
        repository,
        locale: locale,
      );

      testWidgets('test_us11_opens_my_diagnosis_of_the_patient_in_both_languages', (tester) async {
        for (final (locale, l10n) in [(const Locale('ar'), ar), (const Locale('en'), en)]) {
          var opened = 0;
          await show(
            tester,
            assigned(AssignmentPurpose.diagnosis),
            onOpen: () => opened++,
            locale: locale,
          );

          expect(
            find.descendant(of: button, matching: find.text(l10n.patientsOpenDiagnosis)),
            findsOneWidget,
          );
          await tester.tap(button);
          expect(opened, 1);
        }
      });

      testWidgets('test_st06_names_what_it_does_for_each_state_of_the_diagnosis', (tester) async {
        final approved = diagnosis(3);
        for (final l10n in [ar, en]) {
          for (final (diagnoses, label) in [
            (const <Diagnosis>[], l10n.patientsOpenDiagnosis),
            ([diagnosis(4, status: DiagnosisStatus.draft)], l10n.patientsContinueDiagnosis),
            ([diagnosis(4, status: DiagnosisStatus.returned)], l10n.patientsContinueDiagnosis),
            ([diagnosis(4, status: DiagnosisStatus.submitted)], l10n.patientsViewDiagnosis),
            // The newest one counts: a later diagnosis is a new record (BR-02).
            ([approved], l10n.patientsNewDiagnosis),
            (
              [diagnosis(4, status: DiagnosisStatus.draft), approved],
              l10n.patientsContinueDiagnosis,
            ),
          ]) {
            await tester.pumpWidget(const SizedBox());
            await show(
              tester,
              assigned(AssignmentPurpose.diagnosis, diagnoses: diagnoses),
              onOpen: () {},
              locale: Locale(l10n.localeName),
            );
            expect(find.descendant(of: button, matching: find.text(label)), findsOneWidget);
          }
        }
      });

      testWidgets('is hidden when I only treat the patient', (tester) async {
        await show(tester, assigned(AssignmentPurpose.treatment), onOpen: () {});
        expect(button, findsNothing);
      });

      testWidgets('is hidden when the diagnosis is another student\'s', (tester) async {
        await show(tester, assigned(AssignmentPurpose.diagnosis, holder: 8), onOpen: () {});
        expect(find.text(ar.patientsPurposeDiagnosis), findsOneWidget);
        expect(button, findsNothing);
      });

      testWidgets('is hidden while my user id is not known', (tester) async {
        await show(tester, assigned(AssignmentPurpose.diagnosis), me: null, onOpen: () {});
        expect(button, findsNothing);
      });

      testWidgets('is hidden when nothing opens the diagnosis', (tester) async {
        await show(tester, assigned(AssignmentPurpose.diagnosis));
        expect(button, findsNothing);
      });
    });

    testWidgets('a patient outside my scope shows the error', (tester) async {
      final repository = FakePatientsRepository()
        ..failWith = const ApiError(code: 'not_found', statusCode: 404);
      await _pump(tester, const PatientRecordView(patientId: 9), repository);

      expect(find.text(ar.apiErrorNotFound), findsOneWidget);
    });
  });
}
