import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/maintenance/rounds/model/round_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

import '../../../core/api/fake_adapter.dart';
import 'maintenance_round_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late MaintenanceRoundRepository repository;

  const request = RoundCreateRequest(
    clinicId: 4,
    kind: RoundKind.morning,
    failed: [
      FailedCheckRequest(
        chairId: 12,
        itemId: 2,
        note: 'الشفط ضعيف',
        categoryId: 2,
        mediaIds: [501],
      ),
    ],
  );

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/': FakeResponse(200, [
        clinic().toJson(),
        clinic(id: 9, type: 'diagnosis').toJson(),
      ]),
      'rounds/': FakeResponse(201, roundFor(request).toJson()),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiMaintenanceRoundRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'acc', refresh: 'ref'),
          ),
          sessionEvents: events,
          activeRole: () => 'technician',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
  });

  tearDown(() => events.close());

  test(
    'clinics reads GET clinics/?with=chair_status with the chairs',
    () async {
      final clinics = await repository.clinics();

      expect(clinics.map((c) => c.id), [4, 9]);
      expect(clinics.first.chairs!.map((c) => c.id), [13, 11, 12]);
      final sent = adapter.to('clinics/').single;
      expect(sent.method, 'GET');
      expect(sent.queryParameters, {'with': 'chair_status'});
    },
  );

  test('submit sends the clinic, kind and failed checks to POST rounds/ '
      'in one request', () async {
    final round = await repository.submit(request);

    expect(round.id, 30);
    expect(round.failedChecks, 1);
    expect(round.ticketIds, [71]);
    final sent = adapter.to('rounds/').single;
    expect(sent.method, 'POST');
    expect(sent.data, {
      'clinic_id': 4,
      'kind': 'morning',
      'failed': [
        {
          'chair_id': 12,
          'item_id': 2,
          'note': 'الشفط ضعيف',
          'category_id': 2,
          'media_ids': [501],
        },
      ],
    });
  });

  test('a second round is thrown as round_exists (409)', () async {
    answers['rounds/'] = const FakeResponse(409, {
      'code': 'round_exists',
      'message': 'This round was already submitted for the clinic today.',
      'details': {'round_id': 30},
    });

    await expectLater(
      repository.submit(request),
      throwsA(
        isA<ApiError>()
            .having((e) => e.code, 'code', 'round_exists')
            .having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });
}
