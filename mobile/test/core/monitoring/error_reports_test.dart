import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/monitoring/error_reports.dart';

const _dsn = 'https://key@errors.example.invalid/1';
const _secret = 'SECRET-PERSONAL-DATA';

void main() {
  group('startErrorReports', () {
    for (final dsn in ['', '  ']) {
      test('without a DSN ("$dsn") nothing is called', () async {
        final calls = <String>[];
        final started = await startErrorReports(dsn: dsn, initialize: (dsn) async => calls.add(dsn));
        expect(started, isFalse);
        expect(calls, isEmpty);
      });
    }

    test('with a DSN it starts once', () async {
      final calls = <String>[];
      final started = await startErrorReports(dsn: _dsn, initialize: (dsn) async => calls.add(dsn));
      expect(started, isTrue);
      expect(calls, [_dsn]);
    });

    test('a failure is logged without the DSN and does not stop the app', () async {
      final logs = <String>[];
      final started = await startErrorReports(
        dsn: _dsn,
        initialize: (dsn) => throw ArgumentError('bad dsn $dsn'),
        log: logs.add,
      );
      expect(started, isFalse);
      expect(logs.single, contains('ArgumentError'));
      expect(logs.single, isNot(contains(_dsn)));
    });
  });

  group('describeErrorForReport', () {
    final request = RequestOptions(path: '/patients/?search=$_secret');
    final errors = <Object, String>{
      const ApiError(
        code: 'server_error',
        message: _secret,
        details: {'phone': _secret},
        statusCode: 500,
      ): 'ApiError(500 server_error)',
      const ApiError(code: ApiError.networkError): 'ApiError(- network_error)',
      const ApiError(code: _secret, statusCode: 400): 'ApiError(400 unknown)',
      DioException(
        requestOptions: request,
        response: Response<Object?>(requestOptions: request, statusCode: 502, data: _secret),
        type: DioExceptionType.badResponse,
        message: _secret,
      ): 'DioException(502 badResponse)',
      const FormatException(_secret, _secret): 'FormatException',
      StateError(_secret): 'StateError',
      _secret: 'String',
    };
    for (final MapEntry(key: error, value: expected) in errors.entries) {
      test('${error.runtimeType} becomes "$expected"', () {
        expect(describeErrorForReport(error), expected);
      });
    }
  });
}
