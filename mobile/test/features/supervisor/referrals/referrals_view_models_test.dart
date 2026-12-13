import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referral_draft.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referrals.dart';
import 'package:spu_dental/features/supervisor/referrals/viewmodel/create_referral_view_model.dart';
import 'package:spu_dental/features/supervisor/referrals/viewmodel/referral_candidates_view_model.dart';
import 'package:spu_dental/features/supervisor/referrals/viewmodel/referral_list_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'referrals_fixtures.dart';

void main() {
  group('referral list model', () {
    test('test_us15_actions_follow_the_direction_and_status', () {
      final inbox = buildReferralList(
        direction: ReferralDirection.incoming,
        referrals: [
          referral(),
          referral(id: 2, status: 'accepted'),
          referral(id: 3, status: 'assigned'),
        ],
        clinics: fixtureClinics(),
      );
      final sent = buildReferralList(
        direction: ReferralDirection.outgoing,
        referrals: [
          referral(),
          referral(id: 2, status: 'accepted'),
        ],
        clinics: fixtureClinics(),
      );

      expect(inbox.referrals.map(inbox.canAccept), [true, false, false]);
      expect(inbox.referrals.map(inbox.canReject), [true, false, false]);
      expect(inbox.referrals.map(inbox.canAssign), [false, true, false]);
      expect(sent.referrals.map(sent.canAccept), [false, false]);
      expect(sent.referrals.map(sent.canReject), [false, false]);
      expect(sent.referrals.map(sent.canAssign), [false, false]);
    });

    test('clinic labels come from the clinics list, else the id', () {
      final list = buildReferralList(
        direction: ReferralDirection.incoming,
        referrals: [referral(fromClinicId: 99)],
        clinics: fixtureClinics(),
      );

      expect(list.clinicLabel(12), '5 عيادة المداواة');
      expect(list.clinicLabel(99), isNull);
    });

    test('open referrals are sent, accepted, assigned and in treatment', () {
      expect(
        [
          for (final status in ReferralStatus.values)
            if (isOpenReferral(status)) status,
        ],
        [
          ReferralStatus.sent,
          ReferralStatus.accepted,
          ReferralStatus.assigned,
          ReferralStatus.inTreatment,
        ],
      );
    });

    test('a reject reason must not be blank', () {
      expect(isRejectReasonValid(''), isFalse);
      expect(isRejectReasonValid('   \n'), isFalse);
      expect(isRejectReasonValid('لا مقاعد'), isTrue);
    });
  });

  group('referral list view model', () {
    Future<(ProviderContainer, ReferralListViewModel)> load(
      FakeReferralsRepository repository,
      ReferralDirection direction,
    ) async {
      final container = referralsContainer(repository);
      addTearDown(container.dispose);
      final provider = referralListViewModelProvider(direction);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);
      return (container, container.read(provider.notifier));
    }

    test('test_us15_inbox_lists_referrals_to_my_clinics_with_age', () async {
      final repository = FakeReferralsRepository();
      final (container, _) = await load(repository, ReferralDirection.incoming);

      final list = container
          .read(referralListViewModelProvider(ReferralDirection.incoming))
          .requireValue;
      expect(list.referrals.map((r) => (r.id, r.status, r.ageDays)), [
        (1, ReferralStatus.sent, 2),
        (2, ReferralStatus.accepted, 5),
      ]);
      expect(repository.lists, [(ReferralDirection.incoming, null)]);
    });

    test('test_us14_sent_list_reads_direction_out', () async {
      final repository = FakeReferralsRepository();
      final (container, _) = await load(repository, ReferralDirection.outgoing);

      final list = container
          .read(referralListViewModelProvider(ReferralDirection.outgoing))
          .requireValue;
      expect(list.referrals.map((r) => r.id), [3, 4]);
      expect(repository.lists, [(ReferralDirection.outgoing, null)]);
    });

    test('the status filter asks the server and is kept on refresh', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(
        repository,
        ReferralDirection.incoming,
      );

      await viewModel.selectStatus(ReferralStatus.accepted);
      await viewModel.refresh();

      final list = container
          .read(referralListViewModelProvider(ReferralDirection.incoming))
          .requireValue;
      expect(list.status, ReferralStatus.accepted);
      expect(list.referrals.map((r) => r.id), [2]);
      expect(repository.lists.skip(1), [
        (ReferralDirection.incoming, ReferralStatus.accepted),
        (ReferralDirection.incoming, ReferralStatus.accepted),
      ]);
    });

    test('test_us15_accept_sends_one_request_and_reloads', () async {
      final repository = FakeReferralsRepository()..gate = Completer<void>();
      final (container, viewModel) = await load(
        repository,
        ReferralDirection.incoming,
      );

      final first = viewModel.accept(1);
      final second = await viewModel.accept(1);
      expect(
        container
            .read(referralListViewModelProvider(ReferralDirection.incoming))
            .requireValue
            .busyId,
        1,
      );
      repository.gate!.complete();

      expect(await first, isNull);
      expect(second, isNull);
      expect(repository.accepted, [1]);
      expect(repository.lists, hasLength(2));
      final list = container
          .read(referralListViewModelProvider(ReferralDirection.incoming))
          .requireValue;
      expect(list.referrals.first.status, ReferralStatus.accepted);
      expect(list.busyId, isNull);
    });

    test('test_us15_reject_needs_a_reason', () async {
      final repository = FakeReferralsRepository();
      final (_, viewModel) = await load(repository, ReferralDirection.incoming);

      final error = await viewModel.reject(1, '   ');

      expect(error?.code, reasonRequired);
      expect(repository.rejected, isEmpty);
    });

    test('test_us15_reject_sends_the_trimmed_reason_and_reloads', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(
        repository,
        ReferralDirection.incoming,
      );

      final error = await viewModel.reject(1, '  لا مقاعد هذا الفصل ');

      expect(error, isNull);
      expect(repository.rejected, [(1, 'لا مقاعد هذا الفصل')]);
      expect(repository.lists, hasLength(2));
      expect(
        container
            .read(referralListViewModelProvider(ReferralDirection.incoming))
            .requireValue
            .referrals
            .first
            .status,
        ReferralStatus.rejected,
      );
    });

    test('actions the list does not allow send nothing', () async {
      final repository = FakeReferralsRepository();
      final (_, inbox) = await load(repository, ReferralDirection.incoming);
      final (_, sent) = await load(repository, ReferralDirection.outgoing);

      expect(await inbox.accept(2), isNull);
      expect(await inbox.reject(2, 'سبب'), isNull);
      expect(await sent.accept(3), isNull);
      expect(repository.accepted, isEmpty);
      expect(repository.rejected, isEmpty);
    });

    test('a referral moved meanwhile shows the error and reloads', () async {
      final repository = FakeReferralsRepository();
      final (_, viewModel) = await load(repository, ReferralDirection.incoming);
      repository
        ..error = const ApiError(code: referralStatusCode, statusCode: 409)
        ..failing = 'accept';

      final error = await viewModel.accept(1);

      expect(error?.code, referralStatusCode);
      expect(repository.lists, hasLength(2));
    });

    test('another failure keeps the list and frees the buttons', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(
        repository,
        ReferralDirection.incoming,
      );
      repository
        ..error = const ApiError(code: ApiError.networkError)
        ..failing = 'reject';

      final error = await viewModel.reject(1, 'سبب');

      expect(error?.code, ApiError.networkError);
      expect(repository.lists, hasLength(1));
      expect(
        container
            .read(referralListViewModelProvider(ReferralDirection.incoming))
            .requireValue
            .busyId,
        isNull,
      );
    });

    test('a failed load is an error state with the API error', () async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: ApiError.timeout)
        ..failing = 'list';
      final container = referralsContainer(repository);
      addTearDown(container.dispose);
      final provider = referralListViewModelProvider(
        ReferralDirection.incoming,
      );
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(provider.future),
        throwsA(isA<ApiError>()),
      );
      expect(container.read(provider).error, isA<ApiError>());
    });
  });

  group('referral draft', () {
    ReferralDraft draft({String status = 'approved'}) => buildReferralDraft(
      diagnosis: aDiagnosis(status: status),
      lookups: referralsLookups,
      clinics: fixtureClinics(),
      sent: FakeReferralsRepository().outgoing,
    );

    test('test_us14_items_already_in_an_open_referral_cannot_be_selected', () {
      final d = draft();

      expect(
        {for (final c in d.choices) c.item.id: c.block},
        {
          5: null,
          6: PlanItemBlock.inOpenReferral,
          7: null,
          8: PlanItemBlock.notPlanned,
          9: PlanItemBlock.inOpenReferral,
        },
      );
      final toggled = d.toggle(6).toggle(9).toggle(8);
      expect(toggled.selectedIds, isEmpty);
    });

    test('a rejected referral frees its items again', () {
      final d = buildReferralDraft(
        diagnosis: aDiagnosis(),
        lookups: referralsLookups,
        clinics: fixtureClinics(),
        sent: [
          referral(id: 4, planItemIds: [9], status: 'rejected'),
          referral(id: 5, diagnosisId: 2, planItemIds: [5]),
        ],
      );

      expect(d.choices.firstWhere((c) => c.item.id == 9).block, isNull);
      expect(d.choices.firstWhere((c) => c.item.id == 5).block, isNull);
    });

    test('choices are named from the lookups', () {
      final choice = draft().choices.first;

      expect(choice.treatment, 'معالجة لبية');
      expect(choice.department, 'المداواة اللبية');
    });

    test(
      'test_us14_target_clinics_are_treatment_clinics_of_the_items_department',
      () {
        final d = draft();
        expect(d.clinicOptions, isEmpty);

        final endo = d.toggle(5);
        expect(endo.clinicOptions.map((c) => c.id), [12, 13]);

        final prostho = d.toggle(7);
        expect(prostho.clinicOptions.map((c) => c.id), [14]);
      },
    );

    test('once an item is chosen, items of another department wait', () {
      final d = draft().toggle(5);

      expect(
        d.choices.firstWhere((c) => c.item.id == 7).block,
        PlanItemBlock.otherDepartment,
      );
      expect(d.toggle(7).selectedIds, {5});
      expect(
        d.toggle(5).choices.firstWhere((c) => c.item.id == 7).block,
        isNull,
      );
    });

    test('dropping the last item clears a clinic of its department', () {
      final d = draft().toggle(5).withClinic(12);
      expect(d.clinicId, 12);

      expect(d.toggle(5).clinicId, isNull);
      expect(d.withClinic(14).clinicId, isNull);
    });

    test('only an approved diagnosis can be referred', () {
      expect(draft().isApproved, isTrue);
      final submitted = draft(status: 'submitted');
      expect(submitted.isApproved, isFalse);
      expect(submitted.toggle(5).withClinic(12).canSubmit, isFalse);
    });

    test('the request carries the items, clinic, procedure and note', () {
      final d = draft()
          .toggle(5)
          .withClinic(12)
          .withProcedure('  معالجة لبية ')
          .withNote(' ألم ليلي ');

      expect(d.canSubmit, isTrue);
      expect(d.toRequest().toJson(), {
        'diagnosis_id': 1,
        'plan_item_ids': [5],
        'to_clinic_id': 12,
        'procedure': 'معالجة لبية',
        'note': 'ألم ليلي',
      });
    });
  });

  group('create referral view model', () {
    Future<(ProviderContainer, CreateReferralViewModel)> load(
      FakeReferralsRepository repository,
    ) async {
      final container = referralsContainer(repository);
      addTearDown(container.dispose);
      final provider = createReferralViewModelProvider(1);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);
      return (container, container.read(provider.notifier));
    }

    ReferralDraft read(ProviderContainer container) =>
        container.read(createReferralViewModelProvider(1)).requireValue;

    test('loads the diagnosis, treatment clinics and the sent list', () async {
      final repository = FakeReferralsRepository();
      final (container, _) = await load(repository);

      expect(read(container).diagnosis.id, 1);
      expect(repository.clinicTypes, [ClinicType.treatment]);
      expect(repository.lists, [(ReferralDirection.outgoing, null)]);
    });

    test('test_us14_blocked_items_cannot_be_selected', () async {
      final (container, viewModel) = await load(FakeReferralsRepository());

      viewModel
        ..toggle(6)
        ..toggle(9)
        ..toggle(5);

      expect(read(container).selectedIds, {5});
    });

    test('test_us14_create_refers_the_items_once', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(repository);
      viewModel
        ..toggle(5)
        ..selectClinic(12)
        ..setProcedure('معالجة لبية')
        ..setNote('ألم ليلي');

      final error = await viewModel.submit();

      expect(error, isNull);
      expect(repository.created, [
        {
          'diagnosis_id': 1,
          'plan_item_ids': [5],
          'to_clinic_id': 12,
          'procedure': 'معالجة لبية',
          'note': 'ألم ليلي',
        },
      ]);
      expect(read(container).created?.id, 40);
      expect(await viewModel.submit(), isNull);
      expect(repository.created, hasLength(1));
    });

    test('without items, a clinic or approval nothing is sent', () async {
      final repository = FakeReferralsRepository();
      final (_, viewModel) = await load(repository);

      expect((await viewModel.submit())?.code, planItemsRequired);
      viewModel.toggle(5);
      expect((await viewModel.submit())?.code, clinicRequired);
      expect(repository.created, isEmpty);

      final unapproved = FakeReferralsRepository(
        diagnosis: aDiagnosis(status: 'submitted'),
      );
      final (_, other) = await load(unapproved);
      other
        ..toggle(5)
        ..selectClinic(12);
      expect((await other.submit())?.code, diagnosisNotApproved);
      expect(unapproved.created, isEmpty);
    });

    test(
      'an item referred meanwhile reloads the plan and keeps the note',
      () async {
        final repository = FakeReferralsRepository();
        final (container, viewModel) = await load(repository);
        viewModel
          ..toggle(5)
          ..selectClinic(12)
          ..setNote('ألم ليلي');
        repository
          ..error = const ApiError(
            code: planItemInOpenReferral,
            statusCode: 409,
          )
          ..failing = 'create'
          ..outgoing = [
            ...repository.outgoing,
            referral(id: 41, planItemIds: [5]),
          ];

        final error = await viewModel.submit();

        expect(error?.code, planItemInOpenReferral);
        final draft = read(container);
        expect(draft.selectedIds, isEmpty);
        expect(draft.note, 'ألم ليلي');
        expect(
          draft.choices.firstWhere((c) => c.item.id == 5).block,
          PlanItemBlock.inOpenReferral,
        );
      },
    );

    test('another failure keeps the draft as it was', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(repository);
      viewModel
        ..toggle(5)
        ..selectClinic(12);
      repository
        ..error = const ApiError(code: ApiError.networkError)
        ..failing = 'create';

      final error = await viewModel.submit();

      expect(error?.code, ApiError.networkError);
      expect(read(container).selectedIds, {5});
      expect(read(container).submitting, isFalse);
    });
  });

  group('referral candidates view model', () {
    Future<(ProviderContainer, ReferralCandidatesViewModel)> load(
      FakeReferralsRepository repository,
    ) async {
      final container = referralsContainer(repository);
      addTearDown(container.dispose);
      final provider = referralCandidatesViewModelProvider(2);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);
      return (container, container.read(provider.notifier));
    }

    test(
      'test_us15_only_eligible_students_listed_with_their_progress',
      () async {
        final repository = FakeReferralsRepository();
        final (container, _) = await load(repository);

        final state = container
            .read(referralCandidatesViewModelProvider(2))
            .requireValue;
        expect(
          state.candidates.map(
            (c) => (c.studentId, c.completedCount, c.requiredCount),
          ),
          [(7, 1, 4), (8, 3, 4)],
        );
        expect(repository.candidateLoads, [2]);
      },
    );

    test('test_us15_assign_gives_the_referral_to_the_student', () async {
      final repository = FakeReferralsRepository();
      final (container, viewModel) = await load(repository);

      final error = await viewModel.assign(8);

      expect(error, isNull);
      expect(repository.assigned, [(2, 8)]);
      final state = container
          .read(referralCandidatesViewModelProvider(2))
          .requireValue;
      expect(state.assigned?.caseId, 90);
      expect(await viewModel.assign(7), isNull);
      expect(repository.assigned, hasLength(1));
    });

    test('test_us15_a_student_not_listed_cannot_be_assigned', () async {
      final repository = FakeReferralsRepository();
      final (_, viewModel) = await load(repository);

      final error = await viewModel.assign(99);

      expect(error?.code, studentNotEligible);
      expect(repository.assigned, isEmpty);
    });

    test('a refused assignment frees the list again', () async {
      final repository = FakeReferralsRepository()
        ..error = const ApiError(code: studentNotEligible, statusCode: 400)
        ..failing = 'assign';
      final (container, viewModel) = await load(repository);

      final error = await viewModel.assign(7);

      expect(error?.code, studentNotEligible);
      final state = container
          .read(referralCandidatesViewModelProvider(2))
          .requireValue;
      expect(state.assigningId, isNull);
      expect(state.assigned, isNull);
    });
  });
}
