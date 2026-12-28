import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/notifications.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/signed_in_title.dart';
import '../model/student_home.dart';
import '../viewmodel/student_home_view_model.dart';

/// The student home (ST-02): returned items to fix first, then today's clinic, chair and
/// sessions, items waiting for approval and the latest notifications. Each row opens its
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
    return _OnShownAgain(
      onShownAgain: () => viewModel.refresh().ignore(),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: SignedInTitle.toolbarHeight,
          title: SignedInTitle(title: l10n.studentHomeTitle),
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
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    children: _sections(l10n, value),
                  ),
          ),
          _ => const LoadingState(),
        },
      ),
    );
  }

  List<Widget> _sections(AppLocalizations l10n, StudentHome home) => [
    if (home.returned.isNotEmpty) ...[
      _SectionHeader(
        key: const ValueKey('studentHome.returned'),
        title: l10n.studentHomeReturned,
        icon: Icons.assignment_return_outlined,
      ),
      for (final item in home.returned)
        _WorkCard(
          key: ValueKey('studentHome.returned.${item.kind.name}.${item.id}'),
          item: item,
          returned: true,
          onTap: _open(item),
        ),
    ],
    _SectionHeader(
      key: const ValueKey('studentHome.today'),
      title: l10n.studentHomeToday,
      icon: Icons.event_seat_outlined,
      action: onOpenSchedule == null
          ? null
          : TextButton(
              key: const ValueKey('studentHome.schedule'),
              onPressed: onOpenSchedule,
              child: Text(l10n.studentHomeMySchedule),
            ),
    ),
    if (home.today.isEmpty)
      _Note(
        key: const ValueKey('studentHome.today.none'),
        text: l10n.studentHomeNoClinicToday,
      )
    else
      for (final entry in home.today) _SessionCard(entry: entry),
    if (home.waiting.isNotEmpty) ...[
      _SectionHeader(
        key: const ValueKey('studentHome.waiting'),
        title: l10n.studentHomeWaiting,
        icon: Icons.hourglass_empty,
      ),
      for (final item in home.waiting)
        _WorkCard(
          key: ValueKey('studentHome.waiting.${item.kind.name}.${item.id}'),
          item: item,
          returned: false,
          onTap: _open(item),
        ),
    ],
    if (home.notifications.isNotEmpty) ...[
      _SectionHeader(
        key: const ValueKey('studentHome.notifications'),
        title: l10n.studentHomeNotifications,
        subtitle: l10n.studentHomeUnread(home.unreadCount),
        icon: Icons.notifications_outlined,
        action: onOpenNotifications == null
            ? null
            : TextButton(
                key: const ValueKey('studentHome.allNotifications'),
                onPressed: onOpenNotifications,
                child: Text(l10n.studentHomeAllNotifications),
              ),
      ),
      for (final notification in home.notifications)
        _NotificationCard(
          notification: notification,
          onTap: onOpenNotification == null
              ? null
              : () => onOpenNotification!(notification),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.action,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: Text(text),
  );
}

/// One session today: the session and its times, the clinic and the chair, the course.
class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.entry});

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = l10n.localeName;
    final clinic =
        '${entry.clinicNumber} ${_pick(language, entry.clinicNameAr, entry.clinicNameEn)}'
            .trim();
    return Card(
      key: ValueKey('studentHome.session.${entry.assignmentId}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: const Icon(Icons.schedule),
        title: Text(
          l10n.studentHomeSession(
            _pick(language, entry.sessionNameAr, entry.sessionNameEn),
            _shortTime(entry.startTime),
            _shortTime(entry.endTime),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.studentHomeClinicChair(clinic, entry.chairDisplayName)),
            Text(_pick(language, entry.courseNameAr, entry.courseNameEn)),
          ],
        ),
      ),
    );
  }
}

/// A returned or waiting diagnosis or step: what it is, the patient, the tooth and, when
/// returned, the supervisor's comment.
class _WorkCard extends StatelessWidget {
  const _WorkCard({
    super.key,
    required this.item,
    required this.returned,
    this.onTap,
  });

  final HomeWorkItem item;
  final bool returned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = switch (item.kind) {
      HomeWorkKind.diagnosis => l10n.studentHomeDiagnosis,
      HomeWorkKind.step => l10n.studentHomeStep(
        item.stepOrder ?? 0,
        item.stepName(l10n.localeName),
      ),
    };
    final lines = [
      if (item.patientName.isNotEmpty)
        l10n.studentHomePatient(item.patientName, item.patientFileNo),
      if (item.tooth case final tooth?) l10n.studentHomeTooth(tooth),
    ];
    return Card(
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: Icon(
          item.kind == HomeWorkKind.diagnosis
              ? Icons.assignment_outlined
              : Icons.fact_check_outlined,
          color: returned ? theme.colorScheme.error : null,
        ),
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in lines) Text(line),
            if (returned && item.comment.trim().isNotEmpty)
              Text(
                l10n.studentHomeComment(item.comment.trim()),
                style: TextStyle(color: theme.colorScheme.error),
              ),
          ],
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, this.onTap});

  final AppNotification notification;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unread = notification.readAt == null;
    return Card(
      key: ValueKey('studentHome.notification.${notification.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: Icon(
          unread
              ? Icons.notifications_active_outlined
              : Icons.notifications_none,
        ),
        title: Text(
          notification.title,
          style: unread ? const TextStyle(fontWeight: FontWeight.bold) : null,
        ),
        subtitle: Text(
          notification.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: onTap,
      ),
    );
  }
}

/// [ar] or [en] by the app language, falling back to the other when one is empty.
String _pick(String languageCode, String ar, String en) {
  final first = (languageCode == 'en' ? en : ar).trim();
  final other = (languageCode == 'en' ? ar : en).trim();
  return first.isNotEmpty ? first : other;
}

/// `08:00:00` as `08:00`; empty when there is no time.
String _shortTime(String? time) {
  final parts = (time ?? '').split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : (time ?? '');
}
