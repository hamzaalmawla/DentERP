import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../model/maintenance_round.dart';

/// The words and colours of the round screen.
extension MaintenanceRoundLabels on AppLocalizations {
  String roundKindLabel(RoundKind kind) => switch (kind) {
    RoundKind.morning => mtRoundMorning,
    RoundKind.afternoon || RoundKind.unknown => mtRoundAfternoon,
  };

  String chairMark(ChairMark mark) => switch (mark) {
    ChairMark.unchecked => mtRoundMarkUnchecked,
    ChairMark.ok => mtRoundMarkOk,
    ChairMark.fault => mtRoundMarkFault,
  };

  /// [value] as a local time (`10:05`).
  String clockTime(DateTime value) =>
      DateFormat.Hm(localeName).format(value.toLocal());
}

StatusTone chairMarkTone(ChairMark mark) => switch (mark) {
  ChairMark.unchecked => StatusTone.neutral,
  ChairMark.ok => StatusTone.success,
  ChairMark.fault => StatusTone.danger,
};
