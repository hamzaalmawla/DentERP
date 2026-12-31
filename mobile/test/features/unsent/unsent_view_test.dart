import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/local_work/local_work.dart';
import 'package:spu_dental/features/unsent/view/unsent_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/widgets/confirm_dialog.dart';

import '../../core/uploads/upload_fakes.dart';
import '../../shared/widgets/harness.dart';

/// Keeps [works] for user 7; deleting and taking over change the list.
class _FakeWork implements LocalWork {
  final works = <KeptWork>[];
  final claimed = <String>[];
  bool broken = false;

  void add(
    String key, {
    KeptKind kind = KeptKind.photo,
    KeptPlace place = KeptPlace.caseStep,
    UploadState? state = UploadState.pending,
    bool canFinish = true,
    bool noUser = false,
    String? patientName,
    int? ticketId,
  }) => works.add(
    KeptWork(
      key: key,
      kind: kind,
      place: place,
      since: DateTime(2026, 12, 14, 10, 5),
      state: state,
      canFinish: canFinish,
      patientName: patientName,
      ticketId: ticketId,
      delete: () async {
        if (broken) throw StateError('disk');
        works.removeWhere((w) => w.key == key);
      },
      preview: noUser || kind == KeptKind.answers ? null : () async => tinyImage,
      claim: noUser
          ? () async {
              claimed.add(key);
              works.removeWhere((w) => w.key == key);
              add(key);
            }
          : null,
    ),
  );

  @override
  Future<List<KeptWork>> kept(int userId) async {
    if (broken) throw StateError('disk');
    return userId == 7 ? [...works] : const [];
  }

  @override
  Future<bool> hasUnsent(int userId) async => works.any((w) => !w.namesNoUser);

  @override
  Future<void> deleteFinished() async {}

  @override
  Future<void> resume() async {}
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));
  late _FakeWork work;

  setUp(() => work = _FakeWork());

  Future<void> show(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Size size = const Size(400, 2400),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localWorkProvider.overrideWithValue([work]),
          loggedInUserProvider.overrideWithValue(() async => 7),
        ],
        child: harness(const UnsentView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder byKey(String key) => find.byKey(ValueKey(key));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inDialog(String text) =>
      find.descendant(of: find.byType(ConfirmDialog), matching: find.text(text));

  testWidgets('in Arabic, right to left: what each is, what it is for and how to finish it', (
    tester,
  ) async {
    work
      ..add('a', kind: KeptKind.xray, state: UploadState.failed)
      ..add('b', kind: KeptKind.answers, place: KeptPlace.diagnosis, state: null, patientName: 'ليلى')
      ..add('c', place: KeptPlace.repair, ticketId: 70)
      ..add('d', place: KeptPlace.round, canFinish: false);
    await show(tester);

    expect(find.text(ar.unsentTitle), findsOneWidget);
    expect(Directionality.of(tester.element(byKey('unsent.a'))), TextDirection.rtl);
    void has(String row, List<String> texts) {
      for (final text in texts) {
        expect(
          find.descendant(of: byKey('unsent.$row'), matching: find.text(text)),
          findsOneWidget,
          reason: '$row: $text',
        );
      }
    }

    has('a', [ar.unsentXray, ar.unsentPlaceStep, ar.uploadsFailed, ar.unsentFinishStep]);
    has('b', [ar.unsentAnswersOf('ليلى'), ar.unsentAnswersNotSent, ar.unsentFinishDiagnosis]);
    has('c', [ar.unsentPlaceRepairOf(70), ar.uploadsWaiting, ar.unsentFinishRepair]);
    has('d', [ar.unsentPlaceRound, ar.unsentCannotFinish]);
    expect(find.descendant(of: byKey('unsent.a'), matching: find.byType(Image)), findsOneWidget);
    expect(find.text(ar.unsentNoUserTitle), findsNothing);
  });

  testWidgets('deleting asks first, and then the logout has nothing to warn about', (tester) async {
    work.add('a');
    await show(tester);

    await tap(tester, byKey('unsent.a.delete'));
    expect(inDialog(ar.unsentDeleteImageMessage), findsOneWidget);
    await tap(tester, inDialog(ar.widgetsCancel));
    expect(work.works, hasLength(1));

    await tap(tester, byKey('unsent.a.delete'));
    await tap(tester, inDialog(ar.unsentDelete));
    expect(await work.hasUnsent(7), isFalse);
    expect(byKey('unsent.empty'), findsOneWidget);
  });

  testWidgets('an image that names no user is apart, without its picture, and can be taken over', (
    tester,
  ) async {
    work
      ..add('old', noUser: true)
      ..add('closed', noUser: true, canFinish: false);
    await show(tester);
    expect(find.text(ar.unsentNoUserTitle), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(byKey('unsent.closed.claim'), findsNothing, reason: 'nothing to finish');

    await tap(tester, byKey('unsent.old.claim'));
    expect(inDialog(ar.unsentClaimMessage), findsOneWidget);
    await tap(tester, inDialog(ar.unsentClaim));
    expect(work.claimed, ['old']);
    expect(byKey('unsent.old.claim'), findsNothing);
  });

  testWidgets('a phone that cannot read it says so, and tries again', (tester) async {
    work.broken = true;
    await show(tester);
    expect(find.text(ar.unsentLoadFailed), findsOneWidget);
    work.broken = false;
    await tap(tester, find.text(ar.widgetsRetry));
    expect(byKey('unsent.empty'), findsOneWidget);
  });

  testWidgets('a deletion that fails keeps it and says so', (tester) async {
    work.add('a');
    await show(tester);
    work.broken = true;
    await tap(tester, byKey('unsent.a.delete'));
    await tap(tester, inDialog(ar.unsentDelete));
    expect(find.text(ar.unsentActionFailed), findsOneWidget);
    expect(byKey('unsent.a'), findsOneWidget);
  });

  testWidgets('in English, on a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    work
      ..add('a', place: KeptPlace.faultReport)
      ..add('old', noUser: true);
    await show(tester, locale: const Locale('en'), size: const Size(320, 3000));
    expect(find.text(en.unsentFinishFaultReport), findsOneWidget);
    expect(find.text(en.unsentNoUserNote), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
