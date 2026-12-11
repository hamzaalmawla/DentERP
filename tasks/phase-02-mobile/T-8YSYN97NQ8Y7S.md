# T-8YSYN97NQ8Y7S: P2.2d Firebase setup for push

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.2

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

SYS-03

## Objective

A build made with `--dart-define=PUSH_ENABLED=true` and a `google-services.json` initializes
Firebase at startup, so the FCM token from P2.2c reaches `POST /me/devices/`. Every other build,
and any build where Firebase fails to start, still starts normally with push off.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [ADR-39VTCYPDJDZPM firebase_core as a direct mobile dependency](../../tri/adr/ADR-39VTCYPDJDZPM-firebase-core-as-a-direct-mobile-dependency.md)
- [System design, section 3 (stack) and section 10 Mobile app design](../../docs/system-design.md)
- [decisions.md, notifications and push entry](../../docs/decisions.md)
- [T-E67W4NTZERG0J P2.2c](T-E67W4NTZERG0J.md): `pushTokenSourceProvider`,
  `FirebasePushTokenSource` (`register()` / `onRegistered`) in `mobile/lib/features/profile/`
- [mobile/README.md](../../mobile/README.md), "Packages"

## In scope

- `firebase_core` as a direct dependency, pinned exactly to `5.2.0` (the version already in
  `pubspec.lock`), as the ADR says.
- A startup helper that calls `Firebase.initializeApp()` only when `PUSH_ENABLED` is true and
  catches and logs any failure; `main.dart` awaits it before `runApp`.
- Android: the Google services Gradle plugin declared in `settings.gradle.kts` and applied in
  `app/build.gradle.kts` only when `app/google-services.json` exists.
- `google-services.json` and `GoogleService-Info.plist` in `mobile/.gitignore`.
- `mobile/README.md`: where the Firebase file goes (to be confirmed: the Firebase project does
  not exist yet; a person creates it and adds the file) and how to build and run with push on.
- Checking that `pushTokenSourceProvider` gives a token once Firebase is initialized (on the
  emulator, when the file exists; otherwise note it as not verified in Evidence).

## Out of scope

- Creating the Firebase project or the backend service-account file (a person does this).
- iOS push: APNs key, `GoogleService-Info.plist` in Xcode, iOS capabilities.
- FlutterFire CLI and a generated `firebase_options.dart` (rejected in the ADR).
- Showing incoming notifications on the phone (`flutter_local_notifications`, foreground and
  background handlers) and the notification list (P2.3c).
- Changes to `features/profile/` (P2.2c owns it; only check it).

## Dependencies

- T-E67W4NTZERG0J

## Blocking decisions

N/A

## Applicable ADRs

- ADR-39VTCYPDJDZPM (firebase_core as a direct mobile dependency); reviewed by the other
  developer before this task is claimed (TEAM.md section 3).

## Expected files

- `tri/adr/ADR-39VTCYPDJDZPM-firebase-core-as-a-direct-mobile-dependency.md`
- `mobile/pubspec.yaml`
- `mobile/pubspec.lock`
- `mobile/lib/main.dart`
- `mobile/lib/core/startup/`
- `mobile/test/core/startup/`
- `mobile/android/settings.gradle.kts`
- `mobile/android/app/build.gradle.kts`
- `mobile/.gitignore`
- `mobile/README.md`

## Implementation steps

1. Tests first for the startup helper (below).
2. Add `firebase_core: 5.2.0` to `pubspec.yaml`; `flutter pub get` must leave its locked version
   unchanged.
3. `lib/core/startup/push_startup.dart`: `Future<bool> startPush({required bool enabled,
   required Future<void> Function() initialize})` returns whether Firebase started; the default
   `initialize` is `Firebase.initializeApp`. `main()` calls `WidgetsFlutterBinding
   .ensureInitialized()`, then `startPush(enabled: const bool.fromEnvironment('PUSH_ENABLED'))`,
   then `runApp` as now.
4. Gradle: declare `com.google.gms.google-services` (latest stable, pinned exactly) with
   `apply false` in `settings.gradle.kts`; apply it in `app/build.gradle.kts` only if
   `google-services.json` exists.
5. `.gitignore` and `mobile/README.md` ("Push notifications": file location, "To be confirmed",
   `flutter run --dart-define=PUSH_ENABLED=true`, backend `FIREBASE_CREDENTIALS_FILE`).
6. With a `google-services.json` available, run on the emulator and check `POST /me/devices/`
   after login; without one, record that this check is pending.

## Required tests

- Push off: `initialize` is never called and the result is false.
- Push on and `initialize` succeeds: called once, result true.
- Push on and `initialize` throws (any error, including `FirebaseException` and
  `PlatformException`): no exception escapes, result false.
- The existing `test/app_test.dart` still passes (the app starts with push off).

## Acceptance criteria

- `firebase_core` is a direct dependency pinned to `5.2.0`; the lock version is unchanged.
- Without `PUSH_ENABLED`, startup never touches Firebase.
- With `PUSH_ENABLED` and no Firebase file, the app still starts (initialization failure is
  caught and logged).
- An Android debug build without `google-services.json` succeeds.
- No Firebase project file or key is committed; both are git-ignored.
- `mobile/README.md` explains where the file goes and how to build and run with push on.
- `flutter analyze` and `flutter test` pass.

## Checks

- `cd mobile && flutter pub get`
- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`
- `cd mobile && flutter build apk --debug`

## Evidence

Structured evidence: `tri/evidence/T-8YSYN97NQ8Y7S-20261211.md` (11 Dec 2026, Flutter 3.50.2).

- `pub-get` (`flutter pub get`): passed. `firebase_core` is locked at 5.2.0 as before; the lock
  file only changes its type from `transitive` to `"direct main"`.
- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed. No new strings: the one
  startup message is a developer log line, not shown to users.
- `analyze` (`flutter analyze`): no issues.
- `test` (`flutter test`): 416 tests passed, including `test/core/startup/push_startup_test.dart`
  (6 tests):
  - push off: Firebase is never initialized;
  - push on: initialized once;
  - push on: a `FirebaseException`, a `PlatformException`, a `StateError` and a synchronous throw
    are caught and logged, and push stays off.
  `test/app_test.dart` still passes (the app starts with push off).
- `build-apk-debug` (`flutter build apk --debug`), with no `google-services.json`: passed. The
  Google services plugin is not applied without the file.
- `push-on-without-firebase-file-starts`: a debug APK built with `--dart-define=PUSH_ENABLED=true`
  and no Firebase file, installed and started on the Android emulator (emulator-5554). Passed: the
  app process stayed up and logged `Push is off: Firebase did not start (PlatformException(...
  Failed to load FirebaseOptions from resource ...))`.

Not verified (needs a person):
- With a real `google-services.json`: the FCM token from `FirebasePushTokenSource`
  (`register()` / `onRegistered`) reaching `POST /me/devices/` after login, and a push from the
  backend with `FIREBASE_CREDENTIALS_FILE`. The Firebase project does not exist yet (to be
  confirmed). Nothing in `features/profile/` needed to change: `pushTokenSourceProvider` already
  uses `FirebasePushTokenSource` under `PUSH_ENABLED`, and it only needs Firebase to be started
  first, which `main.dart` now does.

Notes for integration:
- File outside Expected files: `README.md` (root), one paragraph under the mobile part of
  "Running everything" on `PUSH_ENABLED` and the Firebase file (CLAUDE.md: every new build flag
  goes in the README).
- ADR-39VTCYPDJDZPM is marked Accepted (approved by the developer on 11 Dec 2026, before the
  claim).
- `docs/decisions.md`: no change; the ADR covers the decision.
