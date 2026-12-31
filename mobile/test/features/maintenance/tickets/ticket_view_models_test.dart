import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets.dart';
import 'package:spu_dental/features/maintenance/tickets/model/ticket_photos.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/ticket_detail_view_model.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/ticket_list_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'maintenance_tickets_fixtures.dart';

const ref70 = (ticketId: 70, chairId: 13);

void main() {
  late FakeTicketsRepository repository;
  late FakeTicketPhotos photos;
  late ProviderContainer container;

  ProviderContainer make({String status = 'open', bool lookupsFail = false}) {
    repository = FakeTicketsRepository(status: status);
    photos = FakeTicketPhotos();
    container = ticketContainer(repository, photos, lookupsFail: lookupsFail);
    addTearDown(container.dispose);
    return container;
  }

  group('TicketListViewModel', () {
    Future<TicketListState> load() {
      container.listen(ticketListViewModelProvider, (_, _) {});
      return container.read(ticketListViewModelProvider.future);
    }

    test('test_us19_lists_unresolved_tickets_oldest_first', () async {
      make();
      final state = await load();

      expect(state.filter, TicketFilter.unresolved);
      expect(state.tickets.map((t) => t.id), [70, 71]);
      expect(state.names.category(1), 'تسرب ماء');
      expect(state.names.chairNumber(13), 3);
      expect(repository.listed, [TicketFilter.unresolved]);
    });

    test(
      'the resolved filter loads the resolved tickets and refresh keeps it',
      () async {
        make();
        await load();
        final viewModel = container.read(ticketListViewModelProvider.notifier);

        await viewModel.selectFilter(TicketFilter.resolved);
        var state = container.read(ticketListViewModelProvider).value!;
        expect(state.filter, TicketFilter.resolved);
        expect(state.tickets.map((t) => t.id), [61, 60]);

        await viewModel.refresh();
        state = container.read(ticketListViewModelProvider).value!;
        expect(state.filter, TicketFilter.resolved);
        expect(repository.listed, [
          TicketFilter.unresolved,
          TicketFilter.resolved,
          TicketFilter.resolved,
        ]);
      },
    );

    test(
      'the list shows without category names when the lookups fail',
      () async {
        make(lookupsFail: true);
        final state = await load();

        expect(state.tickets, hasLength(2));
        expect(state.names.category(1), isNull);
      },
    );

    test('a failure is shown with its ApiError', () async {
      make();
      repository.error = const ApiError(code: ApiError.networkError);
      repository.failing = 'tickets';
      container.listen(ticketListViewModelProvider, (_, _) {});
      await expectLater(
        container.read(ticketListViewModelProvider.future),
        throwsA(isA<ApiError>()),
      );
    });
  });

  group('TicketDetailViewModel', () {
    Future<TicketDetailState> load() {
      container.listen(ticketDetailViewModelProvider(ref70), (_, _) {});
      return container.read(ticketDetailViewModelProvider(ref70).future);
    }

    TicketDetailViewModel viewModel() =>
        container.read(ticketDetailViewModelProvider(ref70).notifier);

    TicketDetailState current() =>
        container.read(ticketDetailViewModelProvider(ref70)).value!;

    test('test_us19_opens_the_ticket_with_its_event_history', () async {
      make(status: 'external_repair');
      final state = await load();

      expect(state.detail.ticket.id, 70);
      expect(state.detail.status, TicketStatus.externalRepair);
      expect(state.detail.events.map((e) => e.toStatus), [
        TicketStatus.open,
        TicketStatus.inProgress,
        TicketStatus.externalRepair,
      ]);
      expect(state.names.category(1), 'تسرب ماء');
      expect(state.names.clinic(4)?.number, '2');
      expect(repository.histories, [13]);
    });

    test('a ticket missing from its chair history is not found', () async {
      make();
      container.listen(
        ticketDetailViewModelProvider((ticketId: 99, chairId: 13)),
        (_, _) {},
      );
      await expectLater(
        container.read(
          ticketDetailViewModelProvider((ticketId: 99, chairId: 13)).future,
        ),
        throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
      );
    });

    test('test_us19_start_moves_an_open_ticket_in_progress', () async {
      make();
      await load();

      final outcome = await viewModel().start();

      expect(outcome, isA<TicketActionDone>());
      expect(repository.started, [70]);
      expect(current().detail.status, TicketStatus.inProgress);
      expect(current().busy, isNull);
      expect(repository.histories, [13, 13]);
    });

    test('a photo that changes while the ticket loads again does not bring its old '
        'status back', () async {
      make(status: 'in_progress');
      final photo = photos.leftBehind(repairPhotosOwner(70));
      await load();

      final action = viewModel().markExternal('أرسلت للوكيل');
      while (!container.read(ticketDetailViewModelProvider(ref70)).isLoading) {
        await Future<void>.value();
      }
      photos.setState(photo, UploadState.uploaded, mediaId: 900);
      await action;

      expect(current().detail.status, TicketStatus.externalRepair);
      expect(current().repair.photos.single.mediaId, 900);
    });

    test('test_us19_actions_only_in_allowed_states', () async {
      make();
      await load();

      // Open: neither external nor resolve.
      expect(
        await viewModel().markExternal('أرسلت للوكيل'),
        isA<TicketActionNotAllowed>(),
      );
      viewModel().setRepairNote('تم التبديل');
      expect(await viewModel().resolve(), isA<TicketActionNotAllowed>());
      expect(repository.external, isEmpty);
      expect(repository.resolvedWith, isEmpty);

      // In progress: no second start.
      await viewModel().start();
      expect(await viewModel().start(), isA<TicketActionNotAllowed>());
      expect(repository.started, [70]);
    });

    test('a resolved ticket takes no action', () async {
      make(status: 'resolved');
      await load();

      expect(current().detail.actions, isEmpty);
      expect(await viewModel().start(), isA<TicketActionNotAllowed>());
      expect(
        await viewModel().markExternal('x'),
        isA<TicketActionNotAllowed>(),
      );
      expect(await viewModel().resolve(), isA<TicketActionNotAllowed>());
      expect(
        await viewModel().addPhoto(MediaSource.camera),
        RepairPhotoPick.full,
      );
    });

    test('test_us19_external_needs_a_note', () async {
      make(status: 'in_progress');
      await load();

      expect(
        await viewModel().markExternal('  '),
        isA<TicketNoteInvalid>().having(
          (o) => o.problem,
          'problem',
          TicketNoteProblem.empty,
        ),
      );
      expect(
        await viewModel().markExternal('x' * (ticketNoteMaxLength + 1)),
        isA<TicketNoteInvalid>().having(
          (o) => o.problem,
          'problem',
          TicketNoteProblem.tooLong,
        ),
      );
      expect(repository.external, isEmpty);

      final outcome = await viewModel().markExternal(' أرسلت للوكيل ');
      expect(outcome, isA<TicketActionDone>());
      expect(repository.external, [(70, 'أرسلت للوكيل')]);
      expect(current().detail.status, TicketStatus.externalRepair);
    });

    test('test_us19_resolve_needs_a_repair_note', () async {
      make(status: 'in_progress');
      await load();
      expect(current().shownProblems, isEmpty);

      final outcome = await viewModel().resolve();

      expect(
        outcome,
        isA<TicketRepairInvalid>().having((o) => o.problems, 'problems', {
          RepairProblem.noteEmpty,
        }),
      );
      expect(current().shownProblems, {RepairProblem.noteEmpty});
      expect(repository.resolvedWith, isEmpty);
    });

    test('test_us19_resolve_sends_the_repair_note_and_photos', () async {
      make(status: 'external_repair');
      await load();
      viewModel().setRepairNote(' تم تبديل الخرطوم ');

      expect(
        await viewModel().addPhoto(MediaSource.camera),
        RepairPhotoPick.added,
      );
      expect(
        await viewModel().addPhoto(MediaSource.gallery),
        RepairPhotoPick.added,
      );
      await pumpEventQueue();
      expect(current().repair.photos.map((p) => p.id), [1, 2]);
      expect(photos.picks.first.$2, repairPhotosOwner(70));
      expect(current().hasRestoredPhotos, isFalse);

      // Photos still uploading: nothing is sent.
      expect(
        await viewModel().resolve(),
        isA<TicketRepairInvalid>().having((o) => o.problems, 'problems', {
          RepairProblem.photoWaiting,
        }),
      );
      photos.setState(1, UploadState.failed);
      await pumpEventQueue();
      expect(current().shownProblems, {
        RepairProblem.photoWaiting,
        RepairProblem.photoFailed,
      });

      await viewModel().retryPhoto(1);
      photos.setState(1, UploadState.uploaded, mediaId: 900);
      photos.setState(2, UploadState.uploaded, mediaId: 901);
      await pumpEventQueue();

      final outcome = await viewModel().resolve();
      expect(outcome, isA<TicketActionDone>());
      expect(photos.retried, [1]);
      final (id, request) = repository.resolvedWith.single;
      expect(id, 70);
      expect(request.resolution, 'تم تبديل الخرطوم');
      expect(request.mediaIds, [900, 901]);
      expect(photos.released, {900, 901});
      expect(current().detail.status, TicketStatus.resolved);
      expect(current().detail.actions, isEmpty);
      expect(current().repair.note, isEmpty);
      expect(current().repair.photos, isEmpty);
    });

    test('the photos of a repair closed before it was sent are back on the same '
        'ticket', () async {
      make(status: 'in_progress');
      photos
        ..leftBehind(repairPhotosOwner(70))
        ..leftBehind(repairPhotosOwner(71));
      await load();
      expect(current().repair.photos.map((p) => p.id), [1]);
      expect(current().hasRestoredPhotos, isTrue);

      photos.setState(1, UploadState.uploaded, mediaId: 900);
      await pumpEventQueue();
      viewModel().setRepairNote('تم');
      expect(await viewModel().resolve(), isA<TicketActionDone>());
      await pumpEventQueue();
      expect(photos.released, {900});
      expect(current().repair.photos, isEmpty);
      expect(photos.itemsOf(repairPhotosOwner(71)), hasLength(1));
    });

    test('a removed photo is not sent', () async {
      make(status: 'in_progress');
      await load();
      viewModel().setRepairNote('تم');
      await viewModel().addPhoto(MediaSource.camera);
      await pumpEventQueue();
      photos.setState(1, UploadState.uploaded, mediaId: 900);
      await pumpEventQueue();

      await viewModel().removePhoto(1);
      await pumpEventQueue();

      expect(photos.removed, [1]);
      expect(current().repair.photos, isEmpty);
      await viewModel().resolve();
      expect(repository.resolvedWith.single.$2.mediaIds, isEmpty);
    });

    test(
      'photo pick outcomes: cancelled, camera denied, too large, full',
      () async {
        make(status: 'in_progress');
        await load();

        photos.next = false;
        expect(
          await viewModel().addPhoto(MediaSource.camera),
          RepairPhotoPick.cancelled,
        );
        photos.next = const CameraPermissionDeniedException();
        expect(
          await viewModel().addPhoto(MediaSource.camera),
          RepairPhotoPick.cameraDenied,
        );
        photos.next = const ImageCompressionException('/p/x.jpg');
        expect(
          await viewModel().addPhoto(MediaSource.gallery),
          RepairPhotoPick.tooLarge,
        );
        photos.next = true;
        for (var i = 0; i < maxRepairPhotos; i++) {
          await viewModel().addPhoto(MediaSource.gallery);
          await pumpEventQueue();
        }
        expect(
          await viewModel().addPhoto(MediaSource.gallery),
          RepairPhotoPick.full,
        );
      },
    );

    test('the repair note and photos stay across a reload', () async {
      make(status: 'in_progress');
      await load();
      viewModel().setRepairNote('تم');
      await viewModel().addPhoto(MediaSource.camera);
      await pumpEventQueue();

      await viewModel().refresh();
      await pumpEventQueue();
      photos.setState(1, UploadState.uploaded, mediaId: 900);
      await pumpEventQueue();

      expect(current().repair.note, 'تم');
      expect(current().repair.photos.single.mediaId, 900);
    });

    test('a second action while one runs is busy', () async {
      make();
      await load();
      repository.gate = Completer<void>();

      final first = viewModel().start();
      expect(current().busy, TicketAction.start);
      expect(await viewModel().start(), isA<TicketActionBusy>());

      repository.gate!.complete();
      expect(await first, isA<TicketActionDone>());
      expect(repository.started, [70]);
    });

    test('ticket_status reloads the ticket that moved meanwhile', () async {
      make();
      await load();
      repository.error = const ApiError(
        code: ticketStatusCode,
        statusCode: 409,
      );
      repository.failing = 'start';

      final outcome = await viewModel().start();

      expect(
        outcome,
        isA<TicketActionFailed>().having(
          (o) => o.error.code,
          'code',
          ticketStatusCode,
        ),
      );
      expect(current().busy, isNull);
      expect(repository.histories, [13, 13]);
    });

    test('another refusal keeps the ticket shown', () async {
      make();
      await load();
      repository.error = const ApiError(code: ApiError.networkError);
      repository.failing = 'start';

      final outcome = await viewModel().start();

      expect(outcome, isA<TicketActionFailed>());
      expect(current().detail.status, TicketStatus.open);
      expect(current().busy, isNull);
      expect(repository.histories, [13]);
    });

    test('an action reloads the ticket list', () async {
      make();
      container.listen(ticketListViewModelProvider, (_, _) {});
      await container.read(ticketListViewModelProvider.future);
      await load();

      await viewModel().start();
      await container.read(ticketListViewModelProvider.future);

      expect(repository.listed, [
        TicketFilter.unresolved,
        TicketFilter.unresolved,
      ]);
    });
  });
}
