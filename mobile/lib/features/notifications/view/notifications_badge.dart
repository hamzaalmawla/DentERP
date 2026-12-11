import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../viewmodel/notifications_view_model.dart';

/// The unread count over [child] (the Notifications tab icon), hidden at zero (US-24).
class NotificationsBadge extends ConsumerWidget {
  const NotificationsBadge({super.key, required this.child});

  /// The most the badge writes out; more shows as `99+`.
  static const int maxShown = 99;

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationsCountProvider);
    final label = count > maxShown ? '$maxShown+' : '$count';
    return Semantics(
      label: count > 0 ? AppLocalizations.of(context).notificationsUnreadCount(count) : null,
      child: Badge(
        isLabelVisible: count > 0,
        label: ExcludeSemantics(child: Text(label)),
        child: child,
      ),
    );
  }
}
