import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/chair_board.dart';

/// How a chair state looks, as on the dean's live board (design section 11): a colour, an
/// icon and a word, so the state is never shown by colour alone.
extension ChairShownStyle on ChairShown {
  /// Red, blue, amber, green and grey.
  StatusTone get tone => switch (this) {
    ChairShown.outOfService => StatusTone.danger,
    ChairShown.busy => StatusTone.info,
    ChairShown.reserved => StatusTone.warning,
    ChairShown.available => StatusTone.success,
    ChairShown.closed => StatusTone.neutral,
  };

  /// Wrench, person, clock, chair and moon.
  IconData get icon => switch (this) {
    ChairShown.outOfService => Icons.build_outlined,
    ChairShown.busy => Icons.person,
    ChairShown.reserved => Icons.schedule,
    ChairShown.available => Icons.event_seat_outlined,
    ChairShown.closed => Icons.bedtime_outlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    ChairShown.outOfService => l10n.chairsNowStateOutOfService,
    ChairShown.busy => l10n.chairsNowStateBusy,
    ChairShown.reserved => l10n.chairsNowStateReserved,
    ChairShown.available => l10n.chairsNowStateAvailable,
    ChairShown.closed => l10n.chairsNowStateClosed,
  };
}

/// The state's icon in a circle of its colour.
class ChairStateIcon extends StatelessWidget {
  const ChairStateIcon({super.key, required this.shown});

  final ChairShown shown;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = StatusChip.colorsFor(
      shown.tone,
      Theme.of(context).colorScheme,
    );
    return CircleAvatar(
      backgroundColor: background,
      foregroundColor: foreground,
      child: Icon(shown.icon),
    );
  }
}
