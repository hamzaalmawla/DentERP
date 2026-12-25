import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../core/api/api_error.dart';
import '../../../shared/models/sensor_bridges.dart';
import '../model/sensor_repository.dart';
import 'sensor_providers.dart';

/// What the sensor image list shows.
class SensorImagesState {
  const SensorImagesState({
    this.checking = true,
    this.checkError,
    this.bridges = const [],
    this.selected,
    this.connection = BridgeConnectionState.unpaired,
    this.connecting = false,
    this.connectError,
    this.entries = const [],
  });

  /// The server is asked which bridges I may use.
  final bool checking;

  /// Why the server did not say.
  final ApiError? checkError;

  /// Empty: I am not seated in a clinic with a sensor, or have no such clinic.
  final List<SensorBridge> bridges;

  /// The clinic whose list is shown.
  final SensorBridge? selected;
  final BridgeConnectionState connection;

  /// The clinic's PC is looked for, or paired with.
  final bool connecting;

  /// Why the clinic's PC could not be reached.
  final BridgeErrorCode? connectError;

  /// Newest first.
  final List<WaitEntry> entries;

  /// Whether the list follows the clinic's PC now.
  bool get isLive => connection == BridgeConnectionState.connected;

  /// Image [exportId] with its row, while it is on the list.
  (WaitEntry, WaitImage)? find(String exportId) {
    for (final entry in entries) {
      for (final image in entry.images) {
        if (image.exportId == exportId) return (entry, image);
      }
    }
    return null;
  }

  SensorImagesState copyWith({
    bool? checking,
    List<SensorBridge>? bridges,
    BridgeConnectionState? connection,
    bool? connecting,
    List<WaitEntry>? entries,
  }) => SensorImagesState(
    checking: checking ?? this.checking,
    checkError: checkError,
    bridges: bridges ?? this.bridges,
    selected: selected,
    connection: connection ?? this.connection,
    connecting: connecting ?? this.connecting,
    connectError: connectError,
    entries: entries ?? this.entries,
  );
}

/// The sensor image list of my clinic (ST-16, SV-16, US-27). It is connected only while a
/// screen shows it. When the chair is freed, the bridges turn empty and the list is gone.
class SensorImagesViewModel extends Notifier<SensorImagesState> {
  late SensorRepository _repository;

  /// Changes with every connect, so a late failure of an earlier one is not shown.
  int _attempt = 0;

  /// The session ended by itself (it expires) and is paired once more without asking.
  bool _renewing = false;

  @override
  SensorImagesState build() {
    final repository = _repository = ref.watch(sensorRepositoryProvider);
    repository.bridges.addListener(_onBridges);
    repository.connection.addListener(_onConnection);
    repository.waitList.addListener(_onList);
    ref.onDispose(() {
      _attempt++;
      repository.bridges.removeListener(_onBridges);
      repository.connection.removeListener(_onConnection);
      repository.waitList.removeListener(_onList);
      repository.disconnect();
    });
    Future.microtask(() {
      if (ref.mounted) return refresh();
    }).ignore();
    return const SensorImagesState();
  }

  /// Asks the server again and connects.
  Future<void> refresh() async {
    state = state.copyWith(checking: true);
    ApiError? failure;
    try {
      await _repository.check();
    } on ApiError catch (error) {
      failure = error;
    } on Object {
      failure = const ApiError(code: ApiError.unknown); // the phone's storage
    }
    if (!ref.mounted) return;
    final bridges = _repository.bridges.value ?? const <SensorBridge>[];
    final selected = _stillAllowed(bridges);
    state = SensorImagesState(
      checking: false,
      checkError: failure,
      bridges: bridges,
      selected: selected,
      connection: _repository.connection.value,
      entries: selected == null ? const [] : _repository.waitList.entries,
    );
    if (selected != null) await select(selected);
  }

  SensorBridge? _stillAllowed(List<SensorBridge> bridges) =>
      bridges
          .where((b) => b.clinicId == state.selected?.clinicId)
          .firstOrNull ??
      bridges.firstOrNull;

  /// Shows the list of [bridge]'s clinic.
  Future<void> select(SensorBridge bridge) async {
    final attempt = ++_attempt;
    final same = state.selected == bridge;
    state = SensorImagesState(
      checking: false,
      bridges: state.bridges,
      selected: bridge,
      connection: _repository.connection.value,
      connecting: true,
      entries: same ? state.entries : const [],
    );
    BridgeErrorCode? failure;
    try {
      await _repository.connect(bridge);
    } on BridgeException catch (error) {
      failure = error.code;
    }
    if (!ref.mounted || attempt != _attempt) return;
    state = SensorImagesState(
      checking: false,
      bridges: state.bridges,
      selected: bridge,
      connection: _repository.connection.value,
      connectError: failure,
      entries: _repository.waitList.entries,
    );
  }

  /// Tries the clinic's PC again.
  Future<void> reconnect() async {
    if (state.selected case final selected?) await select(selected);
  }

  void _onBridges() {
    if (state.checking) return; // refresh() reads them when it is done
    final bridges = _repository.bridges.value ?? const <SensorBridge>[];
    if (bridges.contains(state.selected)) {
      state = state.copyWith(bridges: bridges);
      return;
    }
    _attempt++;
    final next = _stillAllowed(bridges);
    state = SensorImagesState(checking: false, bridges: bridges);
    if (next != null) select(next).ignore();
  }

  void _onConnection() {
    final now = _repository.connection.value;
    final ended = now == BridgeConnectionState.unpaired && !state.connecting;
    state = state.copyWith(connection: now);
    if (now == BridgeConnectionState.connected) _renewing = false;
    if (!ended || _renewing) return;
    // After the listeners: the repository may be ending the access (BR-16).
    Future.microtask(() async {
      if (!ref.mounted || state.connecting || state.selected == null) return;
      _renewing = true;
      await reconnect();
    }).ignore();
  }

  void _onList() =>
      state = state.copyWith(entries: _repository.waitList.entries);

  /// Image [exportId] ready to upload; null when it is no longer on the list. Throws a
  /// [BridgeException].
  Future<Uint8List?> open(String exportId) async {
    final found = state.find(exportId);
    return found == null ? null : _repository.open(found.$2);
  }

  /// Takes the row [entry], with all its images, off the list of the whole clinic. Returns why
  /// it stayed, or null once the bridge has taken it off.
  Future<BridgeErrorCode?> remove(WaitEntry entry) {
    final done = Completer<BridgeErrorCode?>();
    void finish(BridgeErrorCode? error) {
      if (!done.isCompleted) done.complete(error);
    }

    void onList() {
      if (!_repository.waitList.entries.any((e) => e.id == entry.id)) {
        finish(null);
      }
    }

    final list = _repository.waitList..addListener(onList);
    _repository.remove(entry, onError: (error) => finish(error.code));
    return done.future
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => BridgeErrorCode.unreachable,
        )
        .whenComplete(() => list.removeListener(onList));
  }
}

final sensorImagesViewModelProvider =
    NotifierProvider.autoDispose<SensorImagesViewModel, SensorImagesState>(
      SensorImagesViewModel.new,
    );

/// The preview of image `exportId`, for its tile.
final sensorPreviewProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, exportId) {
      final image = ref.read(sensorImagesViewModelProvider).find(exportId)?.$2;
      if (image == null) throw const BridgeException(BridgeErrorCode.imageGone);
      return ref.watch(sensorRepositoryProvider).preview(image);
    }, retry: (_, _) => null);
