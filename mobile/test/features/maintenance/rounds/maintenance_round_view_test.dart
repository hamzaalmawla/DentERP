import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/maintenance/rounds/view/maintenance_round_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';

import '../../../shared/widgets/harness.dart';
import 'maintenance_round_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  late FakeRoundRepository repository;
  late FakeRoundPhotos photos;

  setUp(() {
    repository = FakeRoundRepository();
    photos = FakeRoundPhotos();
  });

  Future<void> show(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Lookups? lookups,
    bool lookupsFail = false,
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: roundOverrides(
          repository,
          photos,
          lookups: lookups,
          lookupsFail: lookupsFail,
          now: now,
        ),
        child: harness(const MaintenanceRoundView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder byKey(String key) => find.byKey(ValueKey(key));

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = byKey(key);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('in Arabic, right to left: clinics, the morning round and its '
      'time, then the chairs of the chosen clinic', (tester) async {
    await show(tester);

    expect(find.text(ar.mtRoundTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(byKey('mtRound.submit'))),
      TextDirection.rtl,
    );
    expect(
      find.text(ar.mtRoundClinicLabel('2', 'عيادة اللبية')),
      findsOneWidget,
    );
    expect(byKey('mtRound.clinic.3'), findsNothing); // the lab
    expect(byKey('mtRound.chooseClinic'), findsOneWidget);
    expect(
      tester.widget<SegmentedButton<RoundKind>>(byKey('mtRound.kind')).selected,
      {RoundKind.morning},
    );
    expect(find.text(ar.mtRoundWindow('08:00', '10:30')), findsOneWidget);

    await tapKey(tester, 'mtRound.clinic.4');

    expect(find.text(ar.mtRoundProgress(0, 3)), findsOneWidget);
    for (final chair in const [11, 12, 13]) {
      expect(byKey('mtRound.chair.$chair.mark.unchecked'), findsOneWidget);
    }
    expect(byKey('mtRound.chair.13.outOfService'), findsOneWidget);
    expect(find.text('الإضاءة'), findsNWidgets(3));
    expect(find.text('الشفط'), findsNWidgets(3));
  });

  testWidgets(
    'test_us18_all_ok_marks_every_chair_in_one_tap_and_submits_one_request',
    (tester) async {
      await show(tester);
      await tapKey(tester, 'mtRound.clinic.4');
      // Said once, over the chairs.
      expect(find.text(ar.mtRoundChecklistHint), findsOneWidget);

      await tapKey(tester, 'mtRound.allOk');

      for (final chair in const [11, 12, 13]) {
        expect(byKey('mtRound.chair.$chair.mark.ok'), findsOneWidget);
      }
      expect(find.text(ar.mtRoundProgress(3, 3)), findsOneWidget);

      await tapKey(tester, 'mtRound.submit');

      expect(repository.submitted, hasLength(1));
      expect(repository.submitted.single.failed, isEmpty);
      expect(find.text(ar.mtRoundSent(0)), findsOneWidget);
      expect(byKey('mtRound.done.submitted'), findsOneWidget);
      expect(find.text(ar.mtRoundDoneFailed(0)), findsOneWidget);
      expect(byKey('mtRound.submit'), findsNothing);
    },
  );

  testWidgets('test_us18_a_fault_row_needs_a_note, then sends its category, '
      'note and photo', (tester) async {
    await show(tester);
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.chair.12.item.2');
    expect(byKey('mtRound.chair.12.mark.fault'), findsOneWidget);
    expect(find.text(ar.mtRoundFaultHeading('الشفط')), findsOneWidget);
    await tapKey(tester, 'mtRound.allOk');
    expect(byKey('mtRound.chair.12.mark.fault'), findsOneWidget);
    await tapKey(tester, 'mtRound.fault.12.2.category.1');
    expect(byKey('mtRound.fault.12.2.blocks'), findsOneWidget);

    await tapKey(tester, 'mtRound.submit');

    expect(repository.submitted, isEmpty);
    expect(find.text(ar.mtRoundNoteRequired), findsOneWidget);
    expect(byKey('mtRound.problem.faults'), findsOneWidget);

    await tester.enterText(byKey('mtRound.fault.12.2.note'), 'الشفط ضعيف');
    await tapKey(tester, 'mtRound.fault.12.2.camera');
    expect(find.text(ar.uploadsWaiting), findsOneWidget);
    await tapKey(tester, 'mtRound.submit');
    expect(repository.submitted, isEmpty);
    expect(byKey('mtRound.fault.12.2.problem.photoWaiting'), findsOneWidget);

    photos.setState(1, UploadState.uploaded, mediaId: 501);
    await tester.pumpAndSettle();
    await tapKey(tester, 'mtRound.submit');

    final failed = repository.submitted.single.failed!.single;
    expect(failed.chairId, 12);
    expect(failed.itemId, 2);
    expect(failed.note, 'الشفط ضعيف');
    expect(failed.categoryId, 1);
    expect(failed.mediaIds, [501]);
    expect(photos.picks.single.$1, MediaSource.camera);
    expect(find.text(ar.mtRoundSent(1)), findsOneWidget);
    expect(find.text(ar.mtRoundDoneFailed(1)), findsOneWidget);
  });

  testWidgets('unchecked chairs are named before sending', (tester) async {
    await show(tester);
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.chair.11.ok');
    expect(byKey('mtRound.chair.11.mark.ok'), findsOneWidget);

    await tapKey(tester, 'mtRound.submit');

    expect(repository.submitted, isEmpty);
    expect(find.text(ar.mtRoundUnchecked(2)), findsOneWidget);
  });

  testWidgets('test_us18_a_second_round_shows_the_already_submitted_message', (
    tester,
  ) async {
    repository
      ..error = const ApiError(code: 'round_exists', statusCode: 409)
      ..failing = 'submit';
    await show(tester);
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.allOk');

    await tapKey(tester, 'mtRound.submit');

    expect(byKey('mtRound.done.exists'), findsOneWidget);
    expect(find.text(ar.mtRoundAlreadySubmitted), findsNWidgets(2));
    expect(byKey('mtRound.submit'), findsNothing);

    // The afternoon round is another round.
    await tapKey(tester, 'mtRound.kind.afternoon');
    expect(byKey('mtRound.done.exists'), findsNothing);
    expect(byKey('mtRound.submit'), findsOneWidget);
    expect(find.text(ar.mtRoundWindow('13:00', '15:00')), findsOneWidget);
  });

  testWidgets('another refusal shows its message and keeps the marks', (
    tester,
  ) async {
    repository
      ..error = const ApiError(code: 'chair_not_in_clinic')
      ..failing = 'submit';
    await show(tester);
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.allOk');

    await tapKey(tester, 'mtRound.submit');

    expect(find.text(ar.apiErrorChairNotInClinic), findsOneWidget);
    expect(byKey('mtRound.chair.11.mark.ok'), findsOneWidget);
  });

  testWidgets('changing the clinic of a marked round asks first', (
    tester,
  ) async {
    await show(tester);
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.allOk');

    await tapKey(tester, 'mtRound.clinic.9');
    expect(find.text(ar.mtRoundChangeClinicTitle), findsOneWidget);
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();
    expect(byKey('mtRound.chair.11.mark.ok'), findsOneWidget);

    await tapKey(tester, 'mtRound.clinic.9');
    await tester.tap(find.text(ar.mtRoundChangeClinicConfirm));
    await tester.pumpAndSettle();
    expect(byKey('mtRound.chair.21.mark.unchecked'), findsOneWidget);
    expect(byKey('mtRound.chair.11'), findsNothing);
  });

  testWidgets('an empty checklist gives each chair one fault chip', (
    tester,
  ) async {
    await show(tester, lookups: roundLookups(emptyChecklist: true));
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.chair.11.item.none');
    expect(find.text(ar.mtRoundFaultHeadingNoItem), findsOneWidget);
    expect(byKey('mtRound.chair.11.mark.fault'), findsOneWidget);
  });

  testWidgets('in English, left to right', (tester) async {
    await show(tester, locale: const Locale('en'));
    await tapKey(tester, 'mtRound.clinic.4');

    expect(find.text(en.mtRoundAllOk), findsOneWidget);
    expect(find.text(en.mtRoundMorning), findsOneWidget);
    expect(
      Directionality.of(tester.element(byKey('mtRound.allOk'))),
      TextDirection.ltr,
    );
  });

  testWidgets('a load failure shows a retry', (tester) async {
    repository.error = const ApiError(code: 'network_error');
    await show(tester);
    expect(byKey('mtRound.error'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();
    expect(byKey('mtRound.clinic.4'), findsOneWidget);
  });

  testWidgets('no clinic with chairs', (tester) async {
    repository.clinicList = [];
    await show(tester);
    expect(byKey('mtRound.clinics.empty'), findsOneWidget);
  });

  testWidgets('test_mt03_a_round_after_its_hours_says_it_will_be_marked_late', (
    tester,
  ) async {
    for (final (locale, l10n) in [
      (const Locale('ar'), ar),
      (const Locale('en'), en),
    ]) {
      repository = FakeRoundRepository()..late = true;
      await tester.pumpWidget(const SizedBox());
      // After 15:00, the end of the afternoon round.
      await show(tester, locale: locale, now: DateTime(2026, 12, 14, 15, 1));

      expect(find.text(l10n.mtRoundLateHint), findsOneWidget);

      await tapKey(tester, 'mtRound.clinic.4');
      await tapKey(tester, 'mtRound.allOk');
      await tapKey(tester, 'mtRound.submit');

      expect(repository.submitted, hasLength(1));
      expect(find.text(l10n.mtRoundDoneLate), findsOneWidget);
      expect(byKey('mtRound.lateHint'), findsNothing);
    }
  });

  testWidgets('a round in its hours has no mark', (tester) async {
    // The last minute of the afternoon round still counts.
    await show(tester, now: DateTime(2026, 12, 14, 15));

    expect(byKey('mtRound.lateHint'), findsNothing);
    // The morning round ended at 10:30.
    await tapKey(tester, 'mtRound.kind.morning');
    expect(byKey('mtRound.lateHint'), findsOneWidget);

    await tapKey(tester, 'mtRound.kind.afternoon');
    await tapKey(tester, 'mtRound.clinic.4');
    await tapKey(tester, 'mtRound.allOk');
    await tapKey(tester, 'mtRound.submit');
    expect(find.text(ar.mtRoundDoneLate), findsNothing);
  });

  testWidgets('the photo of a round closed unfinished is back on its chair', (
    tester,
  ) async {
    photos.leftBehind((chairId: 12, itemId: 2));
    await show(tester);
    expect(find.text(ar.uploadsRestored), findsOneWidget);
    expect(byKey('mtRound.fault.12.2.photo.1'), findsOneWidget);

    await tapKey(tester, 'mtRound.fault.12.2.photo.1.remove');
    expect(photos.removed, [1]);
    expect(find.text(ar.uploadsRestored), findsNothing);
  });
}
