import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/step_review/model/step_review.dart';
import 'package:spu_dental/features/supervisor/step_review/viewmodel/step_review_view_model.dart';
import 'package:spu_dental/shared/grading/grading.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import 'step_review_fixtures.dart';

void main() {
  StepReview reviewOf(CaseDetail detail, {int stepId = 21}) => StepReview(
    detail: detail,
    stepId: stepId,
    patient: aPatientRecord(),
    lookups: stepLookups(),
  );

  group('model', () {
    test(
      'test_sv07_the_step_and_its_scheme_come_from_the_case_and_lookups',
      () {
        final review = reviewOf(aCase(step: stepJson(schemeId: 2)));

        expect(review.step?.order, 2);
        expect(review.scheme, codeScheme);
        expect(review.caseTypeName, 'معالجة لبية');
        expect(review.canDecide, isTrue);
      },
    );

    test('test_us07_approve_needs_a_grade_that_fits_the_scheme', () {
      final review = reviewOf(aCase());

      expect(review.canApproveWith(null), isFalse);
      expect(review.canApproveWith(const Grade.numeric('11')), isFalse);
      expect(review.canApproveWith(const Grade.numeric('10')), isTrue);
    });

    test('a step without a scheme is approved without a grade', () {
      final review = reviewOf(aCase(step: stepJson(schemeId: null)));

      expect(review.needsGrade, isFalse);
      expect(review.canApproveWith(null), isTrue);
      expect(approveRequest(null).toJson(), {'grade_code': '', 'comment': ''});
    });

    test('a scheme missing from the lookups blocks the approval', () {
      final review = reviewOf(aCase(step: stepJson(schemeId: 99)));

      expect(review.schemeMissing, isTrue);
      expect(review.canApproveWith(const Grade.numeric('5')), isFalse);
      expect(review.canDecide, isTrue);
    });

    test('the approve body carries a number or a code', () {
      expect(approveRequest(const Grade.numeric('7.5')).gradeValue, '7.5');
      expect(approveRequest(Grade.pass).gradeCode, 'pass');
      expect(approveRequest(Grade.pass).gradeValue, isNull);
    });

    test('test_us16_complete_only_when_every_step_is_approved', () {
      expect(reviewOf(aCase()).canComplete, isFalse);
      expect(
        reviewOf(aCase(step: stepJson(status: 'approved'))).canComplete,
        isTrue,
      );
      expect(
        reviewOf(
          aCase(
            step: stepJson(status: 'approved'),
            caseStatus: 'completed',
          ),
        ).canComplete,
        isFalse,
      );
    });

    test('only a submitted step of an open case can be decided', () {
      expect(
        reviewOf(aCase(step: stepJson(status: 'returned'))).canDecide,
        isFalse,
      );
      expect(reviewOf(aCase(caseStatus: 'cancelled')).canDecide, isFalse);
      expect(reviewOf(aCase(), stepId: 404).step, isNull);
      expect(reviewOf(aCase(), stepId: 404).canDecide, isFalse);
    });

    test('the grade already given is read back from the step', () {
      final approved = reviewOf(aCase(), stepId: 20);
      final coded = reviewOf(
        aCase(
          step: stepJson(status: 'approved', schemeId: 3, gradeCode: 'pass'),
        ),
      );

      expect(approved.givenGrade, const Grade.numeric('8.00'));
      expect(coded.givenGrade, Grade.pass);
      expect(reviewOf(aCase()).givenGrade, isNull);
    });

    test('a blank return comment is not valid', () {
      expect(isReturnCommentValid('  '), isFalse);
      expect(isReturnCommentValid('أعد التصوير'), isTrue);
    });
  });

  group('view model', () {
    const args = (caseId: 9, stepId: 21);

    test('test_sv07_loads_the_case_patient_and_lookups', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);

      final state = await container.read(
        stepReviewViewModelProvider(args).future,
      );

      expect(state.review.step?.id, 21);
      expect(state.review.patient.alerts, isNotEmpty);
      expect(state.review.scheme, numericScheme);
      expect(state.grade, isNull);
      expect(state.canApprove, isFalse);
    });

    test('test_us07_approve_sends_the_grade_and_locks_the_step', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);
      final viewModel = container.read(provider.notifier)
        ..setGrade(const Grade.numeric('9'));

      expect(container.read(provider).value!.canApprove, isTrue);
      final error = await viewModel.approve();

      expect(error, isNull);
      expect(repository.approved.single.$1, 21);
      expect(repository.approved.single.$2.gradeValue, '9');
      final state = container.read(provider).value!;
      expect(state.review.step?.status, StepStatus.approved);
      expect(state.review.canDecide, isFalse);
      expect(state.busy, isFalse);
    });

    test('approve without a fitting grade sends nothing', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);
      final viewModel = container.read(provider.notifier);

      expect(await viewModel.approve(), isNull);
      viewModel.setGrade(null);
      expect(await viewModel.approve(), isNull);

      expect(repository.approved, isEmpty);
    });

    test('test_us16_approving_the_last_step_makes_the_case_ready', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);
      final viewModel = container.read(provider.notifier)
        ..setGrade(const Grade.numeric('10'));

      await viewModel.approve();

      expect(container.read(provider).value!.review.canComplete, isTrue);
    });

    test(
      'approving a step before the last does not make the case ready',
      () async {
        final repository = FakeStepReviewRepository(
          detail: aCase(
            first: stepJson(id: 20, order: 1),
            step: stepJson(status: 'pending', media: const []),
          ),
        );
        final container = stepReviewContainer(repository);
        addTearDown(container.dispose);
        final provider = stepReviewViewModelProvider((caseId: 9, stepId: 20));
        await container.read(provider.future);
        final viewModel = container.read(provider.notifier)
          ..setGrade(const Grade.numeric('6'));

        await viewModel.approve();

        final review = container.read(provider).value!.review;
        expect(review.step?.status, StepStatus.approved);
        expect(review.canComplete, isFalse);
      },
    );

    test('test_us07_return_without_a_comment_is_refused_locally', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);

      final error = await container
          .read(provider.notifier)
          .returnToStudent('   ');

      expect(error?.code, commentRequired);
      expect(repository.returned, isEmpty);
    });

    test('test_us07_return_with_a_comment_sends_it_trimmed', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);

      final error = await container
          .read(provider.notifier)
          .returnToStudent('  الصورة غير واضحة ');

      expect(error, isNull);
      expect(repository.returned, [(21, 'الصورة غير واضحة')]);
      expect(
        container.read(provider).value!.review.step?.status,
        StepStatus.returned,
      );
    });

    test('a refused approve gives the API error and keeps the grade', () async {
      final repository = FakeStepReviewRepository()
        ..failing = 'approve'
        ..error = const ApiError(code: 'own_work', statusCode: 403);
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);
      final viewModel = container.read(provider.notifier)
        ..setGrade(const Grade.numeric('9'));

      final error = await viewModel.approve();

      expect(error?.code, 'own_work');
      final state = container.read(provider).value!;
      expect(state.grade, const Grade.numeric('9'));
      expect(state.busy, isFalse);
      expect(state.review.canDecide, isTrue);
    });

    test('test_us16_complete_closes_the_case', () async {
      final repository = FakeStepReviewRepository(
        detail: aCase(
          step: stepJson(status: 'approved', gradeValue: '9'),
        ),
      );
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);

      final error = await container.read(provider.notifier).complete();

      expect(error, isNull);
      expect(repository.completed, [9]);
      final review = container.read(provider).value!.review;
      expect(review.caseRecord.status, CaseStatus.completed);
      expect(review.canComplete, isFalse);
    });

    test('complete is not sent while a step waits', () async {
      final repository = FakeStepReviewRepository();
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);

      expect(await container.read(provider.notifier).complete(), isNull);
      expect(repository.completed, isEmpty);
    });

    test('a refused complete gives the API error', () async {
      final repository =
          FakeStepReviewRepository(
              detail: aCase(
                step: stepJson(status: 'approved', gradeValue: '9'),
              ),
            )
            ..failing = 'complete'
            ..error = const ApiError(
              code: 'steps_not_approved',
              statusCode: 409,
            );
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      await container.read(provider.future);

      final error = await container.read(provider.notifier).complete();

      expect(error?.code, 'steps_not_approved');
      expect(container.read(provider).value!.review.canComplete, isTrue);
    });

    test('a missing scheme is fetched again with the lookups', () async {
      final repository = FakeStepReviewRepository(
        detail: aCase(step: stepJson(schemeId: 3)),
      );
      final lookups = FakeLookupsRepository(
        stepLookups(schemes: const [numericScheme]),
        refreshed: stepLookups(),
      );
      final container = stepReviewContainer(repository, lookups: lookups);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      expect(
        (await container.read(provider.future)).review.schemeMissing,
        isTrue,
      );

      await container.read(provider.notifier).refreshLookups();
      final state = await container.read(provider.future);

      expect(lookups.refreshes, 1);
      expect(state.review.scheme, passFailScheme);
    });

    test('a load failure is the API error, and retry loads again', () async {
      final repository = FakeStepReviewRepository()
        ..failing = 'case'
        ..error = const ApiError(code: 'not_found', statusCode: 404);
      final container = stepReviewContainer(repository);
      addTearDown(container.dispose);
      final provider = stepReviewViewModelProvider(args);
      final listener = container.listen(provider, (_, _) {});
      addTearDown(listener.close);

      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
      repository.error = null;
      container.read(provider.notifier).retry();

      expect((await container.read(provider.future)).review.step?.id, 21);
      expect(repository.caseLoads, 2);
    });
  });
}
