import '../../../../shared/models/scheduling.dart';

/// One day of the student's schedule: its sessions in time order.
class ScheduleDay {
  const ScheduleDay({required this.day, required this.daysFromToday, required this.entries});

  /// The date (no time).
  final DateTime day;

  /// 0 for today, 1 for tomorrow, and so on.
  final int daysFromToday;

  /// The chairs and sessions of [day], earliest session first.
  final List<ScheduleEntry> entries;
}

/// [entries] of the student [studentId] only, grouped by day and sorted by day and session
/// start; [today] gives each day its distance from today.
List<ScheduleDay> groupSchedule(
  Iterable<ScheduleEntry> entries, {
  required int studentId,
  required DateTime today,
}) {
  final mine = entries.where((e) => e.studentId == studentId).toList()
    ..sort((a, b) {
      final byDay = _dateOf(a.day).compareTo(_dateOf(b.day));
      if (byDay != 0) return byDay;
      final byStart = (a.startTime ?? '').compareTo(b.startTime ?? '');
      if (byStart != 0) return byStart;
      final bySession = a.sessionId.compareTo(b.sessionId);
      return bySession != 0 ? bySession : a.assignmentId.compareTo(b.assignmentId);
    });
  final start = _dateOf(today);
  final days = <DateTime, List<ScheduleEntry>>{};
  for (final entry in mine) {
    days.putIfAbsent(_dateOf(entry.day), () => <ScheduleEntry>[]).add(entry);
  }
  return [
    for (final MapEntry(key: day, value: list) in days.entries)
      ScheduleDay(
        day: DateTime(day.year, day.month, day.day),
        daysFromToday: day.difference(start).inDays,
        entries: List.unmodifiable(list),
      ),
  ];
}

/// The calendar date of [value] in UTC, so day differences ignore daylight saving.
DateTime _dateOf(DateTime value) => DateTime.utc(value.year, value.month, value.day);

/// The names of an entry in the app language, falling back to the other language when one
/// is empty.
extension ScheduleEntryNames on ScheduleEntry {
  String sessionName(String languageCode) =>
      _pick(languageCode, sessionNameAr, sessionNameEn);

  String clinicName(String languageCode) => _pick(languageCode, clinicNameAr, clinicNameEn);

  String courseName(String languageCode) => _pick(languageCode, courseNameAr, courseNameEn);
}

String _pick(String languageCode, String ar, String en) {
  final first = (languageCode == 'en' ? en : ar).trim();
  final other = (languageCode == 'en' ? ar : en).trim();
  return first.isNotEmpty ? first : other;
}

/// `08:00:00` as `08:00`.
String shortTime(String time) {
  final parts = time.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : time;
}
