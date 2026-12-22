import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../api/api_error.dart';

/// Starts error reports (Sentry) when the build has a [dsn]. Returns whether they started.
///
/// Without a DSN [initialize] is never called, so nothing leaves the phone. A failure is logged,
/// without the DSN, and never stops the app.
Future<bool> startErrorReports({
  required String dsn,
  required Future<void> Function(String dsn) initialize,
  void Function(String message)? log,
}) async {
  final value = dsn.trim();
  if (value.isEmpty) return false;
  try {
    await initialize(value);
    return true;
  } on Object catch (error) {
    (log ?? debugPrint)('Error reports are off: Sentry did not start (${error.runtimeType}).');
    return false;
  }
}

final _errorCode = RegExp(r'^[a-z][a-z0-9_]{0,63}$');

/// The only text about [error] that may leave the phone: its type and, for a failed request,
/// the HTTP status and the API's error code.
///
/// Messages are never included: they can hold a patient's name, a phone number, an address with
/// a search in it, or the server's answer.
String describeErrorForReport(Object error) {
  switch (error) {
    case ApiError(:final code, :final statusCode):
      final safeCode = _errorCode.hasMatch(code) ? code : ApiError.unknown;
      return 'ApiError(${statusCode ?? '-'} $safeCode)';
    case DioException(:final type, :final response):
      return 'DioException(${response?.statusCode ?? '-'} ${type.name})';
    default:
      return '${error.runtimeType}';
  }
}
