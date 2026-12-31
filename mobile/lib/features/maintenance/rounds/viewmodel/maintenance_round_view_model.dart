import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/uploads/image_compressor.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';
import '../model/maintenance_round.dart';
import '../model/round_photos.dart';
import 'maintenance_round_providers.dart';

/// The `code` of the API error for a second round of the same clinic, kind and day (BR-11).
const roundExistsCode = 'round_exists';

/// What happened when the technician asked for a photo.
enum RoundPhotoPick {
  /// Queued; it shows "waiting to upload" until sent.
  added,

  /// The picker was closed without a photo.
  cancelled,

  /// The fault has its photo already, or is gone.
  full,

  /// The camera is not allowed (`uploadsCameraPermissionDenied`).
  cameraDenied,

  /// The image cannot be made small enough (`uploadsTooLarge`).
  tooLarge,
}

/// A round this phone knows is done today.
sealed class RoundDone {
  const RoundDone();
}

/// Sent from this phone: the round the API stored.
final class RoundSubmitted extends RoundDone {
  const RoundSubmitted(this.round);

  final Round round;
}

/// The API answered `round_exists`: someone submitted it already today.
final class RoundAlreadySubmitted extends RoundDone {
  const RoundAlreadySubmitted();
}

/// The answer to "Submit round".
sealed class RoundOutcome {
  const RoundOutcome();
}

/// The round is stored; failed checks opened tickets.
final class RoundSent extends RoundOutcome {
  const RoundSent(this.round);

  final Round round;
}

/// Something is missing or still uploading; nothing was sent.
final class RoundInvalid extends RoundOutcome {
  const RoundInvalid(this.problems);

  final Set<RoundProblem> problems;
}

/// The round of this clinic, kind and day was submitted already (`round_exists`).
final class RoundExists extends RoundOutcome {
  const RoundExists();
}

/// The API refused the round; the marks are kept.
final class RoundFailed extends RoundOutcome {
  const RoundFailed(this.error);

  final ApiError error;
}

/// A round is on its way already, or this one is done.
final class RoundBusy extends RoundOutcome {
  const RoundBusy();
}

/// The clinics, the checklist, the fault categories and the round being done.
class MaintenanceRoundState {
  const MaintenanceRoundState({
    required this.clinics,
    required this.checklist,
    required this.categories,
    required this.settings,
    required this.draft,
    required this.openedAt,
    this.restoredPhotos = const {},
    this.done = const {},
    this.submitting = false,
    this.showProblems = false,
  });

  /// The diagnosis and treatment clinics, by number, with their chairs.
  final List<ClinicWithChairs> clinics;

  /// The round checklist; empty means one check per chair.
  final List<NamedItem> checklist;
  final List<FaultCategory> categories;

  /// The round times.
  final LookupSettings settings;
  final RoundDraft draft;

  /// When the screen was opened, by the phone's clock.
  final DateTime openedAt;

  /// The photos of a round that was closed before it was sent.
  final Set<int> restoredPhotos;

  /// The screen says that some faults are back with their photos.
  bool get hasRestoredPhotos => draft.faults.any(
    (fault) => fault.photos.any((photo) => restoredPhotos.contains(photo.id)),
  );

  /// The rounds this phone knows are done today.
  final Map<RoundSlot, RoundDone> done;

  /// The round is being sent.
  final bool submitting;

  /// "Submit" was tapped with something missing: the screen marks what.
  final bool showProblems;

  ClinicWithChairs? get clinic {
    for (final c in clinics) {
      if (c.id == draft.clinicId) return c;
    }
    return null;
  }

  /// The hours of the chosen round were over when the screen was opened: it can still be sent,
  /// and the server marks it late (MT-03).
  bool get isLate => roundIsOver(draft.kind, settings, openedAt);

  /// The chairs of the chosen clinic, by number.
  List<Chair> get chairs => roundChairs(clinic);

  /// The chosen clinic and kind; null before a clinic is chosen.
  RoundSlot? get slot => draft.clinicId == null
      ? null
      : (clinicId: draft.clinicId!, kind: draft.kind);

  /// The chosen round when it is done already; null when it can be done.
  RoundDone? get doneNow => slot == null ? null : done[slot];

  /// The checks of each chair: one per checklist item, or one with no item.
  List<int?> get itemIds => checklist.isEmpty
      ? const [null]
      : [for (final item in checklist) item.id];

  /// The problems the screen shows now (none until "Submit" was tapped once).
  Set<RoundProblem> get shownProblems =>
      showProblems ? draft.problems(chairs) : const {};

  /// The problems of [fault] the screen shows now.
  Set<FaultProblem> shownFaultProblems(RoundFault fault) =>
      showProblems ? fault.problems : const {};

  MaintenanceRoundState copyWith({
    RoundDraft? draft,
    Map<RoundSlot, RoundDone>? done,
    bool? submitting,
    bool? showProblems,
  }) => MaintenanceRoundState(
    clinics: clinics,
    checklist: checklist,
    categories: categories,
    settings: settings,
    draft: draft ?? this.draft,
    openedAt: openedAt,
    restoredPhotos: restoredPhotos,
    done: done ?? this.done,
    submitting: submitting ?? this.submitting,
    showProblems: showProblems ?? this.showProblems,
  );
}

/// A technician's round (MT-03, MT-04, US-18): choose a clinic and morning or afternoon,
/// mark each chair OK ("All OK" marks them all in one tap) or record a failed checklist item
/// with a category, a note (required) and an optional photo, and submit the whole round in
/// one POST /rounds/. A second round of the same clinic, kind and day shows the API's
/// `round_exists` message.
///
/// The photos of a round closed before it was sent are back on their chairs, each with its
/// fault marked again, to be sent or taken off.
class MaintenanceRoundViewModel extends AsyncNotifier<MaintenanceRoundState> {
  StreamSubscription<List<UploadItem>>? _photoSubscription;
  List<UploadItem> _queued = const [];

  /// Photos taken off a fault or sent: hidden at once, before the queue lets go of them.
  final Set<int> _dropped = {};

  @override
  Future<MaintenanceRoundState> build() async {
    ref.onDispose(() => _photoSubscription?.cancel());
    final previous = state.value;
    final clinics = List<ClinicWithChairs>.unmodifiable(
      roundClinics(
        await ref.read(maintenanceRoundRepositoryProvider).clinics(),
      ),
    );
    final lookups = await ref.read(lookupsProvider.future);
    final items = lookups.checklistItems.isEmpty
        ? const <int?>[null]
        : [for (final item in lookups.checklistItems) item.id];
    await _listenToPhotos();
    // A reload keeps the clinic, the kind and the rounds known to be done. A new round starts
    // in the clinic of the photos that wait for it.
    final clinicId = clinics.any((c) => c.id == previous?.draft.clinicId)
        ? previous!.draft.clinicId
        : clinics.length == 1
        ? clinics.single.id
        : clinics
              .where((c) => _faultsWithPhotos(c, items).isNotEmpty)
              .firstOrNull
              ?.id;
    final now = ref.read(maintenanceRoundClockProvider)();
    final kind = previous?.draft.kind ?? roundKindAt(now, lookups.settings);
    return MaintenanceRoundState(
      clinics: clinics,
      checklist: List.unmodifiable(lookups.checklistItems),
      categories: List.unmodifiable(lookups.faultCategories),
      settings: lookups.settings,
      draft: RoundDraft(
        clinicId: clinicId,
        kind: kind,
        faults: _faultsWithPhotos(
          clinics.where((c) => c.id == clinicId).firstOrNull,
          items,
        ),
      ),
      openedAt: now,
      restoredPhotos: {for (final photo in _queued) photo.id},
      done: previous?.done ?? const {},
    );
  }

  /// Completes with the photos the phone has already, those of a round closed unfinished. A
  /// phone that cannot read them does not stop the round.
  Future<void> _listenToPhotos() {
    final first = Completer<void>();
    _photoSubscription?.cancel();
    _photoSubscription = ref
        .read(roundPhotosProvider)
        .watch()
        .listen(
          (items) {
            _onPhotos(items);
            if (!first.isCompleted) first.complete();
          },
          onError: (Object _) {
            if (!first.isCompleted) first.complete();
          },
        );
    return first.future;
  }

  /// The photos of the failed check [key].
  List<UploadItem> _photosOf(CheckKey key) => List.unmodifiable([
    for (final item in _queued)
      if (checkOfPhoto(item) == key && !_dropped.contains(item.id)) item,
  ]);

  /// A fault for each check of [clinic] that still has a photo. A photo whose chair or
  /// checklist item is not there any more is in "Not sent yet" only.
  List<RoundFault> _faultsWithPhotos(
    ClinicWithChairs? clinic,
    List<int?> items,
  ) => [
    for (final chair in roundChairs(clinic))
      for (final item in items)
        if (_photosOf((chairId: chair.id, itemId: item)) case final photos
            when photos.isNotEmpty)
          RoundFault(key: (chairId: chair.id, itemId: item), photos: photos),
  ];

  void _onPhotos(List<UploadItem> items) {
    _queued = items;
    // A load under way takes them at its end; a state set now would end it with the old data.
    if (!state.isLoading) _update(_withPhotos);
  }

  /// [draft] with each fault's photos from the queue.
  RoundDraft _withPhotos(RoundDraft draft) => draft.copyWith(
    faults: [
      for (final fault in draft.faults)
        fault.copyWith(photos: _photosOf(fault.key)),
    ],
  );

  void _update(RoundDraft Function(RoundDraft draft) change) {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(draft: change(s.draft)));
  }

  /// Takes the photos of [faults] off the round.
  void _dropPhotos(Iterable<RoundFault> faults) {
    final photos = ref.read(roundPhotosProvider);
    for (final fault in faults) {
      for (final photo in fault.photos) {
        _dropped.add(photo.id);
        photos.remove(photo.id).ignore();
      }
    }
  }

  /// Loads the clinics and the lookups again (retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Chooses clinic [clinicId] (one not offered is ignored). Its chairs are different, so
  /// every mark and fault is dropped, with its photo (the screen asks first). A photo that
  /// waits for a round of the new clinic is on its chair.
  void selectClinic(int clinicId) {
    final s = state.value;
    if (s == null ||
        s.draft.clinicId == clinicId ||
        !s.clinics.any((c) => c.id == clinicId)) {
      return;
    }
    _dropPhotos(s.draft.faults);
    state = AsyncData(
      s.copyWith(
        draft: RoundDraft(
          clinicId: clinicId,
          kind: s.draft.kind,
          faults: _faultsWithPhotos(
            s.clinics.firstWhere((c) => c.id == clinicId),
            s.itemIds,
          ),
        ),
        showProblems: false,
      ),
    );
  }

  /// Chooses the morning or afternoon round; the marks stay (same chairs).
  void selectKind(RoundKind kind) {
    if (kind == RoundKind.unknown) return;
    _update((d) => d.copyWith(kind: kind));
  }

  /// Marks chair [chairId] OK, or back to unchecked when it is OK already. A chair with a
  /// failed check is not OK: remove the fault first.
  void toggleOk(int chairId) {
    final s = state.value;
    if (s == null || !s.chairs.any((c) => c.id == chairId)) return;
    switch (s.draft.markOf(chairId)) {
      case ChairMark.ok:
        _update((d) => d.copyWith(okChairs: {...d.okChairs}..remove(chairId)));
      case ChairMark.unchecked:
        _update((d) => d.copyWith(okChairs: {...d.okChairs, chairId}));
      case ChairMark.fault:
        break;
    }
  }

  /// "All OK": every chair without a failed check is marked OK in one tap.
  void allOk() {
    final s = state.value;
    if (s == null) return;
    _update(
      (d) => d.copyWith(
        okChairs: {
          for (final chair in s.chairs)
            if (d.markOf(chair.id) != ChairMark.fault) chair.id,
        },
      ),
    );
  }

  /// Records checklist item [itemId] of chair [chairId] as failed, or takes the fault off
  /// when it is recorded already. [itemId] must be an item of the checklist (null when the
  /// checklist is empty).
  void toggleFault(int chairId, int? itemId) {
    final s = state.value;
    if (s == null ||
        !s.chairs.any((c) => c.id == chairId) ||
        !s.itemIds.contains(itemId)) {
      return;
    }
    final key = (chairId: chairId, itemId: itemId);
    final existing = s.draft.fault(key);
    if (existing != null) {
      _dropPhotos([existing]);
      _update(
        (d) =>
            d.copyWith(faults: [...d.faults]..removeWhere((f) => f.key == key)),
      );
    } else {
      _update(
        (d) => d.copyWith(
          okChairs: {...d.okChairs}..remove(chairId),
          faults: [
            ...d.faults,
            RoundFault(key: key),
          ],
        ),
      );
    }
  }

  void _updateFault(CheckKey key, RoundFault Function(RoundFault f) change) =>
      _update(
        (d) => d.copyWith(
          faults: [
            for (final fault in d.faults)
              fault.key == key ? change(fault) : fault,
          ],
        ),
      );

  /// Chooses fault category [categoryId] for the failed check [key] (one not in the lookups
  /// is ignored).
  void setCategory(CheckKey key, int categoryId) {
    final s = state.value;
    if (s == null || !s.categories.any((c) => c.id == categoryId)) return;
    _updateFault(key, (f) => f.copyWith(categoryId: () => categoryId));
  }

  void setNote(CheckKey key, String note) =>
      _updateFault(key, (f) => f.copyWith(note: note));

  /// Takes or chooses the photo of the failed check [key] and queues it.
  Future<RoundPhotoPick> addPhoto(CheckKey key, MediaSource source) async {
    final fault = state.value?.draft.fault(key);
    if (fault == null || !fault.canAddPhoto) return RoundPhotoPick.full;
    final UploadItem? item;
    try {
      item = await ref.read(roundPhotosProvider).pick(source, key);
    } on CameraPermissionDeniedException {
      return RoundPhotoPick.cameraDenied;
    } on ImageCompressionException {
      return RoundPhotoPick.tooLarge;
    }
    if (item == null) return RoundPhotoPick.cancelled;
    if (state.value?.draft.fault(key) == null) {
      // The fault was taken off while the picker was open.
      _dropped.add(item.id);
      await ref.read(roundPhotosProvider).remove(item.id);
      return RoundPhotoPick.full;
    }
    _update(_withPhotos);
    return RoundPhotoPick.added;
  }

  /// Sends a failed photo again.
  Future<void> retryPhoto(int id) => ref.read(roundPhotosProvider).retry(id);

  /// Takes photo [id] off its fault.
  Future<void> removePhoto(int id) async {
    _dropped.add(id);
    _update(_withPhotos);
    await ref.read(roundPhotosProvider).remove(id);
  }

  /// Sends the whole round in one request once every chair is checked, every fault has its
  /// category and note, and its photo has uploaded.
  Future<RoundOutcome> submit() async {
    final s = state.value;
    if (s == null || s.submitting || s.doneNow != null) {
      return const RoundBusy();
    }
    final problems = s.draft.problems(s.chairs);
    if (problems.isNotEmpty) {
      state = AsyncData(s.copyWith(showProblems: true));
      return RoundInvalid(problems);
    }
    final slot = s.slot!;
    state = AsyncData(s.copyWith(submitting: true));
    // Read before the wait: the user may have left or logged out when the answer comes.
    final photos = ref.read(roundPhotosProvider);
    final request = s.draft.toRequest();
    try {
      final round = await ref
          .read(maintenanceRoundRepositoryProvider)
          .submit(request);
      photos.release([
        for (final check in request.failed ?? const <FailedCheckRequest>[])
          ...?check.mediaIds,
      ]).ignore();
      _dropped.addAll([
        for (final fault in s.draft.faults)
          for (final photo in fault.photos) photo.id,
      ]);
      final now = state.value ?? s;
      state = AsyncData(
        now.copyWith(
          draft: RoundDraft(clinicId: slot.clinicId, kind: slot.kind),
          done: {...now.done, slot: RoundSubmitted(round)},
          submitting: false,
          showProblems: false,
        ),
      );
      return RoundSent(round);
    } on ApiError catch (error) {
      final now = state.value ?? s;
      if (error.code == roundExistsCode) {
        state = AsyncData(
          now.copyWith(
            done: {...now.done, slot: const RoundAlreadySubmitted()},
            submitting: false,
          ),
        );
        return const RoundExists();
      }
      state = AsyncData(now.copyWith(submitting: false));
      return RoundFailed(error);
    }
  }
}

final maintenanceRoundViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      MaintenanceRoundViewModel,
      MaintenanceRoundState
    >(MaintenanceRoundViewModel.new, retry: noMaintenanceRoundRetry);
