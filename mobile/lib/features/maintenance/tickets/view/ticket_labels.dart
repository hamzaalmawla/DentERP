import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../model/maintenance_tickets.dart';

/// The words of the ticket screens.
extension TicketLabels on AppLocalizations {
  String ticketStatusLabel(TicketStatus status) => switch (status) {
    TicketStatus.open => mtTicketsStatusOpen,
    TicketStatus.inProgress => mtTicketsStatusInProgress,
    TicketStatus.externalRepair => mtTicketsStatusExternal,
    TicketStatus.resolved => mtTicketsStatusResolved,
    TicketStatus.unknown => mtTicketsStatusUnknown,
  };

  /// "Ticket 70 · Water leak", or "Ticket 70" when the category is not known.
  String ticketTitle(int id, String? category) => category == null
      ? mtTicketsNumber(id)
      : mtTicketsNumberWithCategory(id, category);

  /// "Clinic 2 · Chair 3"; null when the clinic or the chair is not known.
  String? ticketPlace(TicketNames names, int clinicId, int chairId) {
    final clinic = names.clinic(clinicId);
    final chair = names.chairNumber(chairId);
    if (clinic == null || chair == null) return null;
    return mtTicketsPlace(clinic.number, chair);
  }

  /// The message of a note [problem].
  String ticketNoteProblem(TicketNoteProblem problem) => switch (problem) {
    TicketNoteProblem.empty => mtTicketsNoteRequired,
    TicketNoteProblem.tooLong => mtTicketsNoteTooLong(ticketNoteMaxLength),
  };

  /// [value] as a local date (`14 Dec 2026`).
  String ticketDay(DateTime value) =>
      DateFormat.yMMMd(localeName).format(value.toLocal());

  /// [value] as a local date and time (`14 Dec 2026 10:00`).
  String ticketMoment(DateTime value) =>
      DateFormat.yMMMd(localeName).add_Hm().format(value.toLocal());
}

StatusTone ticketTone(TicketStatus status) => switch (status) {
  TicketStatus.open => StatusTone.danger,
  TicketStatus.inProgress => StatusTone.warning,
  TicketStatus.externalRepair => StatusTone.info,
  TicketStatus.resolved => StatusTone.success,
  TicketStatus.unknown => StatusTone.neutral,
};
