import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/maintenance/chairs/model/maintenance_chairs.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'maintenance_chairs_fixtures.dart';

void main() {
  group('clinicOverviews', () {
    test('test_mt02_keeps_clinics_with_chairs_by_number', () {
      final clinics = clinicOverviews(defaultClinics(), defaultTickets());

      // The lab is left out; clinic 2 comes before clinic 10.
      expect(clinics.map((c) => c.clinic.number), ['2', '10']);
      expect(clinics.first.chairs.map((c) => c.number), [1, 2, 3]);
    });

    test('test_mt02_counts_chairs_in_and_out_of_service', () {
      final clinics = clinicOverviews(defaultClinics(), const []);

      expect(clinics.map((c) => (c.inService, c.outOfService)), [
        (2, 1),
        (1, 0),
      ]);
    });

    test('counts the chairs themselves when the API gives no counts', () {
      final clinics = clinicOverviews([
        clinic(inService: null, outOfService: null),
      ], const []);

      expect((clinics.single.inService, clinics.single.outOfService), (2, 1));
    });

    test('test_mt02_gives_each_clinic_its_open_tickets_oldest_first', () {
      final clinics = clinicOverviews(defaultClinics(), [
        ...defaultTickets(),
        ticket(id: 74, status: 'resolved', ageDays: 20),
      ]);

      expect(clinics.first.openTickets.map((t) => t.id), [70, 72, 73]);
      expect(clinics.first.oldestTicketDays, 8);
      expect(clinics.first.openTicketsOf(13), 2);
      expect(clinics.first.openTicketsOf(11), 0);
      expect(clinics.last.openTickets.map((t) => t.id), [71]);
    });

    test('a clinic with no open ticket has no oldest age', () {
      final clinics = clinicOverviews([clinic()], const []);

      expect(clinics.single.oldestTicketDays, isNull);
    });
  });

  test('test_mt02_ticketsByAge_groups_the_open_tickets', () {
    final ages = ticketsByAge([
      ...defaultTickets(),
      ticket(id: 74, status: 'resolved', ageDays: 20),
      ticket(id: 75, ageDays: 1),
      ticket(id: 76, ageDays: 6),
      ticket(id: 77, ageDays: 7),
    ]);

    expect(ages, {
      TicketAge.today: 1,
      TicketAge.days1To2: 2,
      TicketAge.days3To6: 2,
      TicketAge.week: 2,
    });
    expect(ticketsByAge(const []).values, everyElement(0));
  });

  group('chairReasonProblem', () {
    test('test_mt07_a_status_change_needs_a_reason', () {
      expect(chairReasonProblem(''), ChairReasonProblem.empty);
      expect(chairReasonProblem('   \n'), ChairReasonProblem.empty);
      expect(chairReasonProblem('صيانة دورية'), isNull);
    });

    test('a reason longer than the API takes is refused', () {
      expect(chairReasonProblem('a' * chairReasonMaxLength), isNull);
      expect(
        chairReasonProblem('a' * (chairReasonMaxLength + 1)),
        ChairReasonProblem.tooLong,
      );
    });
  });

  test('nextChairStatus swaps in and out of service', () {
    expect(nextChairStatus(ChairStatus.inService), ChairStatus.outOfService);
    expect(nextChairStatus(ChairStatus.outOfService), ChairStatus.inService);
  });

  group('ChairDetail', () {
    ChairDetail detail({
      String status = 'out_of_service',
      bool withNames = true,
    }) => ChairDetail(
      history: historyOf(status: status),
      categories: withNames ? chairLookups().faultCategories : const [],
      checklistItems: withNames ? chairLookups().checklistItems : const [],
    );

    test('test_mt08_lists_open_tickets_first_then_newest', () {
      expect(detail().tickets.map((t) => t.id), [70, 60]);
    });

    test('test_mt08_lists_rounds_newest_first', () {
      expect(detail().rounds.map((r) => r.roundId), [41, 40]);
      expect(
        failedChecks(detail().rounds.first).single.note,
        'تسرب تحت الكرسي',
      );
      expect(failedChecks(detail().rounds.last), isEmpty);
    });

    test('test_mt06_an_open_blocking_ticket_keeps_the_chair_out', () {
      final chair = detail();

      expect(chair.blockingTicket?.id, 70);
      expect(chair.canChangeStatus, isFalse);
      // A chair in service can always be taken out.
      expect(detail(status: 'in_service').canChangeStatus, isTrue);
    });

    test('a chair out of service with no blocking ticket can go back', () {
      final chair = ChairDetail(
        history: historyOf(
          tickets: [
            {...ticketJson(blocks: false), 'events': const <Object?>[]},
          ],
        ),
      );

      expect(chair.blockingTicket, isNull);
      expect(chair.canChangeStatus, isTrue);
    });

    test('names categories and checklist items from the lookups', () {
      expect(detail().categoryName(1), 'تسرب ماء');
      expect(detail().itemName(2), 'الإضاءة');
      expect(detail().itemName(null), isNull);
      expect(detail(withNames: false).categoryName(1), isNull);
    });

    test('withHistory keeps the names', () {
      final next = detail().withHistory(quietHistory());

      expect(next.status, ChairStatus.inService);
      expect(next.categoryName(1), 'تسرب ماء');
    });
  });
}
