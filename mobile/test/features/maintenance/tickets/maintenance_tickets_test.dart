import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'maintenance_tickets_fixtures.dart';

UploadItem photo(int id, UploadState state, {int? mediaId}) => UploadItem(
  id: id,
  kind: UploadKind.photo,
  patientId: noPatientId,
  state: state,
  attempts: 0,
  mediaId: mediaId,
  localPath: '/app/uploads/$id.jpg',
);

void main() {
  group('allowedTicketActions', () {
    test('test_us19_actions_only_in_allowed_states', () {
      expect(allowedTicketActions(TicketStatus.open), {TicketAction.start});
      expect(allowedTicketActions(TicketStatus.inProgress), {
        TicketAction.external,
        TicketAction.resolve,
      });
      expect(allowedTicketActions(TicketStatus.externalRepair), {
        TicketAction.resolve,
      });
      expect(allowedTicketActions(TicketStatus.resolved), isEmpty);
      expect(allowedTicketActions(TicketStatus.unknown), isEmpty);
    });
  });

  group('ticketNoteProblem', () {
    test('test_us19_external_and_resolve_need_a_note', () {
      expect(ticketNoteProblem(''), TicketNoteProblem.empty);
      expect(ticketNoteProblem('   \n '), TicketNoteProblem.empty);
      expect(ticketNoteProblem('أرسلت للوكيل'), isNull);
      expect(
        ticketNoteProblem('x' * (ticketNoteMaxLength + 1)),
        TicketNoteProblem.tooLong,
      );
      expect(ticketNoteProblem('x' * ticketNoteMaxLength), isNull);
    });
  });

  group('RepairDraft', () {
    test('test_us19_resolve_needs_a_repair_note', () {
      expect(const RepairDraft().problems, {RepairProblem.noteEmpty});
      expect(RepairDraft(note: 'x' * (ticketNoteMaxLength + 1)).problems, {
        RepairProblem.noteTooLong,
      });
      expect(const RepairDraft(note: 'تم التبديل').problems, isEmpty);
    });

    test('photos must reach the server before the repair is sent', () {
      final draft = RepairDraft(
        note: 'تم التبديل',
        photos: [photo(1, UploadState.pending), photo(2, UploadState.failed)],
      );
      expect(draft.problems, {
        RepairProblem.photoWaiting,
        RepairProblem.photoFailed,
      });
    });

    test('the request carries the trimmed note and the uploaded media ids', () {
      final draft = RepairDraft(
        note: '  تم تبديل الخرطوم ',
        photos: [
          photo(1, UploadState.uploaded, mediaId: 900),
          photo(2, UploadState.uploaded, mediaId: 901),
        ],
      );
      final request = draft.toRequest();
      expect(request.resolution, 'تم تبديل الخرطوم');
      expect(request.mediaIds, [900, 901]);
      expect(request.toJson(), {
        'resolution': 'تم تبديل الخرطوم',
        'media_ids': [900, 901],
      });
    });

    test('takes up to maxRepairPhotos photos', () {
      final full = RepairDraft(
        photos: [
          for (var i = 1; i <= maxRepairPhotos; i++)
            photo(i, UploadState.uploaded, mediaId: i),
        ],
      );
      expect(full.canAddPhoto, isFalse);
      expect(const RepairDraft().canAddPhoto, isTrue);
    });
  });

  group('sortTickets', () {
    test('test_us19_unresolved_tickets_oldest_first', () {
      final sorted = sortTickets([
        ...unresolvedTickets(),
        ...resolvedTickets(),
      ], TicketFilter.unresolved);
      expect(sorted.map((t) => t.id), [70, 71]);
    });

    test('resolved tickets most recently resolved first', () {
      final sorted = sortTickets([
        ...unresolvedTickets(),
        ...resolvedTickets(),
      ], TicketFilter.resolved);
      expect(sorted.map((t) => t.id), [61, 60]);
    });
  });

  group('TicketNames', () {
    test('names the category, the clinic and the chair', () {
      final names = TicketNames(
        clinics: defaultClinics(),
        categories: ticketLookups().faultCategories,
      );
      expect(names.category(1), 'تسرب ماء');
      expect(names.category(99), isNull);
      expect(names.clinic(9)?.number, '10');
      expect(names.chairNumber(13), 3);
      expect(names.chairNumber(21), 1);
      expect(names.chairNumber(99), isNull);
    });
  });

  group('TicketDetail', () {
    test('test_us19_event_history_oldest_first', () {
      final history = historyWith(status: 'external_repair');
      final found = ticketIn(history, 70)!;
      final detail = TicketDetail(found);

      expect(detail.events.map((e) => e.toStatus), [
        TicketStatus.open,
        TicketStatus.inProgress,
        TicketStatus.externalRepair,
      ]);
      expect(detail.events.last.note, 'أرسلت المضخة إلى الوكيل');
      expect(detail.actions, {TicketAction.resolve});
      expect(detail.allows(TicketAction.start), isFalse);
      expect(ticketIn(history, 99), isNull);
    });
  });
}
