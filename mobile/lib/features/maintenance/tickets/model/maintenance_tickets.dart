import '../../../../core/uploads/upload_queue.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';

/// The longest note the API takes (`TicketExternalRequest.note`,
/// `TicketResolveRequest.resolution`).
const ticketNoteMaxLength = 2000;

/// How many photos one repair takes. MT-05 asks for "repair notes and photos"; the number
/// is to be confirmed with the clinic.
const maxRepairPhotos = 3;

/// Which tickets the list shows.
enum TicketFilter {
  /// Open, in progress and external repair: the work still to do (the default).
  unresolved,

  /// The repaired ones.
  resolved,
}

/// What a technician can do to a ticket (MT-05).
enum TicketAction {
  /// Open → in progress.
  start,

  /// In progress → external repair, with a note.
  external,

  /// In progress or external repair → resolved, with a repair note and photos.
  resolve,
}

/// The actions a ticket in [status] allows (design section 7, Ticket transitions).
Set<TicketAction> allowedTicketActions(TicketStatus status) => switch (status) {
  TicketStatus.open => const {TicketAction.start},
  TicketStatus.inProgress => const {
    TicketAction.external,
    TicketAction.resolve,
  },
  TicketStatus.externalRepair => const {TicketAction.resolve},
  TicketStatus.resolved || TicketStatus.unknown => const {},
};

/// Why a note cannot be sent.
enum TicketNoteProblem {
  /// "External" and "resolve" need a note (`note_required`).
  empty,

  /// Longer than [ticketNoteMaxLength].
  tooLong,
}

/// What stops [note] from being sent; null when it can be sent.
TicketNoteProblem? ticketNoteProblem(String note) {
  final text = note.trim();
  if (text.isEmpty) return TicketNoteProblem.empty;
  if (text.length > ticketNoteMaxLength) return TicketNoteProblem.tooLong;
  return null;
}

/// What stops a repair from being sent.
enum RepairProblem {
  /// The repair note is empty.
  noteEmpty,

  /// The repair note is too long.
  noteTooLong,

  /// A photo has not reached the server yet ("waiting to upload").
  photoWaiting,

  /// A photo failed to upload: try it again or remove it.
  photoFailed,
}

/// A repair being written: the note and the photos picked for it.
class RepairDraft {
  const RepairDraft({this.note = '', this.photos = const []});

  final String note;

  /// The photos picked for the repair, in the order they were picked.
  final List<UploadItem> photos;

  bool get canAddPhoto => photos.length < maxRepairPhotos;

  /// Everything that stops the repair from being sent; empty when it can be sent.
  Set<RepairProblem> get problems {
    final noteProblem = ticketNoteProblem(note);
    return {
      if (noteProblem == TicketNoteProblem.empty) RepairProblem.noteEmpty,
      if (noteProblem == TicketNoteProblem.tooLong) RepairProblem.noteTooLong,
      if (photos.any((p) => p.isWaiting)) RepairProblem.photoWaiting,
      if (photos.any((p) => p.isFailed)) RepairProblem.photoFailed,
    };
  }

  /// The POST /tickets/{id}/resolve/ body. Call it only when [problems] is empty.
  TicketResolveRequest toRequest() => TicketResolveRequest(
    resolution: note.trim(),
    mediaIds: [for (final photo in photos) ?photo.mediaId],
  );

  RepairDraft copyWith({String? note, List<UploadItem>? photos}) =>
      RepairDraft(note: note ?? this.note, photos: photos ?? this.photos);
}

/// The names a ticket is shown with: its fault category, its clinic and its chair number.
class TicketNames {
  TicketNames({
    Iterable<ClinicWithChairs> clinics = const [],
    Iterable<FaultCategory> categories = const [],
  }) : _clinics = {for (final c in clinics) c.id: c},
       _chairs = {
         for (final c in clinics)
           for (final chair in c.chairs ?? const <Chair>[])
             chair.id: chair.number,
       },
       _categories = {for (final c in categories) c.id: c.name};

  final Map<int, ClinicWithChairs> _clinics;
  final Map<int, int> _chairs;
  final Map<int, String> _categories;

  /// The name of fault category [id]; null when the lookups do not have it.
  String? category(int id) => _categories[id];

  /// Clinic [id]; null when it is not loaded.
  ClinicWithChairs? clinic(int id) => _clinics[id];

  /// The number of chair [id]; null when its clinic is not loaded.
  int? chairNumber(int id) => _chairs[id];
}

/// [tickets] in the order of [filter]: the unresolved ones oldest first (the oldest fault
/// is the most urgent), the resolved ones most recently resolved first.
List<Ticket> sortTickets(Iterable<Ticket> tickets, TicketFilter filter) {
  final list = [
    for (final t in tickets)
      if ((t.status == TicketStatus.resolved) ==
          (filter == TicketFilter.resolved))
        t,
  ];
  switch (filter) {
    case TicketFilter.unresolved:
      list.sort((a, b) {
        final byAge = a.openedAt.compareTo(b.openedAt);
        return byAge != 0 ? byAge : a.id.compareTo(b.id);
      });
    case TicketFilter.resolved:
      list.sort((a, b) {
        final at = a.resolvedAt ?? a.openedAt;
        final bt = b.resolvedAt ?? b.openedAt;
        final byResolved = bt.compareTo(at);
        return byResolved != 0 ? byResolved : b.id.compareTo(a.id);
      });
  }
  return list;
}

/// Ticket [ticketId] in chair history [history]; null when the chair does not have it.
TicketWithEvents? ticketIn(ChairHistory history, int ticketId) {
  for (final t in history.tickets) {
    if (t.id == ticketId) return t;
  }
  return null;
}

/// A ticket with its moves, oldest first, and what can be done to it now.
class TicketDetail {
  TicketDetail(this.ticket)
    : events = List.unmodifiable(
        <TicketEvent>[...ticket.events]
          ..sort((TicketEvent a, TicketEvent b) => a.at.compareTo(b.at)),
      );

  final TicketWithEvents ticket;

  /// Every move of the ticket, oldest first.
  final List<TicketEvent> events;

  TicketStatus get status => ticket.status;

  Set<TicketAction> get actions => allowedTicketActions(ticket.status);

  bool allows(TicketAction action) => actions.contains(action);
}
