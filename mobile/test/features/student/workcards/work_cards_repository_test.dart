import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/student/workcards/viewmodel/work_cards_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'workcards_fixtures.dart';

void main() {
  (ProviderContainer, FakeAdapter) start(Future<FakeResponse> Function(String path) answer) {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final adapter = FakeAdapter((options) => answer(options.path));
    container.read(dioProvider).httpClientAdapter = adapter;
    return (container, adapter);
  }

  test('list gets workcards/ and maps each card with its progress', () async {
    final (container, adapter) = start(
      (_) async => FakeResponse(200, [listItemJson(), listItemJson(id: 12, cardNo: 'E-402')]),
    );

    final cards = await container.read(workCardsRepositoryProvider).list();

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, endsWith('workcards/'));
    expect(cards.map((c) => c.card.cardNo), ['E-401', 'E-402']);
    expect(cards.first.progress.requiredCount, 6);
    expect(cards.first.progress.items.first.completed, 2);
  });

  test('detail gets workcards/{id}/ and maps cases and steps', () async {
    final (container, adapter) = start((_) async => FakeResponse(200, detailJson()));

    final detail = await container.read(workCardsRepositoryProvider).detail(11);

    expect(adapter.requests.single.path, endsWith('workcards/11/'));
    expect(detail.cases, hasLength(2));
    expect(detail.cases.first.caseRecord.status, CaseStatus.completed);
    expect(detail.cases.first.steps.first.gradeCode, 'B');
  });

  test('a failure is thrown as the API error', () async {
    final (container, _) = start((_) async => FakeResponse(404, errorBody('not_found')));

    await expectLater(
      container.read(workCardsRepositoryProvider).detail(99),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
    );
  });

  test('an answer that is not a list is an error', () async {
    final (container, _) = start((_) async => const FakeResponse(200, {'detail': 'x'}));

    await expectLater(
      container.read(workCardsRepositoryProvider).list(),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', ApiError.unknown)),
    );
  });
}
