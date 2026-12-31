import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/uploads/image_compressor.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';
import '../model/maintenance_tickets.dart';
import '../model/maintenance_tickets_repository.dart';
import '../model/ticket_photos.dart';
import 'maintenance_tickets_providers.dart';
import 'ticket_list_view_model.dart';

/// The `code` the API answers when the ticket is no longer in the state the action needs.
const ticketStatusCode = 'ticket_status';

/// Which ticket a detail screen shows: the API reads a ticket's moves from its chair's
/// history, so the chair goes with it.
typedef TicketRef = ({int ticketId, int chairId});

/// What happened when the technician asked for a repair photo.
enum RepairPhotoPick {
  /// Queued; it shows "waiting to upload" until sent.
  added,

  /// The picker was closed without a photo.
  cancelled,

  /// The repair has all its photos, or the ticket cannot be resolved now.
  full,

  /// The camera is not allowed (`uploadsCameraPermissionDenied`).
  cameraDenied,

  /// The image cannot be made small enough (`uploadsTooLarge`).
  tooLarge,
}

/// The answer to start, external or resolve.
sealed class TicketActionOutcome {
  const TicketActionOutcome();
}

/// The ticket moved; [ticket] is what the API answered.
final class TicketActionDone extends TicketActionOutcome {
  const TicketActionDone(this.action, this.ticket);

  final TicketAction action;
  final Ticket ticket;
}

/// The note of "external" is missing or too long; nothing was sent.
final class TicketNoteInvalid extends TicketActionOutcome {
  const TicketNoteInvalid(this.problem);

  final TicketNoteProblem problem;
}

/// The repair misses its note, or a photo is not uploaded; nothing was sent.
final class TicketRepairInvalid extends TicketActionOutcome {
  const TicketRepairInvalid(this.problems);

  final Set<RepairProblem> problems;
}

/// The ticket's state does not allow the action; nothing was sent.
final class TicketActionNotAllowed extends TicketActionOutcome {
  const TicketActionNotAllowed();
}

/// The API refused the action.
final class TicketActionFailed extends TicketActionOutcome {
  const TicketActionFailed(this.error);

  final ApiError error;
}

/// An action is on its way already.
final class TicketActionBusy extends TicketActionOutcome {
  const TicketActionBusy();
}

/// One ticket, the names to show it, the repair being written and the action being sent.
class TicketDetailState {
  const TicketDetailState({
    required this.detail,
    required this.names,
    this.repair = const RepairDraft(),
    this.restoredPhotos = const {},
    this.busy,
    this.showProblems = false,
  });

  final TicketDetail detail;
  final TicketNames names;
  final RepairDraft repair;

  /// The photos of a repair that was closed before it was sent.
  final Set<int> restoredPhotos;

  /// The form says that some of its photos are from before.
  bool get hasRestoredPhotos =>
      repair.photos.any((photo) => restoredPhotos.contains(photo.id));

  /// The action being sent; null when none is.
  final TicketAction? busy;

  /// "Resolve" was tapped with something missing: the screen marks what.
  final bool showProblems;

  /// The repair problems the screen shows now (none until "Resolve" was tapped once).
  Set<RepairProblem> get shownProblems =>
      showProblems ? repair.problems : const {};

  TicketDetailState copyWith({
    TicketDetail? detail,
    RepairDraft? repair,
    TicketAction? Function()? busy,
    bool? showProblems,
  }) => TicketDetailState(
    detail: detail ?? this.detail,
    names: names,
    repair: repair ?? this.repair,
    restoredPhotos: restoredPhotos,
    busy: busy != null ? busy() : this.busy,
    showProblems: showProblems ?? this.showProblems,
  );
}

/// Ticket detail (MT-05, MT-06, US-19): the ticket with every move, and start, mark
/// external with a note, and resolve with a repair note and photos. Each action is offered
/// only in the states that allow it; the API moves the chair in or out of service.
class TicketDetailViewModel extends AsyncNotifier<TicketDetailState> {
  TicketDetailViewModel(this.ticket);

  final TicketRef ticket;

  StreamSubscription<List<UploadItem>>? _photoSubscription;

  UploadOwner get _owner => repairPhotosOwner(ticket.ticketId);
  List<UploadItem> _queued = const [];

  /// The photos that were there when the ticket was opened; null before the queue answers.
  Set<int>? _restored;

  /// Photos taken off the repair or sent: hidden at once, before the queue lets go of them.
  final Set<int> _dropped = {};

  @override
  Future<TicketDetailState> build() async {
    // Every build listens again: a reload disposes of the previous listener.
    ref.onDispose(() => _photoSubscription?.cancel());
    await _listenToPhotos();
    final previous = state.value;
    final repository = ref.read(maintenanceTicketsRepositoryProvider);
    final found = ticketIn(
      await repository.history(ticket.chairId),
      ticket.ticketId,
    );
    if (found == null) {
      throw const ApiError(code: 'not_found', statusCode: 404);
    }
    final names =
        previous?.names ??
        TicketNames(
          clinics: await _clinics(),
          categories: (await _lookups())?.faultCategories ?? const [],
        );
    return TicketDetailState(
      detail: TicketDetail(found),
      names: names,
      repair: _withPhotos(previous?.repair ?? const RepairDraft()),
      restoredPhotos: _restored ?? const {},
    );
  }

  /// The clinics, to name the ticket's clinic and chair; none when they cannot be loaded.
  Future<List<ClinicWithChairs>> _clinics() async {
    try {
      return await ref.read(maintenanceTicketsRepositoryProvider).clinics();
    } on Object {
      return const [];
    }
  }

  /// The lookups, to name the fault category; null when they cannot be loaded.
  Future<Lookups?> _lookups() async {
    try {
      return await ref.read(lookupsProvider.future);
    } on Object {
      return null;
    }
  }

  /// Completes with the photos the phone has already, those of a repair closed unfinished. A
  /// phone that cannot read them does not stop the ticket.
  Future<void> _listenToPhotos() {
    final first = Completer<void>();
    _photoSubscription?.cancel();
    _photoSubscription = ref
        .read(ticketPhotosProvider)
        .watch(_owner)
        .listen(
          (items) {
            _restored ??= {for (final item in items) item.id};
            _onPhotos(items);
            if (!first.isCompleted) first.complete();
          },
          onError: (Object _) {
            if (!first.isCompleted) first.complete();
          },
        );
    return first.future;
  }

  void _onPhotos(List<UploadItem> items) {
    _queued = items;
    // A load under way takes them at its end; a state set now would end it with the old data.
    if (state.isLoading) return;
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(repair: _withPhotos(s.repair)));
  }

  RepairDraft _withPhotos(RepairDraft repair) => repair.copyWith(
    photos: List.unmodifiable([
      for (final item in _queued)
        if (!_dropped.contains(item.id)) item,
    ]),
  );

  /// Loads the ticket again (pull to refresh, retry, after an action). The repair being
  /// written stays.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Writes the repair note.
  void setRepairNote(String note) {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(repair: s.repair.copyWith(note: note)));
  }

  /// Takes or chooses a repair photo and queues it.
  Future<RepairPhotoPick> addPhoto(MediaSource source) async {
    final s = state.value;
    if (s == null ||
        !s.detail.allows(TicketAction.resolve) ||
        !s.repair.canAddPhoto) {
      return RepairPhotoPick.full;
    }
    final UploadItem? item;
    try {
      item = await ref
          .read(ticketPhotosProvider)
          .pick(source, _owner);
    } on CameraPermissionDeniedException {
      return RepairPhotoPick.cameraDenied;
    } on ImageCompressionException {
      return RepairPhotoPick.tooLarge;
    }
    return item == null ? RepairPhotoPick.cancelled : RepairPhotoPick.added;
  }

  /// Sends a failed photo again.
  Future<void> retryPhoto(int id) => ref.read(ticketPhotosProvider).retry(id);

  /// Takes photo [id] off the repair.
  Future<void> removePhoto(int id) async {
    _dropped.add(id);
    final s = state.value;
    if (s != null) {
      state = AsyncData(s.copyWith(repair: _withPhotos(s.repair)));
    }
    await ref.read(ticketPhotosProvider).remove(id);
  }

  /// Open → in progress.
  Future<TicketActionOutcome> start() => _act(
    TicketAction.start,
    (repository) => repository.start(ticket.ticketId),
  );

  /// In progress → external repair, with [note] (required).
  Future<TicketActionOutcome> markExternal(String note) async {
    if (ticketNoteProblem(note) case final problem?) {
      return TicketNoteInvalid(problem);
    }
    return _act(
      TicketAction.external,
      (repository) => repository.markExternal(ticket.ticketId, note.trim()),
    );
  }

  /// In progress or external repair → resolved, with the repair note (required) and the
  /// photos, once every photo has uploaded. The API puts the chair back in service when no
  /// other blocking ticket is open on it.
  Future<TicketActionOutcome> resolve() async {
    final s = state.value;
    if (s == null || s.busy != null) return const TicketActionBusy();
    if (!s.detail.allows(TicketAction.resolve)) {
      return const TicketActionNotAllowed();
    }
    final problems = s.repair.problems;
    if (problems.isNotEmpty) {
      state = AsyncData(s.copyWith(showProblems: true));
      return TicketRepairInvalid(problems);
    }
    final request = s.repair.toRequest();
    // Read before the wait: the user may have left or logged out when the answer comes.
    final photos = ref.read(ticketPhotosProvider);
    final outcome = await _act(TicketAction.resolve, (repository) async {
      final resolved = await repository.resolve(ticket.ticketId, request);
      photos.release(request.mediaIds ?? const []).ignore();
      return resolved;
    });
    if (outcome is TicketActionDone) {
      final now = state.value;
      _dropped.addAll([for (final photo in s.repair.photos) photo.id]);
      if (now != null) {
        state = AsyncData(
          now.copyWith(repair: const RepairDraft(), showProblems: false),
        );
      }
    }
    return outcome;
  }

  /// Sends one action and loads the ticket again. A second call while one runs, or an
  /// action the ticket's state does not allow, sends nothing. When the ticket moved
  /// meanwhile (`ticket_status`, or gone), it is loaded again too.
  Future<TicketActionOutcome> _act(
    TicketAction action,
    Future<Ticket> Function(MaintenanceTicketsRepository repository) call,
  ) async {
    final s = state.value;
    if (s == null || s.busy != null) return const TicketActionBusy();
    if (!s.detail.allows(action)) return const TicketActionNotAllowed();
    state = AsyncData(s.copyWith(busy: () => action));
    try {
      final moved = await call(ref.read(maintenanceTicketsRepositoryProvider));
      ref.invalidate(ticketListViewModelProvider);
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(busy: () => null));
      await refresh();
      return TicketActionDone(action, moved);
    } on ApiError catch (error) {
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(busy: () => null));
      if (error.code == ticketStatusCode || error.statusCode == 404) {
        ref.invalidate(ticketListViewModelProvider);
        await refresh();
      }
      return TicketActionFailed(error);
    }
  }
}

final ticketDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<TicketDetailViewModel, TicketDetailState, TicketRef>(
      TicketDetailViewModel.new,
      retry: noMaintenanceTicketsRetry,
    );
