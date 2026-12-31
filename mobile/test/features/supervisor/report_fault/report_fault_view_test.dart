import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/supervisor/report_fault/model/fault_photos.dart';
import 'package:spu_dental/features/supervisor/report_fault/view/report_fault_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../shared/widgets/harness.dart';
import 'report_fault_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  late FakeReportFaultRepository repository;
  late FakeFaultPhotos photos;

  setUp(() {
    repository = FakeReportFaultRepository();
    photos = FakeFaultPhotos();
  });

  Future<void> show(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    bool lookupsFail = false,
  }) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: reportFaultOverrides(
          repository,
          photos,
          lookupsFail: lookupsFail,
        ),
        child: harness(const ReportFaultView(), locale: locale),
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

  Future<void> fill(
    WidgetTester tester, {
    String note = 'الكرسي يسرب ماء',
  }) async {
    await tapKey(tester, 'reportFault.clinic.4');
    await tapKey(tester, 'reportFault.chair.11');
    await tapKey(tester, 'reportFault.category.1');
    await tester.enterText(
      find.byKey(const ValueKey('reportFault.note')),
      note,
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'in Arabic, right to left: clinics, then the chosen clinic\'s chairs',
    (tester) async {
      await show(tester);

      expect(find.text(ar.reportFaultTitle), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('reportFault.send'))),
        ),
        TextDirection.rtl,
      );
      expect(
        find.byKey(const ValueKey('reportFault.clinic.3')),
        findsNothing,
      ); // the lab
      expect(
        find.byKey(const ValueKey('reportFault.chooseClinic')),
        findsOneWidget,
      );

      await tapKey(tester, 'reportFault.clinic.4');

      expect(find.text(ar.reportFaultChairLabel(1)), findsOneWidget);
      expect(find.text(ar.reportFaultChairOutOfService(3)), findsOneWidget);
      expect(find.text('تسرب ماء'), findsOneWidget);
    },
  );

  testWidgets('in English, left to right, with the English strings', (
    tester,
  ) async {
    await show(tester, locale: const Locale('en'));

    expect(find.text(en.reportFaultTitle), findsOneWidget);
    expect(find.text(en.reportFaultSend), findsOneWidget);
    expect(find.text(en.uploadsTakePhoto), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('reportFault.send'))),
      ),
      TextDirection.ltr,
    );
  });

  testWidgets('a blocking category says the chair goes out of service', (
    tester,
  ) async {
    await show(tester);

    await tapKey(tester, 'reportFault.category.1');
    expect(find.byKey(const ValueKey('reportFault.blocks')), findsOneWidget);

    await tapKey(tester, 'reportFault.category.2');
    expect(find.byKey(const ValueKey('reportFault.blocks')), findsNothing);
  });

  testWidgets(
    'the note is required: nothing is sent and the form says what is missing',
    (tester) async {
      await show(tester);
      await fill(tester, note: '  ');

      await tapKey(tester, 'reportFault.send');

      expect(repository.reports, isEmpty);
      expect(find.text(ar.reportFaultNoteRequired), findsOneWidget);
      expect(
        find.byKey(const ValueKey('reportFault.problem.chair')),
        findsNothing,
      );
    },
  );

  testWidgets('send with nothing chosen marks the chair, category and note', (
    tester,
  ) async {
    await show(tester);

    await tapKey(tester, 'reportFault.send');

    expect(
      find.byKey(const ValueKey('reportFault.problem.chair')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reportFault.problem.category')),
      findsOneWidget,
    );
    expect(find.text(ar.reportFaultNoteRequired), findsOneWidget);
    expect(repository.reports, isEmpty);
  });

  testWidgets(
    'the photo is queued, waits to upload, then goes with the report',
    (tester) async {
      await show(tester);
      await fill(tester);

      await tapKey(tester, 'reportFault.camera');

      expect(photos.picks.single.$1, MediaSource.camera);
      expect(find.text(ar.uploadsWaiting), findsOneWidget);
      expect(
        find.byKey(const ValueKey('reportFault.camera')),
        findsNothing,
      ); // one photo

      await tapKey(tester, 'reportFault.send');
      expect(repository.reports, isEmpty);
      expect(
        find.byKey(const ValueKey('reportFault.problem.photoWaiting')),
        findsOneWidget,
      );

      photos.setState(1, UploadState.uploaded, mediaId: 501);
      await tester.pumpAndSettle();
      expect(find.text(ar.uploadsUploaded), findsOneWidget);

      await tapKey(tester, 'reportFault.send');

      expect(repository.reports.single.mediaIds, [501]);
      expect(find.text(ar.reportFaultSentBlocking(70)), findsOneWidget);
      // The form starts again: no chair, no note, no photo.
      expect(find.byKey(const ValueKey('reportFault.photo.1')), findsNothing);
      final note = tester.widget<TextField>(
        find.byKey(const ValueKey('reportFault.note')),
      );
      expect(note.controller!.text, isEmpty);
    },
  );

  testWidgets('a failed photo can be tried again or removed', (tester) async {
    await show(tester);
    await fill(tester);
    await tapKey(tester, 'reportFault.gallery');
    photos.setState(1, UploadState.failed);
    await tester.pumpAndSettle();

    expect(find.text(ar.uploadsFailed), findsOneWidget);
    await tapKey(tester, 'reportFault.photo.1.retry');
    expect(photos.retried, [1]);
    expect(find.text(ar.uploadsWaiting), findsOneWidget);

    await tapKey(tester, 'reportFault.photo.1.remove');
    expect(photos.removed, [1]);
    expect(find.byKey(const ValueKey('reportFault.photo.1')), findsNothing);
    expect(find.byKey(const ValueKey('reportFault.camera')), findsOneWidget);
  });

  testWidgets('a refused camera shows the uploads message', (tester) async {
    await show(tester);
    photos.next = const CameraPermissionDeniedException();

    await tapKey(tester, 'reportFault.camera');

    expect(find.text(ar.uploadsCameraPermissionDenied), findsOneWidget);
  });

  testWidgets('an API refusal shows its message and keeps the note', (
    tester,
  ) async {
    await show(tester);
    await fill(tester);
    repository
      ..error = const ApiError(code: 'not_found', statusCode: 404)
      ..failing = 'report';

    await tapKey(tester, 'reportFault.send');

    expect(find.text(ar.apiErrorNotFound), findsOneWidget);
    final note = tester.widget<TextField>(
      find.byKey(const ValueKey('reportFault.note')),
    );
    expect(note.controller!.text, 'الكرسي يسرب ماء');
  });

  testWidgets('a failed load shows an error with a retry', (tester) async {
    await show(tester, lookupsFail: true);

    expect(find.byKey(const ValueKey('reportFault.error')), findsOneWidget);
    expect(find.text(ar.reportFaultLoadFailed), findsOneWidget);
  });

  testWidgets('no clinic set up', (tester) async {
    repository.clinicList = [];
    await show(tester);

    expect(
      find.byKey(const ValueKey('reportFault.clinics.empty')),
      findsOneWidget,
    );
  });

  testWidgets('the photo of a report closed unfinished is back, and can be '
      'removed', (tester) async {
    final photo = photos.leftBehind(faultPhotosOwner);
    await show(tester);
    expect(find.byKey(const ValueKey('reportFault.restored')), findsOneWidget);
    expect(find.text(ar.uploadsRestored), findsOneWidget);

    await tapKey(tester, 'reportFault.photo.$photo.remove');
    expect(photos.removed, [photo]);
    expect(find.byKey(const ValueKey('reportFault.restored')), findsNothing);
  });
}
