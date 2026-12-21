import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/student/home/model/student_home.dart';

import 'student_home_fixtures.dart';

void main() {
  StudentHome build({
    List<Object> schedule = const [],
    List<Object> cards = const [],
    List<Object> diagnoses = const [],
    List<Object> notifications = const [],
  }) => buildStudentHome(
    schedule: schedule.cast(),
    cards: cards.cast(),
    diagnoses: diagnoses.cast(),
    notifications: notificationPage(notifications.cast()),
    today: today,
  );

  test('test_st02_today_keeps_only_todays_sessions_in_time_order', () {
    final home = build(
      schedule: [
        entry(assignmentId: 1, sessionId: 2, startTime: '10:30:00'),
        entry(assignmentId: 2, day: '2026-12-15'),
        entry(assignmentId: 3, startTime: '08:00:00'),
      ],
    );

    expect(home.today.map((e) => e.assignmentId), [3, 1]);
  });

  test('test_st02_returned_and_submitted_steps_of_open_cases', () {
    final home = build(
      cards: [
        card(
          cases: [
            caseJson(
              id: 21,
              steps: [
                stepJson(id: 1, status: 'approved'),
                stepJson(
                  id: 2,
                  order: 2,
                  status: 'returned',
                  comment: 'الصورة غير واضحة',
                  returnedAt: '2026-12-12T09:00:00Z',
                ),
                stepJson(
                  id: 3,
                  order: 3,
                  status: 'submitted',
                  submittedAt: '2026-12-13T08:00:00Z',
                ),
                stepJson(id: 4, order: 4),
              ],
            ),
            caseJson(
              id: 22,
              status: 'cancelled',
              steps: [stepJson(id: 5, caseId: 22, status: 'returned')],
            ),
          ],
        ),
      ],
    );

    final returned = home.returned.single;
    expect(returned.kind, HomeWorkKind.step);
    expect(returned.id, 2);
    expect(returned.caseId, 21);
    expect(returned.stepOrder, 2);
    expect(returned.tooth, 11);
    expect(returned.comment, 'الصورة غير واضحة');
    expect(returned.patientId, 30);
    expect(home.waiting.single.id, 3);
  });

  test('test_st02_diagnoses_returned_to_fix_or_resubmitted', () {
    final home = build(
      diagnoses: [
        diagnosis(),
        diagnosis(id: 2, status: 'submitted', patientId: 52),
        diagnosis(id: 3, status: 'approved'),
      ],
    );

    final returned = home.returned.single;
    expect(returned.kind, HomeWorkKind.diagnosis);
    expect(returned.id, 1);
    expect(returned.comment, 'أكمل السوابق المرضية');
    expect(home.waiting.single.id, 2);
    expect(home.waiting.single.patientId, 52);
  });

  test(
    'test_st02_returned_items_oldest_first_steps_and_diagnoses_together',
    () {
      final home = build(
        cards: [
          card(
            cases: [
              caseJson(
                id: 21,
                steps: [
                  stepJson(
                    id: 2,
                    status: 'returned',
                    returnedAt: '2026-12-12T09:00:00Z',
                  ),
                  stepJson(
                    id: 3,
                    order: 2,
                    status: 'returned',
                    returnedAt: '2026-12-10T09:00:00Z',
                  ),
                ],
              ),
            ],
          ),
        ],
        diagnoses: [diagnosis(returnedAt: '2026-12-11T09:00:00Z')],
      );

      expect(home.returned.map((i) => '${i.kind.name}:${i.id}'), [
        'step:3',
        'diagnosis:1',
        'step:2',
      ]);
    },
  );

  test('test_st02_diagnoses_to_check_come_from_returned_notifications', () {
    final ids = returnedDiagnosisIds([
      notification(),
      diagnosisReturned(id: 2, diagnosisId: 7),
      diagnosisReturned(id: 3, diagnosisId: 4),
      diagnosisReturned(id: 4, diagnosisId: 7),
      notification(id: 5, type: 'diagnosis_returned', targetKind: null),
    ]);

    expect(ids, [7, 4]);
  });

  test('test_st02_latest_notifications_and_unread_count', () {
    final home = build(
      notifications: [
        for (var id = 1; id <= 8; id++)
          notification(
            id: id,
            readAt: id.isEven ? '2026-12-13T11:00:00Z' : null,
          ),
      ],
    );

    expect(home.notifications.map((n) => n.id), [1, 2, 3, 4, 5]);
    expect(home.unreadCount, 4);
  });

  test('test_st02_patients_named_on_their_items', () {
    final home = build(diagnoses: [diagnosis()]).withPatients({51: patient()});

    expect(home.returned.single.patientName, 'سامر الخطيب');
    expect(home.returned.single.patientFileNo, '2026-0051');
    expect(home.patientIds, {51});
  });

  test('test_st02_empty_when_nothing_today_waits_or_was_sent', () {
    expect(build().isEmpty, isTrue);
    expect(build(schedule: [entry()]).isEmpty, isFalse);
    expect(build(notifications: [notification()]).isEmpty, isFalse);
  });
}
