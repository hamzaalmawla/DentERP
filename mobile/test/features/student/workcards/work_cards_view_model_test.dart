import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/workcards/model/work_card_progress.dart';
import 'package:spu_dental/features/student/workcards/viewmodel/work_card_detail_view_model.dart';
import 'package:spu_dental/features/student/workcards/viewmodel/work_cards_list_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'workcards_fixtures.dart';

void main() {
  ProviderContainer container(
    FakeWorkCardsRepository repository, {
    bool lookupsFail = false,
    Locale locale = const Locale('ar'),
  }) {
    final c = ProviderContainer(
      overrides: workcardsOverrides(repository, lookupsFail: lookupsFail, locale: locale),
    );
    addTearDown(c.dispose);
    return c;
  }

  group('WorkCardsListViewModel', () {
    test('starts loading until the cards arrive', () async {
      final answer = Completer<List<Map<String, Object?>>>();
      final repository = FakeWorkCardsRepository()..listAnswer = answer.future;
      final c = container(repository);
      final sub = c.listen(workCardsListViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      expect(c.read(workCardsListViewModelProvider).isLoading, isTrue);
      answer.complete([listItemJson()]);
      final cards = await c.read(workCardsListViewModelProvider.future);
      expect(cards, hasLength(1));
    });

    test('test_us08_progress_shows_done_of_required_per_case_type', () async {
      final c = container(FakeWorkCardsRepository());
      final sub = c.listen(workCardsListViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final card = (await c.read(workCardsListViewModelProvider.future)).single;

      expect(card.cardNo, 'E-401');
      expect((card.completed, card.requiredCount), (3, 6));
      expect(card.fraction, 0.5);
      expect(card.caseTypes.map((t) => (t.caseTypeId, t.name, t.completed, t.requiredCount)), [
        (1, 'معالجة لبية أمامية', 2, 3),
        (2, 'معالجة لبية خلفية', 1, 1),
        (9, null, 0, 2),
      ]);
      expect(card.caseTypes.map((t) => t.isDone), [false, true, false]);
    });

    test('the cards still load when the lookups fail; case types have no name', () async {
      final c = container(FakeWorkCardsRepository(), lookupsFail: true);
      final sub = c.listen(workCardsListViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final card = (await c.read(workCardsListViewModelProvider.future)).single;

      expect(card.caseTypes.map((t) => t.name), everyElement(isNull));
      expect(card.caseTypes.first.completed, 2);
    });

    test('a failure is the error state, and reload loads again', () async {
      final repository = FakeWorkCardsRepository()
        ..listFailure = const ApiError(code: ApiError.networkError);
      final c = container(repository);
      final sub = c.listen(workCardsListViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(c.read(workCardsListViewModelProvider.future), throwsA(isA<ApiError>()));
      expect(c.read(workCardsListViewModelProvider).error, isA<ApiError>());

      repository
        ..listFailure = null
        ..listAnswer = Future.value([listItemJson(), listItemJson(id: 12)]);
      await c.read(workCardsListViewModelProvider.notifier).reload();

      expect(c.read(workCardsListViewModelProvider).value, hasLength(2));
      expect(repository.listCalls, 2);
    });

    test('an empty list is data, not an error', () async {
      final c = container(FakeWorkCardsRepository(list: []));
      final sub = c.listen(workCardsListViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      expect(await c.read(workCardsListViewModelProvider.future), isEmpty);
    });
  });

  group('WorkCardDetailViewModel', () {
    test('test_us08_card_detail_shows_progress_per_case_type_and_grades', () async {
      final repository = FakeWorkCardsRepository();
      final c = container(repository);
      final provider = workCardDetailViewModelProvider(11);
      final sub = c.listen(provider, (_, _) {});
      addTearDown(sub.close);

      final overview = await c.read(provider.future);

      expect(repository.detailCalls, [11]);
      expect(overview.summary.caseTypes.map((t) => '${t.completed}/${t.requiredCount}'), [
        '2/3',
        '1/1',
        '0/2',
      ]);
      final done = overview.cases.first;
      expect(done.caseTypeName, 'معالجة لبية أمامية');
      expect(done.status, CaseStatus.completed);
      expect((done.approvedSteps, done.totalSteps), (2, 2));
      expect(done.grades.map((g) => (g.order, g.stepName, g.grade)), [
        (1, 'فتح الحجرة', '8.50'),
        (2, 'التحضير', 'B'),
      ]);
    });

    test('only approved steps with a grade are listed as grades', () async {
      final c = container(FakeWorkCardsRepository());
      final provider = workCardDetailViewModelProvider(11);
      final sub = c.listen(provider, (_, _) {});
      addTearDown(sub.close);

      final open = (await c.read(provider.future)).cases.last;

      expect(open.caseTypeName, isNull);
      expect(open.tooth, isNull);
      expect((open.approvedSteps, open.totalSteps), (1, 2));
      expect(open.grades, isEmpty);
    });

    test('step names follow the app language', () async {
      final c = container(FakeWorkCardsRepository(), locale: const Locale('en'));
      final provider = workCardDetailViewModelProvider(11);
      final sub = c.listen(provider, (_, _) {});
      addTearDown(sub.close);

      final grades = (await c.read(provider.future)).cases.first.grades;

      expect(grades.map((g) => g.stepName), ['Access opening', 'Shaping']);
    });

    test('a failure is the error state, and reload loads again', () async {
      final repository = FakeWorkCardsRepository()
        ..detailFailure = const ApiError(code: 'not_found', statusCode: 404);
      final c = container(repository);
      final provider = workCardDetailViewModelProvider(11);
      final sub = c.listen(provider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(c.read(provider.future), throwsA(isA<ApiError>()));
      expect(c.read(provider).error, isA<ApiError>().having((e) => e.code, 'code', 'not_found'));

      repository
        ..detailFailure = null
        ..detailAnswer = Future.value(detailJson());
      await c.read(provider.notifier).reload();

      expect(c.read(provider).value, isA<WorkCardOverview>());
      expect(repository.detailCalls, [11, 11]);
    });
  });

  group('CaseTypeProgress', () {
    test('a case type with nothing required is never done', () {
      for (final completed in [0, 2]) {
        final progress = CaseTypeProgress(
          caseTypeId: 1,
          name: null,
          completed: completed,
          requiredCount: 0,
        );
        expect(progress.fraction, 0);
        expect(progress.isDone, isFalse);
      }
    });

    test('more done than required stays at a full bar', () {
      const progress = CaseTypeProgress(caseTypeId: 1, name: null, completed: 5, requiredCount: 3);
      expect(progress.fraction, 1);
    });
  });
}
