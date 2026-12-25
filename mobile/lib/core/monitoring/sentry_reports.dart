import 'package:sentry_flutter/sentry_flutter.dart';

import 'error_reports.dart';

/// The Sentry project of this build (`--dart-define=SENTRY_DSN=...`). Empty: no error reports.
const String errorReportsDsn = String.fromEnvironment('SENTRY_DSN');

/// Starts Sentry for the errors nothing in the app catches (ADR-B1MV69Z2CRVTJ).
Future<void> startSentry(String dsn, {required String environment}) => SentryFlutter.init(
  (options) => configureErrorReports(options, dsn: dsn, environment: environment),
);

/// Errors only, built by [scrubEvent]; everything Sentry collects by itself is off.
void configureErrorReports(
  SentryFlutterOptions options, {
  required String dsn,
  required String environment,
}) {
  options
    ..dsn = dsn
    ..environment = environment
    ..beforeSend = scrubEvent
    ..beforeSendTransaction = ((_, _) => null)
    ..beforeSendFeedback = ((_, _) => null)
    ..beforeSendLog = ((_, _) => null)
    ..beforeSendMetric = ((_, _) => null)
    // Events of the Android and iOS SDKs do not pass beforeSend, so those SDKs stay off.
    ..autoInitializeNativeSdk = false
    ..enableNativeCrashHandling = false
    ..enableAutoNativeBreadcrumbs = false
    ..enableAutoSessionTracking = false
    ..anrEnabled = false
    ..enableAppHangTracking = false
    ..enableWatchdogTerminationTracking = false
    ..enableNdkScopeSync = false
    ..enableScopeSync = false
    // With a native SDK in the app, sentry_flutter hands every report to it, and one that is
    // off drops them. The transport of new options is the "not chosen yet" one, for which
    // Sentry takes its own HTTP transport.
    ..transport = SentryOptions().transport
    ..maxBreadcrumbs = 0
    ..enablePrintBreadcrumbs = false
    ..enableUserInteractionBreadcrumbs = false
    ..enableUserInteractionTracing = false
    ..enableAutoPerformanceTracing = false
    ..enableFramesTracking = false
    ..attachScreenshot = false
    ..attachViewHierarchy = false
    ..captureFailedRequests = false
    ..sendClientReports = false
    ..sendDefaultPii = false;
}

/// Sentry's `beforeSend`: a new event with only the allowed fields, so a field a later
/// version adds is left out. An event without an error, such as a message, is not sent.
SentryEvent? scrubEvent(SentryEvent event, Hint hint) {
  hint
    ..attachments.clear()
    ..screenshot = null
    ..viewHierarchy = null;
  final exceptions = event.exceptions ?? const <SentryException>[];
  if (exceptions.isEmpty) return null;
  final system = event.contexts.operatingSystem;
  return SentryEvent(
    eventId: event.eventId,
    timestamp: event.timestamp,
    platform: event.platform,
    level: event.level,
    environment: event.environment,
    release: event.release,
    dist: event.dist,
    sdk: event.sdk,
    exceptions: [for (final exception in exceptions) _scrubException(exception)],
    contexts: Contexts(
      operatingSystem: system == null
          ? null
          : SentryOperatingSystem(name: system.name, version: system.version),
    ),
  );
}

SentryException _scrubException(SentryException exception) {
  final error = exception.throwable as Object?;
  final mechanism = exception.mechanism;
  final stackTrace = exception.stackTrace;
  // Errors in a timer reach Sentry as their text only, without the error itself.
  final textOnly = error == null || error is String;
  return SentryException(
    type: textOnly ? 'UncaughtError' : exception.type,
    value: textOnly ? '[removed]' : describeErrorForReport(error),
    mechanism: mechanism == null
        ? null
        : Mechanism(type: mechanism.type, handled: mechanism.handled),
    stackTrace: stackTrace == null
        ? null
        : SentryStackTrace(
            frames: [
              for (final frame in stackTrace.frames)
                SentryStackFrame(
                  absPath: frame.absPath,
                  fileName: frame.fileName,
                  function: frame.function,
                  module: frame.module,
                  package: frame.package,
                  lineNo: frame.lineNo,
                  colNo: frame.colNo,
                  inApp: frame.inApp,
                  platform: frame.platform,
                  instructionAddr: frame.instructionAddr,
                ),
            ],
          ),
  );
}
