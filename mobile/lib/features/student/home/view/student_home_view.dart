import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/notifications.dart';
import '../../../../shared/text/file_numbers.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/signed_in_title.dart';
import '../model/student_home.dart';
import '../viewmodel/student_home_view_model.dart';
import 'today_panel.dart';
import 'work_item_views.dart';

/// The student home (ST-02): today's clinic, chair and sessions in the header, then the
/// returned items to fix, items waiting for approval and the latest notifications. Each row opens its
/// screen through the callbacks the router passes; a row without a callback is not
/// tappable. It loads again each time the student comes back to it, so an item they have
/// just sent is no longer under "returned".
class StudentHomeView extends ConsumerWidget {
  const StudentHomeView({
    super.key,
    this.onOpenDiagnosis,
    this.onOpenCase,
    this.onOpenSchedule,
    this.onOpenNotification,
    this.onOpenNotifications,
  });

  /// Opens one of my diagnoses (to fix a returned one, or to read it).
  final void Function(int diagnosisId)? onOpenDiagnosis;

  /// Opens a case with its steps.
  final void Function(int caseId)? onOpenCase;

  /// Opens My schedule.
  final VoidCallback? onOpenSchedule;

  /// Opens what one notification is about.
  final void Function(AppNotification notification)? onOpenNotification;

  /// Opens the Notifications tab.
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(studentHomeViewModelProvider);
    final viewModel = ref.read(studentHomeViewModelProvider.notifier);
    final home = state.hasError ? null : state.value;
    // Today's session goes on below the bar, so the pages of the book are under it.
    final panel = home != null && !home.isEmpty;
    return _OnShownAgain(
      onShownAgain: () => viewModel.refresh().ignore(),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: panel ? SignedInTitle.plainToolbarHeight : SignedInTitle.toolbarHeight,
          shape: panel ? const Border() : null,
          title: SignedInTitle(title: l10n.studentHomeTitle, overPages: !panel),
        ),
        body: switch (state) {
          AsyncError(:final error) => ErrorState(
            key: const ValueKey('studentHome.error'),
            message: error is ApiError
                ? error.localizedMessage(l10n)
                : l10n.studentHomeLoadFailed,
            onRetry: () => viewModel.refresh().ignore(),
          ),
          AsyncValue(:final value?) => RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: value.isEmpty
                ? ListView(
                    children: [
                      EmptyState(
                        key: const ValueKey('studentHome.empty'),
                        message: l10n.studentHomeEmpty,
                        icon: Icons.wb_sunny_outlined,
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
                    children: [
                      TodayPanel(sessions: value.today, onOpenSchedule: onOpenSchedule),
                      for (final section in _sections(l10n, value))
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: section,
                        ),
                    ],
                  ),
          ),
          _ => const LoadingState(),
        },
      ),
    );
  }

  List<Widget> _sections(AppLocalizations l10n, StudentHome home) => [
    if (home.returned.isNotEmpty) ...[
      SectionHeader(
        key: const ValueKey('studentHome.returned'),
        title: l10n.studentHomeReturned,
        count: home.returned.length,
        danger: true,
      ),
      for (final item in home.returned)
        ReturnedCard(
          key: ValueKey('studentHome.returned.${item.kind.name}.${item.id}'),
          item: item,
          onTap: _open(item),
        ),
    ],
    if (home.waiting.isNotEmpty) ...[
      SectionHeader(
        key: const ValueKey('studentHome.waiting'),
        title: l10n.studentHomeWaiting,
        count: home.waiting.length,
      ),
      GroupedCard(
        children: [
          for (final item in home.waiting)
            WaitingRow(
              key: ValueKey('studentHome.waiting.${item.kind.name}.${item.id}'),
              item: item,
              onTap: _open(item),
            ),
        ],
      ),
    ],
    if (home.notifications.isNotEmpty) ...[
      SectionHeader(
        key: const ValueKey('studentHome.notifications'),
        title: l10n.studentHomeNotifications,
        subtitle: l10n.studentHomeUnread(home.unreadCount),
        action: onOpenNotifications == null
            ? null
            : TextButton(
                key: const ValueKey('studentHome.allNotifications'),
                onPressed: onOpenNotifications,
                child: Text(l10n.studentHomeAllNotifications),
              ),
      ),
      GroupedCard(
        children: [
          for (final notification in home.notifications)
            _NotificationRow(
              notification: notification,
              onTap: onOpenNotification == null
                  ? null
                  : () => onOpenNotification!(notification),
            ),
        ],
      ),
    ],
  ];

  /// What tapping [item] opens, or null when it cannot open here.
  VoidCallback? _open(HomeWorkItem item) => switch (item.kind) {
    HomeWorkKind.diagnosis =>
      onOpenDiagnosis == null ? null : () => onOpenDiagnosis!(item.id),
    HomeWorkKind.step =>
      onOpenCase == null || item.caseId == null
          ? null
          : () => onOpenCase!(item.caseId!),
  };
}

/// Calls [onShownAgain] each time [child] goes from hidden to shown, not on its first
/// showing. The shell keeps every tab alive and turns [TickerMode] off for the hidden ones;
/// the Navigator does the same for a page covered by another.
class _OnShownAgain extends StatefulWidget {
  const _OnShownAgain({required this.onShownAgain, required this.child});

  final VoidCallback onShownAgain;
  final Widget child;

  @override
  State<_OnShownAgain> createState() => _OnShownAgainState();
}

class _OnShownAgainState extends State<_OnShownAgain> {
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && _shown == false) {
      // After the frame: a provider must not change while widgets are being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShownAgain();
      });
    }
    _shown = shown;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _NotificationRow extends StatelessWidget {
  _NotificationRow({required this.notification, this.onTap})
    : super(key: ValueKey('studentHome.notification.${notification.id}'));

  final AppNotification notification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unread = notification.readAt == null;
    return ListTile(
      leading: Icon(
        unread ? Icons.notifications_active_outlined : Icons.notifications_none,
        color: unread ? AppColors.primary : AppColors.outline,
      ),
      title: Text(
        notification.title,
        style: unread ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
      subtitle: Text(
        isolateFileNumbers(notification.body),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}
