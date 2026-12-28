import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_messages.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/notifications.dart';
import '../../../shared/text/file_numbers.dart';
import '../../../shared/widgets/widgets.dart';
import '../viewmodel/notifications_view_model.dart';

/// The Notifications tab of every app role (ST-14, SV-14, US-24): newest first, unread ones
/// marked; tapping one opens its target and marks it as read.
class NotificationsView extends ConsumerWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(notificationsViewModelProvider);
    final viewModel = ref.read(notificationsViewModelProvider.notifier);
    ref.listen<ApiError?>(notificationsViewModelProvider.select((s) => s.actionError), (_, error) {
      if (error == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.localizedMessage(l10n))));
      viewModel.clearActionError();
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navNotifications),
        actions: [
          IconButton(
            key: const ValueKey('notifications.markAll'),
            tooltip: l10n.notificationsMarkAllRead,
            icon: const Icon(Icons.done_all),
            onPressed: state.unreadCount > 0 ? viewModel.markAllRead : null,
          ),
        ],
      ),
      body: switch (state) {
        NotificationsState(loading: true) => const LoadingState(),
        NotificationsState(:final error?, items: []) => ErrorState(
          key: const ValueKey('notifications.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.notificationsLoadFailed,
          onRetry: viewModel.refresh,
        ),
        NotificationsState(items: []) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              EmptyState(message: l10n.notificationsEmpty, icon: Icons.notifications_none_outlined),
            ],
          ),
        ),
        _ => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (scroll) {
              if (scroll.metrics.extentAfter < 200) viewModel.loadMore().ignore();
              return false;
            },
            child: ListView.separated(
              key: const ValueKey('notifications.list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
              itemCount: state.items.length + (state.hasMore ? 1 : 0),
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  return const Padding(
                    padding: EdgeInsetsDirectional.all(AppSpacing.md),
                    child: LoadingState(),
                  );
                }
                final item = state.items[index];
                return _NotificationTile(notification: item, onTap: () => viewModel.open(item));
              },
            ),
          ),
        ),
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final materialL10n = MaterialLocalizations.of(context);
    final unread = notification.readAt == null;
    final created = notification.createdAt.toLocal();
    final when =
        '${materialL10n.formatShortDate(created)} '
        '${materialL10n.formatTimeOfDay(TimeOfDay.fromDateTime(created))}';
    return ListTile(
      key: ValueKey('notifications.item.${notification.id}'),
      minVerticalPadding: AppSpacing.sm,
      leading: Icon(
        unread ? Icons.notifications_active_outlined : Icons.notifications_none_outlined,
        color: unread ? theme.colorScheme.primary : theme.colorScheme.outline,
      ),
      title: Text(
        notification.title,
        style: unread ? const TextStyle(fontWeight: FontWeight.bold) : null,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notification.body.isNotEmpty) Text(isolateFileNumbers(notification.body)),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            child: Text(when, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
      trailing: unread
          ? Semantics(
              key: ValueKey('notifications.unread.${notification.id}'),
              label: l10n.notificationsUnread,
              child: Container(
                width: AppSpacing.sm + AppSpacing.xs,
                height: AppSpacing.sm + AppSpacing.xs,
                decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
