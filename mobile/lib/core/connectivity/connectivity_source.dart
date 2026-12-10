import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the device has a network connection.
enum ConnectivityStatus { online, offline }

/// Where the connectivity status comes from; tests pass a fake.
abstract class ConnectivitySource {
  /// The current status first, then every change.
  Stream<ConnectivityStatus> watch();
}

/// [ConnectivitySource] backed by connectivity_plus.
class ConnectivityPlusSource implements ConnectivitySource {
  ConnectivityPlusSource([Connectivity? connectivity]) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<ConnectivityStatus> watch() async* {
    yield statusOf(await _connectivity.checkConnectivity());
    yield* _connectivity.onConnectivityChanged.map(statusOf);
  }

  /// Offline when there is no network interface at all; online otherwise.
  static ConnectivityStatus statusOf(List<ConnectivityResult> results) =>
      results.isEmpty || results.every((r) => r == ConnectivityResult.none)
          ? ConnectivityStatus.offline
          : ConnectivityStatus.online;
}
