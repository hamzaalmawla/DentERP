import 'package:flutter_test/flutter_test.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import 'fake_bridge.dart';

void main() {
  late List<Map<String, Object?>> sent;
  late String? saved;
  late Set<String> savedImages;
  late bool connected;

  WaitList make({String? cached}) => WaitList(
    send: (message) {
      if (connected) sent.add(message);
      return connected;
    },
    save: (json, exportIds) {
      saved = json;
      savedImages = exportIds;
    },
  )..open('7', saved: cached);

  Map<String, Object?> snapshot(List<Map<String, Object?>> rows) => {
    'type': 'waitlist_snapshot',
    'entries': rows,
  };
  Map<String, Object?> update(Map<String, Object?> row) => {
    'type': 'waitlist_update',
    'entry': row,
  };
  List<String> ids(WaitList list) => [for (final e in list.entries) e.id];

  setUp(() {
    sent = [];
    saved = null;
    savedImages = {};
    connected = true;
  });

  test('is newest first, by the newest image of each row', () {
    final list = make()
      ..handle(
        snapshot([
          row('a', images: {'a1': '08:00'}),
          row('b', images: {'b1': '10:00'}),
          row('c', images: {'c1': '09:00'}),
        ]),
      );
    expect(ids(list), ['b', 'c', 'a']);

    // A second image for the oldest row brings it to the top.
    list.handle(
      update(row('a', rev: 2, images: {'a1': '08:00', 'a2': '11:00'})),
    );
    expect(ids(list), ['a', 'b', 'c']);
    expect(
      [for (final i in list.entries.first.images) i.exportId],
      ['a2', 'a1'],
    );
  });

  test('leaves out rows without images and rows of other clinics', () {
    final list = make()
      ..handle(
        snapshot([
          row('walk-in'),
          row('other', clinicNumber: '8', images: {'o1': '08:00'}),
          row('mine', images: {'m1': '08:00'}),
        ]),
      );
    expect(ids(list), ['mine']);
    expect(saved, isNot(contains('o1'))); // not kept on the phone either

    list.handle(
      update(row('mine', clinicNumber: '8', rev: 2, images: {'m1': '08:00'})),
    );
    expect(ids(list), isEmpty);
  });

  test('ignores an older copy that arrives late, also of a removed row', () {
    final images = {'a1': '08:00'};
    final list = make()
      ..handle(snapshot([row('a', name: 'New name', rev: 3, images: images)]))
      ..handle(update(row('a', name: 'Old name', rev: 2, images: images)));
    expect(list.entries.single.patientName, 'New name');

    list
      ..handle(update(row('a', status: 'removed', rev: 4, images: images)))
      ..handle(update(row('a', rev: 3, images: images)));
    expect(list.entries, isEmpty);
    expect(saved, isNot(contains('Patient A')));
    expect(savedImages, isEmpty);
  });

  test('the saved list is shown again, and a damaged one is ignored', () {
    make().handle(
      snapshot([
        row('a', images: {'a1': '08:00'}),
      ]),
    );
    expect(ids(make(cached: saved)), ['a']);
    expect(ids(make(cached: '{"entries": [')), isEmpty);
  });

  test('skips what it cannot read, and ids that could be a path', () {
    final list = make()
      ..handle({
        'type': 'waitlist_snapshot',
        'entries': [
          null,
          {'id': 5},
          row('a', images: {'../../a': '08:00', 'a1': '09:00'}),
        ],
      });
    expect(list.entries.single.images.single.exportId, 'a1');
  });

  group('removing a wrong image', () {
    late WaitList list;
    late List<BridgeErrorCode> errors;

    void remove() => list.remove(
      list.entries.single,
      onError: (error) => errors.add(error.code),
    );

    setUp(() {
      errors = [];
      list = make()
        ..handle(
          snapshot([
            row('a', rev: 3, images: {'a1': '08:00'}),
          ]),
        );
    });

    test('sends the row and its revision, and waits for the bridge', () {
      remove();
      expect(sent.single, {
        'type': 'waitlist_edit',
        'id': 'a',
        'rev': 3,
        'changes': {'status': 'removed'},
        'ref': isA<String>(),
      });
      expect(ids(list), ['a']);

      list.handle(update(row('a', status: 'removed', rev: 4)));
      expect(list.entries, isEmpty);
      list.connectionLost();
      expect(errors, isEmpty);
    });

    test('reports a row that changed first, and shows its new state', () {
      remove();
      list.handle({
        'type': 'error',
        'code': 'waitlist_conflict',
        'message': 'Patient A was changed',
        'ref': sent.single['ref'],
        'entry': row('a', name: 'Patient B', rev: 4, images: {'a1': '08:00'}),
      });
      expect(errors, [BridgeErrorCode.entryChanged]);
      expect(list.entries.single.patientName, 'Patient B');
    });

    test('reports a row that is gone, and any other refusal', () {
      remove();
      remove();
      for (final (index, code) in [
        'waitlist_unknown',
        'waitlist_invalid',
      ].indexed) {
        list.handle({'type': 'error', 'code': code, 'ref': sent[index]['ref']});
      }
      expect(errors, [BridgeErrorCode.entryGone, BridgeErrorCode.badResponse]);
    });

    test('reports no connection, at once or while waiting', () {
      remove();
      list.connectionLost();
      connected = false;
      remove();
      expect(errors, [
        BridgeErrorCode.unreachable,
        BridgeErrorCode.unreachable,
      ]);
    });
  });
}
