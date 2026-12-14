import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../model/maintenance_chairs.dart';

/// The words and colours of the maintenance chair screens.
extension MaintenanceChairsLabels on AppLocalizations {
  String chairStatus(ChairStatus status) => switch (status) {
    ChairStatus.inService => mtChairsStatusIn,
    ChairStatus.outOfService => mtChairsStatusOut,
    ChairStatus.unknown => mtChairsStatusUnknown,
  };

  String ticketStatus(TicketStatus status) => switch (status) {
    TicketStatus.open => mtChairsTicketOpen,
    TicketStatus.inProgress => mtChairsTicketInProgress,
    TicketStatus.externalRepair => mtChairsTicketExternal,
    TicketStatus.resolved => mtChairsTicketResolved,
    TicketStatus.unknown => mtChairsTicketUnknown,
  };

  String roundKind(RoundKind kind) => switch (kind) {
    RoundKind.morning => mtChairsRoundMorning,
    RoundKind.afternoon => mtChairsRoundAfternoon,
    RoundKind.unknown => mtChairsRoundOther,
  };

  String ticketAge(TicketAge age) => switch (age) {
    TicketAge.today => mtChairsAgeToday,
    TicketAge.days1To2 => mtChairsAge1To2,
    TicketAge.days3To6 => mtChairsAge3To6,
    TicketAge.week => mtChairsAgeWeek,
  };

  /// [value] as a local date (`14 Dec 2026`).
  String day(DateTime value) =>
      DateFormat.yMMMd(localeName).format(value.toLocal());

  /// A calendar day from the API (no time), as it is (`14 Dec 2026`).
  String calendarDay(DateTime value) =>
      DateFormat.yMMMd(localeName).format(value);

  /// [value] as a local date and time (`14 Dec 2026 10:00`).
  String moment(DateTime value) =>
      DateFormat.yMMMd(localeName).add_Hm().format(value.toLocal());
}

StatusTone chairStatusTone(ChairStatus status) => switch (status) {
  ChairStatus.inService => StatusTone.success,
  ChairStatus.outOfService => StatusTone.danger,
  ChairStatus.unknown => StatusTone.neutral,
};

StatusTone ticketStatusTone(TicketStatus status) => switch (status) {
  TicketStatus.open => StatusTone.danger,
  TicketStatus.inProgress => StatusTone.warning,
  TicketStatus.externalRepair => StatusTone.info,
  TicketStatus.resolved => StatusTone.success,
  TicketStatus.unknown => StatusTone.neutral,
};
