import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/student/schedule/view/schedule_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/scheduling.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import 'schedule_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<FakeScheduleRepository> show(
    WidgetTester tester,
    List<ScheduleEntry> entries, {
    Locale locale = const Locale('ar'),
    Object? error,
  }) async {
    final repository = FakeScheduleRepository(entries)..error = error;
    await tester.pumpWidget(
      ProviderScope(
        overrides: scheduleOverrides(repository),
        child: harness(const ScheduleView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('test_st12_shows_my_chairs_and_sessions_in_arabic_rtl', (tester) async {
    await show(tester, [
      entry(assignmentId: 1, chair: '3', present: true),
      entry(
        assignmentId: 2,
        day: '2026-12-13',
        sessionId: 2,
        sessionNameAr: 'الجلسة الثانية',
        startTime: '12:00:00',
        endTime: '14:00:00',
        chair: '5',
      ),
    ]);

    expect(Directionality.of(tester.element(find.byType(ScheduleView))), TextDirection.rtl);
    expect(find.text(ar.scheduleTitle), findsOneWidget);
    expect(find.text(ar.scheduleToday), findsOneWidget);
    expect(find.text(ar.scheduleTomorrow), findsOneWidget);
    expect(find.text(ar.scheduleSessionTime('الجلسة الأولى', '08:00', '10:00')), findsOneWidget);
    expect(find.text(ar.scheduleSessionTime('الجلسة الثانية', '12:00', '14:00')), findsOneWidget);
    expect(find.text(ar.scheduleClinicChair('2 عيادة اللبية', '3')), findsOneWidget);
    expect(find.text(ar.scheduleClinicChair('2 عيادة اللبية', '5')), findsOneWidget);
    expect(find.text(ar.scheduleCourse('ENDO-401 مداواة لبية ١')), findsNWidgets(2));
    expect(find.text(ar.schedulePresent), findsOneWidget);
  });

  testWidgets('test_st12_shows_only_my_chairs', (tester) async {
    await show(tester, [
      entry(assignmentId: 1, chair: '3'),
      entry(assignmentId: 2, chair: '8', studentId: otherId),
    ]);

    expect(find.byKey(const ValueKey('schedule.entry.1')), findsOneWidget);
    expect(find.byKey(const ValueKey('schedule.entry.2')), findsNothing);
    expect(find.text(ar.scheduleClinicChair('2 عيادة اللبية', '8')), findsNothing);
  });

  testWidgets('test_st12_empty_state_when_nothing_is_planned', (tester) async {
    await show(tester, const []);

    expect(find.byKey(const ValueKey('schedule.empty')), findsOneWidget);
    expect(find.text(ar.scheduleEmpty), findsOneWidget);
  });

  testWidgets('test_st12_empty_state_when_only_other_students_are_planned', (tester) async {
    await show(tester, [entry(studentId: otherId)]);

    expect(find.text(ar.scheduleEmpty), findsOneWidget);
  });

  testWidgets('test_st12_shows_english_names_ltr', (tester) async {
    await show(tester, [entry(present: false)], locale: const Locale('en'));

    expect(Directionality.of(tester.element(find.byType(ScheduleView))), TextDirection.ltr);
    expect(find.text(en.scheduleSessionTime('First session', '08:00', '10:00')), findsOneWidget);
    expect(find.text(en.scheduleClinicChair('2 Endodontics clinic', '3')), findsOneWidget);
    expect(find.text(en.scheduleCourse('ENDO-401 Endodontics 1')), findsOneWidget);
    expect(find.text(en.scheduleAbsent), findsOneWidget);
  });

  testWidgets('test_st12_session_without_times_shows_its_name', (tester) async {
    await show(tester, [entry(startTime: null, endTime: null)]);

    expect(find.text('الجلسة الأولى'), findsOneWidget);
  });

  testWidgets('test_st12_error_shows_the_message_and_retries', (tester) async {
    final repository = await show(
      tester,
      [entry()],
      error: const ApiError(code: ApiError.networkError, message: 'offline'),
    );

    const error = ApiError(code: ApiError.networkError, message: 'offline');
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text(error.localizedMessage(ar)), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsNothing);
    expect(find.byKey(const ValueKey('schedule.entry.1')), findsOneWidget);
  });
}
