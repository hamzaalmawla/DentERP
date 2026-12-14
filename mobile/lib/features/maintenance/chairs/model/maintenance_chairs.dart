import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/maintenance.dart';

/// How old an open ticket is, for the "open tickets by age" summary (MT-02). The limits
/// (today, 1–2 days, 3–6 days, a week or more) are to be confirmed with the clinic.
enum TicketAge {
  /// Opened today (0 whole days).
  today,

  /// 1 or 2 days old.
  days1To2,

  /// 3 to 6 days old.
  days3To6,

  /// 7 days old or more.
  week;

  static TicketAge of(int ageDays) => switch (ageDays) {
    <= 0 => TicketAge.today,
    <= 2 => TicketAge.days1To2,
    <= 6 => TicketAge.days3To6,
    _ => TicketAge.week,
  };
}

/// One clinic on the technician's home: its chairs and its open tickets.
class ClinicOverview {
  const ClinicOverview({required this.clinic, required this.openTickets});

  final ClinicWithChairs clinic;

  /// The clinic's tickets not resolved yet, oldest first.
  final List<Ticket> openTickets;

  /// The clinic's chairs by number.
  List<Chair> get chairs =>
      [...?clinic.chairs]..sort((a, b) => a.number.compareTo(b.number));

  int get inService =>
      clinic.chairsInService ??
      chairs.where((c) => c.status == ChairStatus.inService).length;

  int get outOfService =>
      clinic.chairsOutOfService ??
      chairs.where((c) => c.status == ChairStatus.outOfService).length;

  /// Days since the oldest open ticket was opened; null with no open ticket.
  int? get oldestTicketDays => openTickets.isEmpty
      ? null
      : openTickets.map((t) => t.ageDays).reduce((a, b) => a > b ? a : b);

  /// The open tickets of chair [chairId].
  int openTicketsOf(int chairId) =>
      openTickets.where((t) => t.chairId == chairId).length;
}

/// The clinics with chairs (diagnosis and treatment; labs have no chairs in release 1), by
/// number (numerically when both are numbers), each with its open tickets oldest first.
List<ClinicOverview> clinicOverviews(
  Iterable<ClinicWithChairs> clinics,
  Iterable<Ticket> tickets,
) {
  final open = [
    for (final t in tickets)
      if (t.status != TicketStatus.resolved) t,
  ]..sort((a, b) => b.ageDays.compareTo(a.ageDays));
  final shown = [
    for (final clinic in clinics)
      if (clinic.type == ClinicType.diagnosis ||
          clinic.type == ClinicType.treatment)
        clinic,
  ]..sort(byClinicNumber);
  return [
    for (final clinic in shown)
      ClinicOverview(
        clinic: clinic,
        openTickets: List.unmodifiable([
          for (final t in open)
            if (t.clinicId == clinic.id) t,
        ]),
      ),
  ];
}

/// Orders clinics by number, numerically when both numbers are numbers.
int byClinicNumber(ClinicWithChairs a, ClinicWithChairs b) {
  final x = int.tryParse(a.number);
  final y = int.tryParse(b.number);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}

/// How many open tickets fall in each [TicketAge], every age present (0 when none).
Map<TicketAge, int> ticketsByAge(Iterable<Ticket> tickets) {
  final counts = {for (final age in TicketAge.values) age: 0};
  for (final t in tickets) {
    if (t.status == TicketStatus.resolved) continue;
    final age = TicketAge.of(t.ageDays);
    counts[age] = counts[age]! + 1;
  }
  return counts;
}

/// The longest reason the API takes (`ChairStatusRequest.reason`).
const chairReasonMaxLength = 500;

/// Why a status change cannot be sent.
enum ChairReasonProblem {
  /// MT-07: setting a chair in or out of service needs a reason.
  empty,

  /// Longer than [chairReasonMaxLength].
  tooLong,
}

/// What stops [reason] from being sent; null when it can be sent.
ChairReasonProblem? chairReasonProblem(String reason) {
  final text = reason.trim();
  if (text.isEmpty) return ChairReasonProblem.empty;
  if (text.length > chairReasonMaxLength) return ChairReasonProblem.tooLong;
  return null;
}

/// The status a chair in [current] status is set to: in service ↔ out of service.
ChairStatus nextChairStatus(ChairStatus current) =>
    current == ChairStatus.outOfService
    ? ChairStatus.inService
    : ChairStatus.outOfService;

/// A chair's status and history with the names of its fault categories and checklist items.
class ChairDetail {
  ChairDetail({
    required ChairHistory history,
    Iterable<FaultCategory> categories = const [],
    Iterable<NamedItem> checklistItems = const [],
  }) : this._(
         history,
         {for (final c in categories) c.id: c.name},
         {for (final i in checklistItems) i.id: i.name},
       );

  const ChairDetail._(this.history, this._categories, this._items);

  final ChairHistory history;
  final Map<int, String> _categories;
  final Map<int, String> _items;

  ChairStatus get status => history.status;

  /// The rounds the chair was checked in, newest first.
  List<HistoryRound> get rounds =>
      [...history.rounds]
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

  /// The chair's tickets, the unresolved ones first, then newest first.
  List<TicketWithEvents> get tickets => [...history.tickets]
    ..sort((a, b) {
      final ra = a.status == TicketStatus.resolved ? 1 : 0;
      final rb = b.status == TicketStatus.resolved ? 1 : 0;
      if (ra != rb) return ra.compareTo(rb);
      return b.openedAt.compareTo(a.openedAt);
    });

  /// An unresolved ticket whose category blocks the chair: while there is one, the chair
  /// stays out of service (MT-06) and the API refuses to put it back.
  TicketWithEvents? get blockingTicket {
    for (final t in tickets) {
      if (t.blocksChair && t.status != TicketStatus.resolved) return t;
    }
    return null;
  }

  /// The chair can be set to [nextChairStatus] now.
  bool get canChangeStatus =>
      status != ChairStatus.unknown &&
      !(status == ChairStatus.outOfService && blockingTicket != null);

  /// The name of fault category [id]; null when the lookups do not have it.
  String? categoryName(int id) => _categories[id];

  /// The name of checklist item [id]; null for none or one the lookups do not have.
  String? itemName(int? id) => id == null ? null : _items[id];

  /// The same names with chair history [next].
  ChairDetail withHistory(ChairHistory next) =>
      ChairDetail._(next, _categories, _items);
}

/// The failed checks of [round] (an empty list: every check passed).
List<ChairCheck> failedChecks(HistoryRound round) => [
  for (final c in round.checks)
    if (!c.ok) c,
];
