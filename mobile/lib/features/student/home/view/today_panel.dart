import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/book_pages_border.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';

/// Today's chair, clinic and time for each session, on the blue of the header: it carries
/// the header on down to the pages of the book, and scrolls away with the list.
class TodayPanel extends StatelessWidget {
  const TodayPanel({super.key, required this.sessions, this.onOpenSchedule});

  final List<ScheduleEntry> sessions;

  /// Opens My schedule.
  final VoidCallback? onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const ShapeDecoration(color: AppColors.primary, shape: BookPagesBorder()),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.md,
          end: AppSpacing.md,
          bottom: BookPagesBorder.depth + AppSpacing.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.md,
              bottom: AppSpacing.md,
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.onSecondary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.studentHomeToday,
                              key: const ValueKey('studentHome.today'),
                              style: text.titleMedium?.copyWith(color: AppColors.onSecondary),
                            ),
                          ),
                        ),
                        if (onOpenSchedule != null)
                          TextButton(
                            key: const ValueKey('studentHome.schedule'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.onSecondary,
                              padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
                              textStyle: text.labelLarge?.copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.onSecondary,
                              ),
                            ),
                            onPressed: onOpenSchedule,
                            child: Text(l10n.studentHomeMySchedule),
                          ),
                      ],
                    ),
                  ),
                  if (sessions.isEmpty)
                    Text(
                      l10n.studentHomeNoClinicToday,
                      key: const ValueKey('studentHome.today.none'),
                    ),
                  for (final (index, entry) in sessions.indexed) ...[
                    if (index > 0) const Divider(height: AppSpacing.lg, color: AppColors.bookPage),
                    _Session(entry: entry),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One session: the chair, the clinic and the time side by side, then its name and course.
class _Session extends StatelessWidget {
  _Session({required this.entry})
    : super(key: ValueKey('studentHome.session.${entry.assignmentId}'));

  final ScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = l10n.localeName;
    final clinic =
        '${entry.clinicNumber} ${_pick(language, entry.clinicNameAr, entry.clinicNameEn)}'.trim();
    final about = [
      _pick(language, entry.sessionNameAr, entry.sessionNameEn),
      _pick(language, entry.courseNameAr, entry.courseNameEn),
    ].where((name) => name.isNotEmpty).join(' · ');
    final chair = _Fact(label: l10n.studentHomeChairLabel, value: entry.chairDisplayName);
    final clinicName = _Fact(label: l10n.studentHomeClinicLabel, value: clinic);
    final time = _Fact(
      label: l10n.studentHomeTimeLabel,
      value: l10n.studentHomeTimes(_shortTime(entry.startTime), _shortTime(entry.endTime)),
    );
    // Large text leaves no room for the three side by side on a phone.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    const line = VerticalDivider(width: AppSpacing.lg, color: AppColors.bookPage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stacked)
          for (final fact in [chair, clinicName, time])
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
              child: fact,
            )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [chair, line, Expanded(child: clinicName), line, time],
            ),
          ),
        if (about.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
            child: Text(about, style: const TextStyle(fontSize: AppTypography.detailSize)),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: AppTypography.detailSize)),
        Text(
          value,
          style: const TextStyle(fontSize: AppTypography.sectionSize, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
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
