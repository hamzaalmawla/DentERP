import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/report_fault/model/report_fault_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

import '../../../core/api/fake_adapter.dart';
import 'report_fault_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late ReportFaultRepository repository;

  const request = TicketCreateRequest(
    chairId: 11,
    categoryId: 1,
    description: 'الكرسي يسرب ماء',
    mediaIds: [501],
  );

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/': FakeResponse(200, [
        clinic().toJson(),
        clinic(id: 9, type: 'diagnosis').toJson(),
      ]),
      'tickets/': FakeResponse(201, ticketFor(request).toJson()),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiReportFaultRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'acc', refresh: 'ref'),
          ),
          sessionEvents: events,
          activeRole: () => 'supervisor',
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
      expect(clinics.first.chairs!.map((c) => (c.id, c.status)), [
        (13, ChairStatus.outOfService),
        (11, ChairStatus.inService),
        (12, ChairStatus.inService),
      ]);
      final sent = adapter.to('clinics/').single;
      expect(sent.method, 'GET');
      expect(sent.queryParameters, {'with': 'chair_status'});
    },
  );

  test(
    'report sends the chair, category, note and media ids to POST tickets/',
    () async {
      final ticket = await repository.report(request);

      expect(ticket.id, 70);
      expect(ticket.status, TicketStatus.open);
      final sent = adapter.to('tickets/').single;
      expect(sent.method, 'POST');
      expect(sent.data, {
        'chair_id': 11,
        'category_id': 1,
        'description': 'الكرسي يسرب ماء',
        'media_ids': [501],
      });
    },
  );

  test('a refusal is thrown as an ApiError with its code', () async {
    answers['tickets/'] = const FakeResponse(400, {
      'code': 'note_required',
      'message': 'Write what is wrong.',
      'details': <String, Object?>{},
    });

    await expectLater(
      repository.report(request),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'note_required')),
    );
  });
}
