import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/notifications/model/notification_target.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/notifications.dart';

import 'notifications_harness.dart';

void main() {
  group('TargetRef.parse', () {
    test('test_sys03_target_parses_kind_and_id', () {
      expect(TargetRef.parse('case:123'), const TargetRef('case', 123));
      expect(TargetRef.parse('diagnosis:7'), const TargetRef('diagnosis', 7));
      expect(TargetRef.parse(' ticket:4 '), const TargetRef('ticket', 4));
    });

    test('test_sys03_target_without_kind_or_number_is_none', () {
      for (final value in [null, '', 'case', 'case:', ':12', 'case:abc', 'case:-1', 'a:b:c']) {
        expect(TargetRef.parse(value), isNull, reason: '$value');
      }
    });

    test('test_sys03_target_from_api_model', () {
      expect(
        TargetRef.fromApi(const NotificationTarget(kind: 'referral', objectId: 9)),
        const TargetRef('referral', 9),
      );
      expect(TargetRef.fromApi(null), isNull);
      expect(const TargetRef('case', 1).encoded, 'case:1');
    });
  });

  group('notificationTargetLocation', () {
    test('test_us24_student_target_routes_for_each_type', () {
      String? at(String kind) => notificationTargetLocation(Role.student, TargetRef(kind, 12));
      expect(at('diagnosis'), '${StudentRoutes.patients}/diagnoses/12');
      expect(at('case'), '${StudentRoutes.workCards}/cases/12');
      expect(at('referral'), '${StudentRoutes.patients}/referrals/12');
      expect(at('patient'), '${StudentRoutes.patients}/12');
      expect(at('chair'), StudentRoutes.schedule);
      // Students get no ticket notifications: the list stays open.
      expect(at('ticket'), isNull);
    });

    test('test_us24_supervisor_target_routes_for_each_type', () {
      String? at(String kind) => notificationTargetLocation(Role.supervisor, TargetRef(kind, 5));
      expect(at('diagnosis'), '${SupervisorRoutes.approvals}/diagnoses/5');
      expect(at('case'), '${SupervisorRoutes.approvals}/cases/5');
      expect(at('referral'), '${SupervisorRoutes.referrals}/5');
      expect(at('patient'), '${SupervisorRoutes.referrals}/patients/5');
      expect(at('ticket'), '${SupervisorRoutes.clinicToday}/tickets/5');
      expect(at('chair'), SupervisorRoutes.clinicToday);
    });

    test('test_us24_technician_target_routes_for_each_type', () {
      String? at(String kind) => notificationTargetLocation(Role.technician, TargetRef(kind, 3));
      expect(at('ticket'), '${MaintenanceRoutes.tickets}/3');
      for (final kind in ['diagnosis', 'case', 'referral', 'patient', 'chair']) {
        expect(at(kind), isNull, reason: kind);
      }
    });

    test('test_us24_unknown_kind_no_target_or_no_role_has_no_location', () {
      expect(notificationTargetLocation(Role.student, const TargetRef('lab', 1)), isNull);
      expect(notificationTargetLocation(Role.student, null), isNull);
      expect(notificationTargetLocation(null, const TargetRef('case', 1)), isNull);
      expect(notificationTargetLocation(Role.reception, const TargetRef('case', 1)), isNull);
    });

    test('test_us24_notifications_tab_of_each_role', () {
      expect(notificationsTabOf(Role.student), StudentRoutes.notifications);
      expect(notificationsTabOf(Role.supervisor), SupervisorRoutes.notifications);
      expect(notificationsTabOf(Role.technician), MaintenanceRoutes.notifications);
      expect(notificationsTabOf(Role.dean), isNull);
      expect(notificationsTabOf(null), isNull);
    });
  });

  group('NotificationOpener', () {
    late FakeNavigator navigator;
    late NotificationOpener opener;

    setUp(() {
      navigator = FakeNavigator();
      opener = NotificationOpener(navigator);
    });

    test('test_us24_open_goes_to_target_screen', () {
      navigator.known.add('${StudentRoutes.workCards}/cases/123');
      opener.roleChanged(Role.student);
      opener.open('case:123');
      expect(navigator.visited, ['${StudentRoutes.workCards}/cases/123']);
    });

    test('test_us24_open_without_screen_falls_back_to_notifications_tab', () {
      opener.roleChanged(Role.supervisor);
      opener.open('case:123'); // the case screen is not built yet
      opener.open('nonsense');
      opener.open(null);
      expect(navigator.visited, List.filled(3, SupervisorRoutes.notifications));
    });

    test('test_us24_open_before_role_waits_for_the_role', () {
      navigator.known.add('${MaintenanceRoutes.tickets}/4');
      opener.open('ticket:4'); // push tapped while the session is restored
      expect(navigator.visited, isEmpty);
      opener.roleChanged(null);
      expect(navigator.visited, isEmpty);
      opener.roleChanged(Role.technician);
      expect(navigator.visited, ['${MaintenanceRoutes.tickets}/4']);
      opener.roleChanged(Role.student); // opened once only
      expect(navigator.visited, hasLength(1));
    });
  });
}
