import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';

class _FakeConnectivitySource implements ConnectivitySource {
  final _controller = StreamController<ConnectivityStatus>();

  void emit(ConnectivityStatus status) => _controller.add(status);

  Future<void> close() => _controller.close();

  @override
  Stream<ConnectivityStatus> watch() => _controller.stream;
}

void main() {
  test('the status stream emits offline then online from the source', () async {
    final source = _FakeConnectivitySource();
    addTearDown(source.close);
    final container = ProviderContainer(
      overrides: [connectivitySourceProvider.overrideWithValue(source)],
    );
    addTearDown(container.dispose);

    final seen = <ConnectivityStatus>[];
    final sub = container.listen(
      connectivityStatusProvider,
      (_, next) => next.whenData(seen.add),
    );
    addTearDown(sub.close);

    source
      ..emit(ConnectivityStatus.offline)
      ..emit(ConnectivityStatus.offline)
      ..emit(ConnectivityStatus.online);
    await pumpEventQueue();

    expect(seen, [ConnectivityStatus.offline, ConnectivityStatus.online]);
    expect(container.read(connectivityStatusProvider).value, ConnectivityStatus.online);
  });

  test('connectivity_plus results map to online and offline', () {
    expect(ConnectivityPlusSource.statusOf([]), ConnectivityStatus.offline);
    expect(ConnectivityPlusSource.statusOf([ConnectivityResult.none]), ConnectivityStatus.offline);
    expect(ConnectivityPlusSource.statusOf([ConnectivityResult.wifi]), ConnectivityStatus.online);
    expect(
      ConnectivityPlusSource.statusOf([ConnectivityResult.none, ConnectivityResult.mobile]),
      ConnectivityStatus.online,
    );
  });
}
