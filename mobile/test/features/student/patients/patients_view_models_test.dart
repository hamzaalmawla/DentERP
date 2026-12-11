import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/patients/model/alerts_first.dart';
import 'package:spu_dental/features/student/patients/model/patient_file.dart';
import 'package:spu_dental/features/student/patients/viewmodel/my_patients_view_model.dart';
import 'package:spu_dental/features/student/patients/viewmodel/patient_record_view_model.dart';
import 'package:spu_dental/features/student/patients/viewmodel/patients_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';

import 'patients_fixtures.dart';

class _FakeLookups implements LookupsRepository {
  _FakeLookups([this.fail = false]);

  final bool fail;

  @override
  Future<Lookups> load() async {
    if (fail) throw const ApiError(code: ApiError.networkError);
    return lookupsWith();
  }

  @override
  Future<Lookups> refresh() => load();
}

ProviderContainer _container(FakePatientsRepository repository, {bool lookupsFail = false}) {
  final container = ProviderContainer(
    overrides: [
      patientsRepositoryProvider.overrideWithValue(repository),
      lookupsRepositoryProvider.overrideWithValue(_FakeLookups(lookupsFail)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Keeps an auto-dispose [provider] alive for the test, as a screen would.
void _listen(ProviderContainer container, ProviderListenable<Object?> provider) {
  final subscription = container.listen(provider, (_, _) {});
  addTearDown(subscription.close);
}

final _alert = [alertJson('Anticoagulants', 'Warfarin')];

void main() {
  group('alerts first', () {
    test('test_st03_patients_with_alerts_come_first_keeping_server_order', () {
      final sorted = sortAlertsFirst([
        row(1, 'A'),
        row(2, 'B', alerts: _alert),
        row(3, 'C'),
        row(4, 'D', alerts: _alert),
      ]);
      expect(sorted.map((r) => r.id), [2, 4, 1, 3]);
    });
  });

  group('MyPatientsViewModel', () {
    test('test_st03_my_patients_load_with_alerts_first', () async {
      final repository = FakePatientsRepository(
        pages: {
          1: page([row(1, 'Amal'), row(2, 'Bassel', alerts: _alert), row(3, 'Chadi')]),
        },
      );
      final container = _container(repository);
      _listen(container, myPatientsViewModelProvider);

      final state = await container.read(myPatientsViewModelProvider.future);

      expect(state.rows.map((r) => r.id), [2, 1, 3]);
      expect(state.hasMore, isFalse);
      expect(repository.listCalls, [(1, null)]);
    });

    test('load more appends the next page and keeps alerts first across pages', () async {
      final repository = FakePatientsRepository(
        pages: {
          1: page([row(1, 'Amal'), row(2, 'Bassel')], next: 'patients/?page=2'),
          2: page([row(3, 'Chadi', alerts: _alert)]),
        },
      );
      final container = _container(repository);
      _listen(container, myPatientsViewModelProvider);
      await container.read(myPatientsViewModelProvider.future);
      expect(container.read(myPatientsViewModelProvider).value!.hasMore, isTrue);

      await container.read(myPatientsViewModelProvider.notifier).loadMore();

      final state = container.read(myPatientsViewModelProvider).value!;
      expect(state.rows.map((r) => r.id), [3, 1, 2]);
      expect(state.hasMore, isFalse);
      expect(repository.listCalls.last, (2, null));
    });

    test('search asks the server again from the first page', () async {
      final repository = FakePatientsRepository(
        pages: {
          1: page([row(1, 'Amal'), row(2, 'Bassel')]),
        },
      );
      final container = _container(repository);
      _listen(container, myPatientsViewModelProvider);
      await container.read(myPatientsViewModelProvider.future);

      await container.read(myPatientsViewModelProvider.notifier).search('Bas');

      final state = container.read(myPatientsViewModelProvider).value!;
      expect(state.search, 'Bas');
      expect(state.rows.map((r) => r.id), [2]);
      expect(repository.listCalls.last, (1, 'Bas'));
    });

    test('a failed load is an error the view can retry', () async {
      final repository = FakePatientsRepository(
        pages: {
          1: page([row(1, 'Amal')]),
        },
      )..failWith = const ApiError(code: ApiError.networkError);
      final container = _container(repository);
      _listen(container, myPatientsViewModelProvider);

      await expectLater(
        container.read(myPatientsViewModelProvider.future),
        throwsA(isA<ApiError>()),
      );
      expect(container.read(myPatientsViewModelProvider).error, isA<ApiError>());

      repository.failWith = null;
      await container.read(myPatientsViewModelProvider.notifier).refresh();
      expect(container.read(myPatientsViewModelProvider).value!.rows, hasLength(1));
    });
  });

  group('PatientRecordViewModel', () {
    test('test_st04_record_has_details_alerts_diagnoses_plan_referrals_and_media', () async {
      final repository = FakePatientsRepository(
        files: {
          4: PatientFile(
            record: record(4, 'Omar', alerts: _alert),
            diagnoses: [
              diagnosis(1, plan: [planItem(1, PlanItemStatus.referred)]),
            ],
            referrals: [referral(1, ReferralStatus.inTreatment)],
            media: [media(1, MediaKind.xray)],
          ),
        },
      );
      final container = _container(repository);
      _listen(container, patientRecordViewModelProvider(4));

      final state = await container.read(patientRecordViewModelProvider(4).future);

      expect(state.file.record.patient.fullName, 'Omar');
      expect(state.alerts.single.details, 'Warfarin');
      expect(state.file.diagnoses!.single.planItems.single.status, PlanItemStatus.referred);
      _listen(container, treatmentNamesProvider);
      await container.read(lookupsProvider.future);
      expect(container.read(treatmentNamesProvider).of(5), 'Endodontic treatment');
      expect(repository.fileCalls, [4]);
    });

    test('the record does not wait for lookups; without them the plan shows numbers', () async {
      final repository = FakePatientsRepository(files: {4: PatientFile(record: record(4, 'Omar'))});
      final container = _container(repository, lookupsFail: true);
      _listen(container, patientRecordViewModelProvider(4));
      _listen(container, treatmentNamesProvider);

      final state = await container.read(patientRecordViewModelProvider(4).future);
      await Future<void>.delayed(Duration.zero);

      expect(state.file.record.patient.fullName, 'Omar');
      expect(container.read(treatmentNamesProvider).of(5), '#5');
    });

    test('a patient outside my scope is an error', () async {
      final repository = FakePatientsRepository()
        ..failWith = const ApiError(code: 'not_found', statusCode: 404);
      final container = _container(repository);
      _listen(container, patientRecordViewModelProvider(9));

      await expectLater(
        container.read(patientRecordViewModelProvider(9).future),
        throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
      );
    });
  });
}
