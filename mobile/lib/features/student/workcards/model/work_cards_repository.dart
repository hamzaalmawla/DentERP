import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_error.dart';
import '../../../../shared/models/workcards.dart';

/// The student's work cards (ST-07, US-08): `GET workcards/` and `GET workcards/{id}/`.
/// Every failure is thrown as an `ApiError`.
abstract class WorkCardsRepository {
  /// The cards of the current term with their progress. A student gets only their own.
  Future<List<WorkCardListItem>> list();

  /// One card with its progress per case type and every case with its steps and grades.
  Future<WorkCardDetail> detail(int id);
}

/// [WorkCardsRepository] on the API.
class ApiWorkCardsRepository implements WorkCardsRepository {
  ApiWorkCardsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<WorkCardListItem>> list() async {
    final body = await _api.get('workcards/');
    if (body is! List) {
      throw const ApiError(code: ApiError.unknown, message: 'GET /workcards/ sent no list');
    }
    return [for (final item in body) WorkCardListItem.fromJson(item as Map<String, dynamic>)];
  }

  @override
  Future<WorkCardDetail> detail(int id) async {
    final body = await _api.get('workcards/$id/');
    if (body is! Map<String, dynamic>) {
      throw const ApiError(code: ApiError.unknown, message: 'GET /workcards/{id}/ sent no card');
    }
    return WorkCardDetail.fromJson(body);
  }
}
