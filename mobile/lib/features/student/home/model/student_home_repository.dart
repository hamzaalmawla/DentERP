import '../../../../core/api/api_client.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/notifications.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/models/workcards.dart';

/// What the student home is built from (ST-02 has no endpoint of its own; each read comes
/// from an endpoint tested under its own requirement). Every failure is thrown as an
/// `ApiError`.
abstract class StudentHomeRepository {
  /// Notifications read for the home: the latest shown, and the "diagnosis returned"
  /// ones among them checked.
  static const int notificationsScanned = 20;

  /// `GET schedule/`: my chairs and sessions from today (ST-12).
  Future<List<ScheduleEntry>> todaySchedule();

  /// `GET workcards/`, then `GET workcards/{id}/` for each: my cards with their cases and
  /// steps (ST-07).
  Future<List<WorkCardDetail>> workCards();

  /// `GET notifications/?page=1`: my latest notifications and the unread count (SYS-07).
  Future<NotificationPage> latestNotifications();

  /// `GET diagnoses/{id}/`: one of my diagnoses as it is now (ST-06).
  Future<Diagnosis> diagnosis(int id);

  /// `GET patients/{id}/`: the details of one of my patients (ST-04).
  Future<Patient> patient(int id);
}

/// [StudentHomeRepository] on the API.
class ApiStudentHomeRepository implements StudentHomeRepository {
  ApiStudentHomeRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ScheduleEntry>> todaySchedule() async =>
      _list(await _api.get('schedule/'), ScheduleEntry.fromJson);

  @override
  Future<List<WorkCardDetail>> workCards() async {
    final cards = _list(
      await _api.get('workcards/'),
      WorkCardListItem.fromJson,
    );
    return Future.wait([
      for (final item in cards)
        _api
            .get('workcards/${item.card.id}/')
            .then(
              (body) => WorkCardDetail.fromJson(body! as Map<String, dynamic>),
            ),
    ]);
  }

  @override
  Future<NotificationPage> latestNotifications() async =>
      NotificationPage.fromJson(
        (await _api.get(
              'notifications/',
              query: const <String, Object?>{
                'page': 1,
                'page_size': StudentHomeRepository.notificationsScanned,
              },
            ))!
            as Map<String, dynamic>,
      );

  @override
  Future<Diagnosis> diagnosis(int id) async => Diagnosis.fromJson(
    (await _api.get('diagnoses/$id/'))! as Map<String, dynamic>,
  );

  @override
  Future<Patient> patient(int id) async => PatientRecord.fromJson(
    (await _api.get('patients/$id/'))! as Map<String, dynamic>,
  ).patient;

  static List<T> _list<T>(
    Object? body,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      fromJson(item! as Map<String, dynamic>),
  ];
}
