import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../shared/models/media.dart';
import '../../../shared/models/sensor_images.dart';
import '../model/sensor_repository.dart';
import 'sensor_providers.dart';

/// What the sensor image list shows.
class SensorImagesState {
  const SensorImagesState({
    this.loading = true,
    this.error,
    this.images = const [],
    this.clinicNames = const {},
    this.clinicId,
  });

  /// The server has not answered yet.
  final bool loading;

  /// Why the last question to the server failed. With [images], they are those of its last
  /// answer, a short time ago.
  final ApiError? error;

  /// Every image the server lists for me, newest first.
  final List<SensorImage> images;

  /// Filled when [images] come from more than one clinic (a supervisor).
  final Map<int, String> clinicNames;

  /// The clinic a supervisor chose; null shows all.
  final int? clinicId;

  /// The clinics to choose from, by name; empty when there is no choice.
  List<int> get clinics {
    final ids = {for (final image in images) image.clinicId};
    if (ids.length < 2 || !ids.every(clinicNames.containsKey)) return const [];
    return ids.toList()
      ..sort((a, b) => clinicNames[a]!.compareTo(clinicNames[b]!));
  }

  /// The images of the chosen clinic.
  List<SensorImage> get shown => [
    for (final image in images)
      if (clinicId == null || image.clinicId == clinicId) image,
  ];

  /// Image [id], while the server lists it.
  SensorImage? find(int id) =>
      images.where((image) => image.id == id).firstOrNull;
}

/// The sensor images of my clinic (ST-16, SV-16, US-27), asked from the server again and again
/// while a screen shows them and the app is open. What the server no longer lists is gone from
/// the phone, so the list empties when the chair is freed (BR-16).
class SensorImagesViewModel extends Notifier<SensorImagesState> {
  /// The wait between an answer and the next question: about 20 a minute of the 120 requests a
  /// user may make, and a new image shows within the 5 seconds of US-27.
  static const every = Duration(seconds: 3);

  /// How long the images of the last answer stay while the server cannot be reached. The chair
  /// may be freed meanwhile, so it is short.
  static const keepFor = Duration(minutes: 1);

  late SensorRepository _repository;
  late DateTime Function() _clock;
  Timer? _next;
  Timer? _tooOld;
  DateTime? _answeredAt;
  bool _asking = false;
  bool _appOpen = true;

  /// Removed here: an answer that was already on its way does not bring them back.
  final _removed = <int>{};

  @override
  SensorImagesState build() {
    _repository = ref.watch(sensorRepositoryProvider);
    _clock = ref.watch(sensorClockProvider);
    final lifecycle = AppLifecycleListener(onHide: _pause, onShow: _resume);
    ref.onDispose(() {
      lifecycle.dispose();
      _next?.cancel();
      _tooOld?.cancel();
    });
    Future.microtask(() {
      if (ref.mounted) return refresh();
    }).ignore();
    return const SensorImagesState();
  }

  void _pause() {
    _appOpen = false;
    _next?.cancel();
  }

  void _resume() {
    _appOpen = true;
    final answeredAt = _answeredAt;
    if (answeredAt != null && _clock().difference(answeredAt) >= keepFor) {
      _drop();
    }
    refresh().ignore();
  }

  /// Asks the server now, and again after [every].
  Future<void> refresh() async {
    _next?.cancel();
    if (_asking) return;
    _asking = true;
    try {
      final images = await _repository.images();
      if (!ref.mounted) return;
      _answered(images);
    } on ApiError catch (error) {
      if (ref.mounted) _failed(error);
    } on Object {
      if (ref.mounted) _failed(const ApiError(code: ApiError.unknown));
    } finally {
      _asking = false;
      if (ref.mounted && _appOpen) {
        _next = Timer(every, () => refresh().ignore());
      }
    }
    if (ref.mounted) await _nameClinics();
  }

  /// Asks again after a failure, as the user wishes.
  Future<void> retry() {
    state = const SensorImagesState();
    return refresh();
  }

  void _answered(List<SensorImage> answer) {
    final images = List<SensorImage>.unmodifiable([
      for (final image in answer)
        if (!_removed.contains(image.id)) image,
    ]);
    _answeredAt = _clock();
    _tooOld?.cancel();
    _tooOld = Timer(keepFor, _drop);
    _show(images);
  }

  void _show(List<SensorImage> images, {ApiError? error}) =>
      state = SensorImagesState(
        loading: false,
        error: error,
        images: images,
        clinicNames: state.clinicNames,
        // A clinic without images any more is not chosen any more.
        clinicId: images.any((image) => image.clinicId == state.clinicId)
            ? state.clinicId
            : null,
      );

  void _failed(ApiError error) {
    final status = error.statusCode;
    final passing = status == null || status == 429 || status >= 500;
    // Refused (403, 401): the images are not mine to see any more.
    _show(passing ? state.images : const [], error: error);
  }

  /// The last answer is too old to show.
  void _drop() {
    if (state.images.isEmpty) return;
    state = SensorImagesState(
      loading: state.error == null,
      error: state.error,
      clinicNames: state.clinicNames,
    );
  }

  Future<void> _nameClinics() async {
    final ids = {for (final image in state.images) image.clinicId};
    if (ids.length < 2 || ids.every(state.clinicNames.containsKey)) return;
    try {
      final names = await _repository.clinicNames();
      if (!ref.mounted) return;
      state = SensorImagesState(
        loading: state.loading,
        error: state.error,
        images: state.images,
        clinicNames: names,
        clinicId: state.clinicId,
      );
    } on Object {
      // All images are shown without the choice; the next answer tries again.
    }
  }

  /// Shows only the images of clinic [clinicId]; null shows all.
  void chooseClinic(int? clinicId) => state = SensorImagesState(
    loading: state.loading,
    error: state.error,
    images: state.images,
    clinicNames: state.clinicNames,
    clinicId: clinicId,
  );

  /// Takes image [imageId] as an X-ray of patient [patientId]. Throws an [ApiError]; when the
  /// server no longer has the image for me, the list is asked again.
  Future<Media> attach(int imageId, {required int patientId}) async {
    try {
      return await _repository.attach(imageId, patientId: patientId);
    } on ApiError catch (error) {
      if (error.statusCode == 404 && ref.mounted) refresh().ignore();
      rethrow;
    }
  }

  /// Takes the wrong image [imageId] off the list of the whole clinic. Throws an [ApiError].
  Future<void> remove(int imageId) async {
    await _repository.remove(imageId);
    _removed.add(imageId);
    if (!ref.mounted) return;
    _show([
      for (final image in state.images)
        if (image.id != imageId) image,
    ], error: state.error);
  }
}

final sensorImagesViewModelProvider =
    NotifierProvider.autoDispose<SensorImagesViewModel, SensorImagesState>(
      SensorImagesViewModel.new,
    );
