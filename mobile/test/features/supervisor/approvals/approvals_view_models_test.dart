import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/approvals/model/approvals_queue.dart';
import 'package:spu_dental/features/supervisor/approvals/model/diagnosis_review.dart';
import 'package:spu_dental/features/supervisor/approvals/viewmodel/approvals_queue_view_model.dart';
import 'package:spu_dental/features/supervisor/approvals/viewmodel/diagnosis_review_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'approvals_fixtures.dart';

void main() {
  group('queue model', () {
    test('test_sv04_clinic_options_are_the_clinics_with_items_by_number', () {
      final queue = buildApprovalsQueue(
        items: [
          approval(clinicId: 9),
          approval(id: 2, clinicId: 4),
          approval(id: 3, type: 'step', clinicId: 9),
        ],
        clinics: [
          clinic(id: 9, number: '10', name: 'عيادة اللبية'),
          clinic(),
          clinic(id: 5, number: '3', name: 'عيادة بلا عمل'),
        ],
      );

      expect(queue.clinics.map((c) => (c.id, c.label, c.waiting)), [
        (4, '2 عيادة التشخيص', 1),
        (9, '10 عيادة اللبية', 2),
      ]);
    });

    test('test_sv04_filter_by_clinic_and_type_keeps_server_order', () {
      final queue = buildApprovalsQueue(
        items: [
          approval(clinicId: 9),
          approval(id: 2, clinicId: 4),
          approval(id: 3, type: 'step', clinicId: 9),
        ],
        clinics: [clinic()],
      );

      expect(queue.withClinic(9).visible.map((i) => i.id), [1, 3]);
      expect(
        queue
            .withClinic(9)
            .withType(ApprovalItemType.step)
            .visible
            .map((i) => i.id),
        [3],
      );
      expect(
        queue.withType(ApprovalItemType.diagnosis).visible.map((i) => i.id),
        [1, 2],
      );
    });

    test(
      'a clinic filter with nothing waiting any more falls back to all clinics',
      () {
        final queue = buildApprovalsQueue(
          items: [approval()],
          clinics: [clinic()],
          clinicId: 9,
        );

        expect(queue.clinicId, isNull);
      },
    );

    test('an unknown clinic is labelled by its id', () {
      final queue = buildApprovalsQueue(
        items: [approval(clinicId: 77)],
        clinics: const [],
      );

      expect(queue.clinics.single.label, '#77');
    });
  });

  group('review model', () {
    test('test_sv04_sections_are_named_from_the_lookups', () {
      final review = DiagnosisReview(
        diagnosis: aDiagnosis(),
        patient: aPatientRecord(),
        lookups: reviewLookups,
      );

      expect(review.history.map((r) => (r.question, r.answer, r.isAlert)), [
        ('حساسية دوائية', 'yes', true),
        ('سكري', 'no', false),
      ]);
      expect(review.softTissue.single.site, 'اللسان');
      expect(review.plan.single.treatment, 'معالجة لبية');
      expect(review.plan.single.department, 'المداواة اللبية');
      expect(review.canDecide, isTrue);
    });

    test('test_us13_only_a_submitted_diagnosis_can_be_decided', () {
      for (final status in ['draft', 'approved', 'returned']) {
        final review = DiagnosisReview(
          diagnosis: aDiagnosis(status: status),
          patient: aPatientRecord(),
          lookups: reviewLookups,
        );
        expect(review.canDecide, isFalse, reason: status);
      }
    });

    test('test_us13_a_blank_comment_is_not_a_comment', () {
      expect(isReturnCommentValid(''), isFalse);
      expect(isReturnCommentValid('  \n '), isFalse);
      expect(isReturnCommentValid('أكمل القصة الطبية'), isTrue);
    });
  });

  group('queue view model', () {
    test(
      'test_sv04_loads_queue_and_clinics_opening_on_the_given_type',
      () async {
        final repository = FakeApprovalsRepository();
        final container = approvalsContainer(repository);
        addTearDown(container.dispose);
        final provider = approvalsQueueViewModelProvider(ApprovalItemType.step);
        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);

        final queue = await container.read(provider.future);

        expect(queue.items, hasLength(2));
        expect(queue.type, ApprovalItemType.step);
        expect(queue.visible.map((i) => i.id), [2]);
      },
    );

    test('refresh keeps the filter the supervisor chose', () async {
      final repository = FakeApprovalsRepository();
      final container = approvalsContainer(repository);
      addTearDown(container.dispose);
      final provider = approvalsQueueViewModelProvider(null);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);

      container.read(provider.notifier)
        ..selectType(ApprovalItemType.diagnosis)
        ..selectClinic(4);
      await container.read(provider.notifier).refresh();

      final queue = container.read(provider).requireValue;
      expect(repository.queueLoads, 2);
      expect(queue.type, ApprovalItemType.diagnosis);
      expect(queue.clinicId, 4);
    });

    test('a failed load is the API error, for the view to retry', () async {
      final repository = FakeApprovalsRepository()
        ..error = const ApiError(code: ApiError.networkError);
      final container = approvalsContainer(repository);
      addTearDown(container.dispose);
      final provider = approvalsQueueViewModelProvider(null);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
    });
  });

  group('review view model', () {
    Future<
      (
        FakeApprovalsRepository,
        DiagnosisReviewViewModel,
        DiagnosisReviewState Function(),
      )
    >
    load({FakeApprovalsRepository? repository}) async {
      final repo = repository ?? FakeApprovalsRepository();
      final container = approvalsContainer(repo);
      addTearDown(container.dispose);
      final provider = diagnosisReviewViewModelProvider(1);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);
      return (
        repo,
        container.read(provider.notifier),
        () => container.read(provider).requireValue,
      );
    }

    test('test_sv04_review_loads_diagnosis_patient_and_lookups', () async {
      final (_, _, state) = await load();

      expect(state().review.diagnosis.id, 1);
      expect(state().review.patient.alerts.single.details, 'بنسلين');
      expect(state().review.lookups.version, 1);
    });

    test('test_us13_approve_locks_the_diagnosis', () async {
      final (repository, viewModel, state) = await load();

      final error = await viewModel.approve();

      expect(error, isNull);
      expect(repository.approved, [1]);
      expect(state().review.diagnosis.status, DiagnosisStatus.approved);
      expect(state().review.canDecide, isFalse);
    });

    test('test_us13_return_sends_the_trimmed_comment', () async {
      final (repository, viewModel, state) = await load();

      final error = await viewModel.returnToStudent('  أكمل القصة الطبية \n');

      expect(error, isNull);
      expect(repository.returned, [(1, 'أكمل القصة الطبية')]);
      expect(state().review.diagnosis.status, DiagnosisStatus.returned);
    });

    test(
      'test_us13_return_without_a_comment_is_blocked_before_the_server',
      () async {
        final (repository, viewModel, state) = await load();

        final error = await viewModel.returnToStudent('   ');

        expect(error?.code, 'comment_required');
        expect(repository.returned, isEmpty);
        expect(state().review.diagnosis.status, DiagnosisStatus.submitted);
      },
    );

    test(
      'test_us13_a_refused_decision_keeps_the_diagnosis_and_gives_the_error',
      () async {
        final (repository, viewModel, state) = await load();
        repository
          ..failing = 'approve'
          ..error = const ApiError(code: 'own_work');

        final error = await viewModel.approve();

        expect(error?.code, 'own_work');
        expect(state().review.diagnosis.status, DiagnosisStatus.submitted);
        expect(state().deciding, isFalse);
      },
    );

    test('a diagnosis no longer submitted is not decided again', () async {
      final (repository, viewModel, _) = await load(
        repository: FakeApprovalsRepository(
          diagnosis: aDiagnosis(status: 'approved'),
        ),
      );

      expect(await viewModel.approve(), isNull);
      expect(repository.approved, isEmpty);
    });

    test('a diagnosis outside my clinics is an error', () async {
      final repository = FakeApprovalsRepository()
        ..failing = 'diagnosis'
        ..error = const ApiError(code: 'not_found', statusCode: 404);
      final container = approvalsContainer(repository);
      addTearDown(container.dispose);
      final provider = diagnosisReviewViewModelProvider(1);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
    });
  });
}
