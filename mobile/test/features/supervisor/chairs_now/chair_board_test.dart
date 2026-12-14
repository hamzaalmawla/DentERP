import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/supervisor/chairs_now/model/chair_board.dart';

import 'chairs_now_fixtures.dart';

void main() {
  test('chairs come by number, each with its shown state', () {
    final board = ChairBoard(clinicNow());

    expect(board.chairs.map((c) => c.displayName), ['C1', 'C2', 'C3', 'C4']);
    expect(board.chairs.map(board.shownOf), [
      ChairShown.available,
      ChairShown.busy,
      ChairShown.outOfService,
      ChairShown.reserved,
    ]);
    expect(board.counts, {
      ChairShown.available: 1,
      ChairShown.busy: 1,
      ChairShown.outOfService: 1,
      ChairShown.reserved: 1,
    });
  });

  test('a closed clinic shows its chairs closed, except out of service', () {
    final board = ChairBoard(clinicNow(closed: true));

    expect(board.chairs.map(board.shownOf), [
      ChairShown.closed,
      ChairShown.closed,
      ChairShown.outOfService,
      ChairShown.closed,
    ]);
    expect(board.freeChairs, isEmpty);
  });

  test('test_us26_only_free_chairs_can_be_picked', () {
    final board = ChairBoard(clinicNow());

    expect(board.freeChairs.map((c) => c.id), [11, 14]);
    expect(board.seatBlock(11), SeatBlock.none);
    expect(board.seatBlock(14), SeatBlock.none); // reserved: nobody seated yet
    expect(board.seatBlock(12), SeatBlock.busy);
    expect(board.seatBlock(12).code, 'chair_busy');
    expect(board.seatBlock(13), SeatBlock.outOfService);
    expect(board.seatBlock(13).code, 'chair_out_of_service');
    expect(board.seatBlock(99), SeatBlock.notInClinic);
    expect(
      ChairBoard(clinicNow(closed: true)).seatBlock(11).code,
      'no_session_now',
    );
  });

  test('test_us26_one_to_three_students', () {
    expect(seatCountValid(const []), isFalse);
    expect(seatCountValid(const [1]), isTrue);
    expect(seatCountValid(const [1, 2, 3]), isTrue);
    expect(seatCountValid(const [1, 2, 3, 4]), isFalse);
    expect(seatCountValid(const [1, 1]), isFalse);
  });

  test('seatClinics keeps diagnosis and treatment clinics, by number', () {
    final clinics = seatClinics([
      clinic(id: 9, number: '10'),
      clinic(),
      clinic(id: 3, number: '1', type: 'lab'),
      clinic(id: 5, number: '1', type: 'diagnosis'),
    ]);

    expect(clinics.map((c) => c.id), [5, 4, 9]);
  });

  test('pickName falls back to the other language', () {
    expect(pickName('ar', 'ليلى', 'Layla'), 'ليلى');
    expect(pickName('en', 'ليلى', 'Layla'), 'Layla');
    expect(pickName('en', 'ليلى', ' '), 'ليلى');
  });
}
