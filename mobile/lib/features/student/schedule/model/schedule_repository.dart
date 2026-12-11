import '../../../../core/api/api_client.dart';
import '../../../../shared/models/json_config.dart';
import '../../../../shared/models/scheduling.dart';

/// The student's planned chairs and sessions (ST-12). Every failure is thrown as an
/// `ApiError`.
abstract class ScheduleRepository {
  /// The chairs and sessions for 14 days from [from] (today in Damascus when null), as
  /// `GET schedule/` sends them.
  Future<List<ScheduleEntry>> load({DateTime? from});
}

/// [ScheduleRepository] on `GET schedule/?date=`.
class ApiScheduleRepository implements ScheduleRepository {
  ApiScheduleRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ScheduleEntry>> load({DateTime? from}) async {
    final body = await _api.get(
      'schedule/',
      query: from == null ? null : {'date': const DateOnlyConverter().toJson(from)},
    );
    return [
      for (final item in (body as List<Object?>?) ?? const <Object?>[])
        ScheduleEntry.fromJson(item! as Map<String, dynamic>),
    ];
  }
}
