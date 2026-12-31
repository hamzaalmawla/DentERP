import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/schedule_day.dart';
import '../viewmodel/schedule_view_model.dart';

/// My schedule (ST-12): the student's chair and session for each of the coming days.
class ScheduleView extends ConsumerWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(scheduleViewModelProvider);
    final viewModel = ref.read(scheduleViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scheduleTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('schedule.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.scheduleLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: value.isEmpty
              ? ListView(
                  children: [
                    EmptyState(
                      key: const ValueKey('schedule.empty'),
                      message: l10n.scheduleEmpty,
                      icon: Icons.event_busy_outlined,
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
                  children: [for (final day in value) ..._dayItems(day)],
                ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  List<Widget> _dayItems(ScheduleDay day) => [
    _DayHeader(day: day),
    for (final entry in day.entries) _EntryRow(entry: entry),
  ];
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final ScheduleDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(day.day);
    final relative = switch (day.daysFromToday) {
      0 => l10n.scheduleToday,
      1 => l10n.scheduleTomorrow,
      _ => null,
    };
    return Padding(
      key: ValueKey('schedule.day.${day.daysFromToday}'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          if (relative != null) ...[
            Text(relative, style: theme.textTheme.titleMedium),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              date,
              style: relative == null
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  _EntryRow({required this.entry}) : super(key: ValueKey('schedule.entry.${entry.assignmentId}'));

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.outline);
    final language = l10n.localeName;
    final session = entry.sessionName(language);
    final title = switch ((entry.startTime, entry.endTime)) {
      (final start?, final end?) => l10n.scheduleSessionTime(
        session,
        shortTime(start),
        shortTime(end),
      ),
      _ => session,
    };
    final clinic = '${entry.clinicNumber} ${entry.clinicName(language)}'.trim();
    final course = '${entry.courseCode} ${entry.courseName(language)}'.trim();
    final attendance = switch (entry.present) {
      true => StatusChip(label: l10n.schedulePresent, tone: StatusTone.success),
      false => StatusChip(label: l10n.scheduleAbsent, tone: StatusTone.danger),
      null => null,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm + AppSpacing.xs,
        children: [
          MergeSemantics(
            child: Container(
              constraints: const BoxConstraints(minWidth: 72, minHeight: 72),
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.scheduleChair,
                    style: text.bodyMedium?.copyWith(color: AppColors.secondary, height: 1.3),
                  ),
                  Text(
                    entry.chairDisplayName,
                    style: text.titleLarge?.copyWith(color: AppColors.secondary, height: 1.3),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                Text(l10n.scheduleClinic(clinic), style: muted),
                Text(course, style: muted),
              ],
            ),
          ),
          ?attendance,
        ],
      ),
    );
  }
}
