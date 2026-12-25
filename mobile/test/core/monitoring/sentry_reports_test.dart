import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/monitoring/sentry_reports.dart';

const _dsn = 'https://key@errors.example.invalid/1';
const _secret = 'SECRET-PERSONAL-DATA';

/// Keeps what would be sent.
class _KeptTransport implements Transport {
  final sent = <String>[];

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    final bytes = await envelope.envelopeStream(SentryOptions(dsn: _dsn)).expand((b) => b).toList();
    sent.add(utf8.decode(bytes));
    return envelope.header.eventId;
  }
}

void main() {
  group('configureErrorReports', () {
    final options = SentryFlutterOptions(dsn: 'https://other@errors.example.invalid/2');
    setUpAll(() => configureErrorReports(options, dsn: _dsn, environment: 'staging'));

    test('uses the DSN, the environment and the filter', () {
      expect(options.dsn, _dsn);
      expect(options.environment, 'staging');
      expect(options.beforeSend, scrubEvent);
    });

    test('the native SDK, whose events skip the filter, is off', () {
      expect(options.autoInitializeNativeSdk, isFalse);
      expect(options.enableNativeCrashHandling, isFalse);
      expect(options.enableAutoNativeBreadcrumbs, isFalse);
      expect(options.enableAutoSessionTracking, isFalse);
    });

    test('reports do not go through the native SDK, which would drop them', () {
      expect(options.transport.runtimeType, SentryOptions().transport.runtimeType);
    });

    test('nothing but errors is collected', () {
      expect(options.maxBreadcrumbs, 0);
      expect(options.attachScreenshot, isFalse);
      expect(options.attachViewHierarchy, isFalse);
      expect(options.sendDefaultPii, isFalse);
      expect(options.sendClientReports, isFalse);
      expect(options.isTracingEnabled(), isFalse);
    });
  });

  group('with the real Sentry', () {
    late _KeptTransport transport;

    setUp(() async {
      transport = _KeptTransport();
      await Sentry.init(
        (options) => options
          ..dsn = _dsn
          ..environment = 'staging'
          ..beforeSend = scrubEvent
          ..transport = transport,
      );
      await Sentry.configureScope((scope) async {
        await scope.setUser(SentryUser(id: '7', username: _secret, ipAddress: '10.0.0.1'));
        await scope.setTag('patient', _secret);
        await scope.setContexts('patient', {'name': _secret});
        await scope.addBreadcrumb(Breadcrumb(message: _secret));
      });
    });
    tearDown(Sentry.close);

    test('an error is sent with its place in the code and no personal data', () async {
      try {
        throw const ApiError(
          code: 'server_error',
          message: _secret,
          details: {'phone': _secret},
          statusCode: 500,
        );
      } on ApiError catch (error, stackTrace) {
        await Sentry.captureException(
          error,
          stackTrace: stackTrace,
          hint: Hint()..attachments.add(SentryAttachment.fromIntList([1], '$_secret.txt')),
        );
      }

      final report = transport.sent.single;
      expect(report, contains('ApiError(500 server_error)'));
      expect(report, contains('sentry_reports_test.dart'));
      expect(report, contains('"environment":"staging"'));
      expect(report, isNot(contains(_secret)));
      expect(report, isNot(contains('10.0.0.1')));
    });

    test('the message of any other error is left out', () async {
      await Sentry.captureException(const FormatException(_secret, _secret));

      expect(transport.sent.single, contains('FormatException'));
      expect(transport.sent.single, isNot(contains(_secret)));
    });

    test('an error known only by its text is named without it', () async {
      await Sentry.captureException('Bad state: $_secret');

      expect(transport.sent.single, contains('"type":"UncaughtError","value":"[removed]"'));
      expect(transport.sent.single, isNot(contains(_secret)));
    });

    test('a message without an error is not sent', () async {
      await Sentry.captureMessage(_secret);

      expect(transport.sent, isEmpty);
    });
  });
}
