import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';

void main() {
  final request = RequestOptions(path: 'steps/1/submit/');

  DioException badResponse(int status, Object? body) => DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response<Object?>(requestOptions: request, statusCode: status, data: body),
  );

  test('reads the backend error format', () {
    final error = ApiError.fromDioException(
      badResponse(400, {
        'code': 'step_out_of_order',
        'message': 'Finish the earlier steps first.',
        'details': {'step': 3},
      }),
    );

    expect(error.code, 'step_out_of_order');
    expect(error.message, 'Finish the earlier steps first.');
    expect(error.details, {'step': 3});
    expect(error.statusCode, 400);
  });

  test('a body without the error format gets the app codes', () {
    expect(ApiError.fromDioException(badResponse(502, '<html>')).code, ApiError.serverError);
    expect(ApiError.fromDioException(badResponse(418, null)).code, ApiError.unknown);
    expect(
      ApiError.fromDioException(DioException.connectionError(requestOptions: request, reason: 'x'))
          .code,
      ApiError.networkError,
    );
    expect(
      ApiError.fromDioException(
        DioException.receiveTimeout(timeout: Duration.zero, requestOptions: request),
      ).code,
      ApiError.timeout,
    );
    expect(
      ApiError.fromDioException(DioException.requestCancelled(requestOptions: request, reason: 1))
          .code,
      ApiError.cancelled,
    );
  });

  test('missing message and details are empty', () {
    final error = ApiError.fromDioException(badResponse(404, {'code': 'not_found'}));
    expect(error.code, 'not_found');
    expect(error.message, isEmpty);
    expect(error.details, isEmpty);
  });
}
