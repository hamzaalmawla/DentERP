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

  /// The four answers of patient 4's record; [failing] answers 404 instead.
  Future<FakeResponse> recordAnswer(RequestOptions options, {String? failing}) async {
    if (options.path == failing) return FakeResponse(404, errorBody('not_found'));
    return FakeResponse(200, switch (options.path) {
      'patients/4/' => recordJson(4, 'Omar', alerts: [alertJson('Allergy', 'Penicillin')]),
      'patients/4/diagnoses/' => [
        diagnosis(12, status: DiagnosisStatus.submitted).toJson(),
        diagnosis(11, plan: [planItem(1, PlanItemStatus.referred)]).toJson(),
      ],
      'patients/4/referrals/' => [referral(21, ReferralStatus.inTreatment).toJson()],
      'patients/4/media/' => [
        media(32, MediaKind.photo).toJson(),
        media(31, MediaKind.xray).toJson(),
      ],
      _ => throw StateError('unexpected ${options.path}'),
    });
  }

  test('test_st04_patientFile_reads_the_record_and_its_three_lists', () async {
    answer(recordAnswer);

    final file = await repository.patientFile(4);

    expect(adapter.requests.map((r) => r.method).toSet(), {'GET'});
    expect(adapter.requests.map((r) => r.path), [
      'patients/4/',
      'patients/4/diagnoses/',
      'patients/4/referrals/',
      'patients/4/media/',
    ]);
    expect(file.record.patient.fullName, 'Omar');
    expect(file.record.alerts.single.question, 'Allergy');
    expect(file.record.assignments.single.purpose, AssignmentPurpose.diagnosis);
    // In the server's order: newest first.
    expect(file.diagnoses.map((d) => d.id), [12, 11]);
    expect(file.diagnoses.last.planItems.single.status, PlanItemStatus.referred);
    expect(file.referrals.single.status, ReferralStatus.inTreatment);
    expect(file.media.map((m) => (m.id, m.kind)), [
      (32, MediaKind.photo),
      (31, MediaKind.xray),
    ]);
  });

  for (final path in [
    'patients/4/',
    'patients/4/diagnoses/',
    'patients/4/referrals/',
    'patients/4/media/',
  ]) {
    test('patientFile throws the API error when GET $path fails', () async {
      answer((options) => recordAnswer(options, failing: path));

      await expectLater(
        repository.patientFile(4),
        throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
      );
    });
  }

  test('mediaLinks reads GET media/{id}/', () async {
    answer(
      (_) async => FakeResponse(200, linksOf(media(31, MediaKind.xray)).toJson()),
    );

    final links = await repository.mediaLinks(31);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, 'media/31/');
    expect(links.url, 'https://files.test/media/31?signature=1');
  });

  test('a file I may not open is thrown as the API error', () async {
    answer((_) async => FakeResponse(404, errorBody('not_found')));

    await expectLater(
      repository.mediaLinks(99),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
    );
  });

  test('a patient outside my scope is thrown as the API error', () async {
    answer((_) async => FakeResponse(404, errorBody('not_found')));

    await expectLater(
      repository.patientFile(99),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
    );
  });
}
