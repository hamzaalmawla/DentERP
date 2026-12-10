import 'package:dio/dio.dart';

/// An error from the API, in the backend's error format (design section 7):
/// `{"code": "step_out_of_order", "message": "…", "details": {…}}`.
///
/// Failures without such a body get one of the app's own codes ([networkError], [timeout],
/// [serverError], [cancelled], [unknown]). Show [code] to the user through
/// `apiErrorMessageFor`, never [message] (the server's text, kept for logs).
class ApiError implements Exception {
  const ApiError({
    required this.code,
    this.message = '',
    this.details = const <String, Object?>{},
    this.statusCode,
  });

  /// Built from a failed dio request.
  factory ApiError.fromDioException(DioException exception) {
    final error = exception.error;
    if (error is ApiError) return error;

    final response = exception.response;
    final statusCode = response?.statusCode;
    final body = response?.data;
    if (body is Map && body['code'] is String) {
      final details = body['details'];
      final message = body['message'];
      return ApiError(
        code: body['code'] as String,
        message: message is String ? message : '',
        details: details is Map
            ? Map<String, Object?>.unmodifiable(details.map((k, v) => MapEntry('$k', v)))
            : const <String, Object?>{},
        statusCode: statusCode,
      );
    }

    final code = switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => timeout,
      DioExceptionType.connectionError => networkError,
      DioExceptionType.cancel => cancelled,
      DioExceptionType.badResponse when statusCode != null && statusCode >= 500 => serverError,
      _ => unknown,
    };
    return ApiError(code: code, message: exception.message ?? '', statusCode: statusCode);
  }

  /// No connection to the server.
  static const String networkError = 'network_error';

  /// The server did not answer in time.
  static const String timeout = 'timeout';

  /// A 5xx answer without the error format.
  static const String serverError = 'server_error';

  /// The request was cancelled by the app.
  static const String cancelled = 'cancelled';

  /// Anything else; shown with the generic message.
  static const String unknown = 'unknown';

  final String code;
  final String message;
  final Map<String, Object?> details;

  /// The HTTP status, when the server answered.
  final int? statusCode;

  @override
  String toString() => 'ApiError($statusCode $code: $message)';
}
