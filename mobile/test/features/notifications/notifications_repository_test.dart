import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/notifications/model/notifications_repository.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';

import '../../core/api/fake_adapter.dart';

void main() {
  late FakeAdapter adapter;
  late ProviderContainer container;
  late NotificationsRepository repository;

  Map<String, Object?> bodyOf(RequestOptions request) => request.data is String
      ? jsonDecode(request.data as String) as Map<String, Object?>
      : request.data as Map<String, Object?>;

  setUp(() {
    adapter = FakeAdapter((options) async {
      if (options.path.endsWith('notifications/read/')) {
        return const FakeResponse(200, {'marked': 2, 'unread_count': 1});
      }
      if (options.path.endsWith('notifications/')) {
        return const FakeResponse(200, {
          'count': 1,
          'next': null,
          'previous': null,
          'unread_count': 1,
          'results': [
            {
              'id': 4,
              'type': 'diagnosis_approved',
              'title': 'تمت الموافقة على التشخيص',
              'body': 'وافق مشرفك على تشخيصك.',
              'target': {'kind': 'diagnosis', 'object_id': 12},
              'created_at': '2026-12-12T09:00:00Z',
              'read_at': null,
            },
          ],
        });
      }
      return FakeResponse(404, errorBody('not_found'));
    });
    container = ProviderContainer();
    container.read(dioProvider).httpClientAdapter = adapter;
    repository = container.read(notificationsRepositoryProvider);
  });

  tearDown(() => container.dispose());

  test('test_st14_page_reads_get_notifications', () async {
    final page = await repository.page(2);

    final request = adapter.to('notifications/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'page': 2, 'page_size': NotificationsRepository.pageSize});
    expect(page.unreadCount, 1);
    expect(page.results.single.target?.kind, 'diagnosis');
    expect(page.results.single.target?.objectId, 12);
  });

  test('test_st14_mark_read_posts_ids', () async {
    final answer = await repository.markRead([4, 5]);

    final request = adapter.to('notifications/read/').single;
    expect(request.method, 'POST');
    expect(bodyOf(request), {
      'ids': [4, 5],
    });
    expect(answer.unreadCount, 1);
  });

  test('test_st14_mark_all_read_posts_all', () async {
    await repository.markAllRead();
    expect(bodyOf(adapter.to('notifications/read/').single), {'all': true});
  });

  test('test_st14_failure_is_an_api_error', () async {
    adapter.handler = (_) async => FakeResponse(403, errorBody('permission_denied'));
    await expectLater(
      repository.page(1),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'permission_denied')),
    );
  });
}
