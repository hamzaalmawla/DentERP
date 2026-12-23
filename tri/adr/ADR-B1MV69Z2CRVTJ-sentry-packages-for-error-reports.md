# ADR-B1MV69Z2CRVTJ: Sentry packages for error reports

- Status: Accepted (reviewed by Zainab on 2026-12-23, with point 7 added; see "Review")
- Date: 2026-12-23

## Context

System Design section 3 names Sentry for error tracking and section 12 wants it for the backend
and the app. Neither has the package (docs/decisions.md, P0.1 point 6: "added with the staging
deployment"). The system holds medical records, so a report must never carry a patient's or a
user's data.

T-1BT04Q4JRY7NP wrote the parts that need no package: `scrub_event` and `start_error_reports` in
`backend/apps/core/infrastructure/error_reports.py`, and `startErrorReports` and
`describeErrorForReport` in `mobile/lib/core/monitoring/error_reports.dart`.

## Decision

1. `sentry-sdk==3.1.0` is added to `backend/pyproject.toml`, and `sentry_flutter: 10.9.0` to
   `mobile/pubspec.yaml`: the latest versions on 2026-12-23. Both are pinned exactly.
2. Sentry starts only when `SENTRY_DSN` is set (backend: environment; app:
   `--dart-define=SENTRY_DSN`). Without it no Sentry code runs.
3. Every backend event passes `scrub_event`, a list of allowed fields. The app sends the text of
   `describeErrorForReport` and the stack trace, never an exception's message, and no
   screenshots, breadcrumbs, user or performance data.
4. Only the monitoring modules and the start files (backend settings, `main.dart`) import Sentry.
5. A person creates the Sentry project and sets the DSN. In the project they also turn on "Prevent
   Storing of IP Addresses": the app's reports come from the phone's own address.
6. `/privacy/` gets a sentence about error reports in the same change that starts Sentry.
7. To keep point 3, the app starts Sentry with `autoInitializeNativeSdk = false`,
   `enableAutoNativeBreadcrumbs = false`, `enableAutoSessionTracking = false` and
   `maxBreadcrumbs = 0`, and a Dart `beforeSend` builds each event from a list of allowed fields,
   with a test like the backend's.

## What was checked

In a throwaway container, `sentry-sdk` 3.1.0 with a transport that sends nothing:
`start_error_reports` started it; an exception, and a failing Django request with personal data in
its address, query, body, headers and user, each gave an event without any of that data. Version 3
no longer has `send_default_pii` and collects by default, so the start options turn each kind off.

`sentry_flutter` was not tried. Its published constraints (Dart 3.12 or later, Flutter 3.44 or
later) fit ours.

## Review

Zainab, 2026-12-23. Accepted with point 7, for these reasons:

- **Android native events do not pass the Dart filter.** In `sentry_flutter` 10.9.0 the plugin's
  native `beforeSend` (`SentryFlutterPlugin.kt`, `setupBeforeSend`) only adds tags.
- **The defaults collect more than point 3 allows.** Native crash handling, native breadcrumbs and
  session tracking are on ([options](https://docs.sentry.io/platforms/dart/guides/flutter/configuration/options/)).
- **Nothing filters what the app's Sentry catches by itself:** `describeErrorForReport` is not an
  event filter like `scrub_event`.

Checked: both versions are the latest stable releases on PyPI and pub.dev; `scrub_event` with the
real `sentry-sdk` 3.1.0 and nothing sent left no personal data in the events.

Not checked: the iOS side, a full dependency lock, the test suites and an Android build.

## To settle when it is wired

- Try point 7's settings: that Dart errors are still sent with the native SDK off.
- Version 3 does not report errors that are only logged (`logger.exception`), for example a
  notification that could not be stored. That needs
  `LoggingIntegration(event_level=logging.ERROR)`; the scrubber already removes the log text.

## Alternatives

- **No error tracking; read the server logs.** Works for the backend, but errors on phones would
  never be seen.
- **A self-hosted Sentry or GlitchTip.** Keeps reports on our server, but is another service to run
  and back up on the one server. The scrubber works with either, since both take a Sentry DSN.
- **Our own endpoint for the app's errors.** More code to write and keep, without grouping or
  alerts.

## Consequences

- Two more packages to upgrade. A major version of `sentry-sdk` can rename the options again: the
  scrubber test must then be repeated against the real library.
- Reports are less detailed: no messages and no variables.

## Reconsideration

Reopen when the faculty does not allow an outside service, or when the reports prove too thin to
find errors.
