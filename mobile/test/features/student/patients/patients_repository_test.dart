import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/patients/model/patients_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'patients_fixtures.dart';

void main() {
  late FakeAdapter adapter;
  late ApiPatientsRepository repository;

  void answer(Future<FakeResponse> Function(RequestOptions options) handler) {
    adapter = FakeAdapter(handler);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))..httpClientAdapter = adapter;
    repository = ApiPatientsRepository(ApiClient(dio));
  }

  test('myPatients reads GET patients/ with the page and the search', () async {
    answer(
      (_) async => FakeResponse(
        200,
        pageJson([
          rowJson(1, 'Rania', alerts: [alertJson('Anticoagulants', 'Warfarin')]),
        ], next: 'https://api.test/api/v1/patients/?page=3'),
      ),
    );

    final result = await repository.myPatients(page: 2, search: ' Ran ');

    final request = adapter.to('patients/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'page': 2, 'search': 'Ran'});
    expect(result.next, isNotNull);
    expect(result.results.single.fullName, 'Rania');
    expect(result.results.single.alerts.single.details, 'Warfarin');
  });

  test('myPatients leaves out an empty search', () async {
    answer((_) async => FakeResponse(200, pageJson(const [])));

    await repository.myPatients(search: '  ');

    expect(adapter.requests.single.queryParameters, {'page': 1});
  });

  test('patientFile reads GET patients/{id}/ with its alerts and assignments', () async {
    answer(
      (_) async =>
          FakeResponse(200, recordJson(4, 'Omar', alerts: [alertJson('Allergy', 'Penicillin')])),
    );

    final file = await repository.patientFile(4);

    expect(adapter.requests.single.path, 'patients/4/');
    expect(file.record.patient.fullName, 'Omar');
    expect(file.record.alerts.single.question, 'Allergy');
    expect(file.record.assignments.single.purpose, AssignmentPurpose.diagnosis);
    // The API does not list a patient's diagnoses, referrals or media yet.
    expect(file.diagnoses, isNull);
    expect(file.referrals, isNull);
    expect(file.media, isNull);
  });

  test('a patient outside my scope is thrown as the API error', () async {
    answer((_) async => FakeResponse(404, errorBody('not_found')));

    await expectLater(
      repository.patientFile(99),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
    );
  });
}
