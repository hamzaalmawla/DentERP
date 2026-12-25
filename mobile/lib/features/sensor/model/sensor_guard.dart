import 'dart:async';

import 'sensor_repository.dart';

/// Ends a student's access to the sensor images once their chair is freed (BR-16), also when
/// no sensor screen is open: it asks the server at the login, when the app is opened again and
/// every [every] while the phone keeps something of a bridge.
class SensorGuard {
  SensorGuard(this._repository, {this.every = const Duration(minutes: 1)});

  final SensorRepository _repository;
  final Duration every;
  Timer? _timer;

  /// The app is open and somebody is logged in.
  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(every, (_) => checkNow().ignore());
    checkNow().ignore();
  }

  /// The app is in the background.
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// Nobody is logged in any more.
  void end() {
    pause();
    _repository.clear().ignore();
  }

  Future<void> checkNow() async {
    try {
      if (await _repository.hasAccess()) await _repository.check();
    } on Object {
      // The repository has ended the access when it had to; the next check tries again.
    }
  }
}
