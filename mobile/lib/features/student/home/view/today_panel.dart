import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';

/// Where the student goes today: the chair of each session in large letters, with the
/// clinic and the time, on the blue of the header.
class TodayPanel extends StatelessWidget {
  const TodayPanel({super.key, required this.sessions, this.onOpenSchedule});

  final List<ScheduleEntry> sessions;

  /// Opens My schedule.
  final VoidCallback? onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      key: const ValueKey('studentHome.today'),
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.sm,
          AppSpacing.md + AppSpacing.xs,
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.onPrimary),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    if (sessions.isEmpty)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                        child: Text(
                          l10n.studentHomeNoClinicToday,
                          key: const ValueKey('studentHome.today.none'),
                          style: text.titleLarge?.copyWith(color: AppColors.onPrimary),
                        ),
                      ),
                    for (final entry in sessions) _Session(entry: entry),
                  ],
                ),
              ),
              if (onOpenSchedule != null)
                TextButton(
                  key: const ValueKey('studentHome.schedule'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
                    textStyle: text.labelLarge?.copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.onPrimary,
                    ),
                  ),
                  onPressed: onOpenSchedule,
                  child: Text(l10n.studentHomeMySchedule),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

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
    final session = _pick(language, entry.sessionNameAr, entry.sessionNameEn);
    final times = l10n.studentHomeTimes(_shortTime(entry.startTime), _shortTime(entry.endTime));
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studentHomeChair(entry.chairDisplayName),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.onPrimary,
              fontSize: AppTypography.questionSize,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          Text(l10n.studentHomeClinic(clinic)),
          Text(session.isEmpty ? times : l10n.studentHomeSession(session, times)),
        ],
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
