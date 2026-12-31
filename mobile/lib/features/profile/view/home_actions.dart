import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../notifications/view/notifications_badge.dart';

/// The two buttons in the header of a role's first page: the notifications, with how many
/// are unread, and the account. They are not tabs, so the bar below holds only the work.
class HomeActions extends StatelessWidget {
  const HomeActions({super.key, this.onOpenNotifications, this.onOpenProfile});

  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const ValueKey('home.notifications'),
          tooltip: l10n.navNotifications,
          onPressed: onOpenNotifications,
          icon: const NotificationsBadge(child: Icon(Icons.notifications_outlined)),
        ),
        IconButton(
          key: const ValueKey('home.profile'),
          tooltip: l10n.navProfile,
          onPressed: onOpenProfile,
          icon: const Icon(Icons.person_outline),
        ),
      ],
    );
  }
}
