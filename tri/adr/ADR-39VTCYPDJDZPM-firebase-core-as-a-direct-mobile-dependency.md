# ADR-39VTCYPDJDZPM: firebase_core as a direct mobile dependency

- Status: Accepted (approved 2026-12-11, before P2.2d was claimed)
- Date: 2026-12-11

## Context

System Design section 3 lists `firebase_messaging` for push, and the app already depends on it
(17.1.0). FCM only works after `Firebase.initializeApp()`, which belongs to `firebase_core`.
`firebase_core` is in `mobile/pubspec.lock` today (5.2.0), but only as a transitive dependency of
`firebase_messaging`. Dart's lints (`depend_on_referenced_packages`) and the project rule that every
package is pinned exactly in `pubspec.yaml` mean the app cannot import it without declaring it.

P2.2c (T-E67W4NTZERG0J) added push-token registration (`POST /me/devices/`) behind
`--dart-define=PUSH_ENABLED=true`, but nothing initializes Firebase, so push stays off. The
backend already sends pushes through firebase-admin when `FIREBASE_CREDENTIALS_FILE` is set. The
Firebase project does not exist yet (to be confirmed), so its files (`google-services.json`,
`GoogleService-Info.plist`) come later, from a person.

## Decision

1. `firebase_core` becomes a direct dependency in `mobile/pubspec.yaml`, pinned exactly to the
   version already locked (`5.2.0`). The lock file's resolution does not change.
2. Only `mobile/lib/main.dart` (or one startup helper it calls) imports `firebase_core`. Features
   keep reaching push through the `PushTokenSource` port.
3. `Firebase.initializeApp()` runs at startup only when the build has
   `--dart-define=PUSH_ENABLED=true`. Any error from it is caught and logged; the app starts
   anyway, with push off.
4. Firebase is configured from the platform files (`google-services.json` through the Google
   services Gradle plugin on Android), not from a generated `firebase_options.dart`, so no
   project keys are in Dart code. The Firebase files are never committed; `.gitignore` lists them.
5. The Google services Gradle plugin is added to `mobile/android` and applied only when
   `android/app/google-services.json` exists, so builds without the file keep working.

## Alternatives

- **Keep importing `firebase_core` transitively.** Rejected: it breaks the lint rule and the
  exact-pin rule, and a `firebase_messaging` upgrade could move it silently.
- **FlutterFire CLI and a generated `firebase_options.dart`.** Rejected for now: it needs the
  Firebase project and the CLI on every developer machine, and it puts project keys in the
  repository. It can be revisited when iOS is built.
- **No push in Release 1.** Rejected: SRS SYS-03 and the notifications design need it, and the
  backend side is done.

## Consequences

- One more package to keep in step with `firebase_messaging`: they are upgraded together.
- Builds without `PUSH_ENABLED` behave exactly as now; tests do not need Firebase.
- A push-enabled build needs a person to add `google-services.json` first (mobile/README.md).
- iOS push (APNs key, `GoogleService-Info.plist`) stays out of scope until an iOS build is made.

## Reconsideration

Reopen when the Firebase project exists and the team wants generated options (FlutterFire CLI),
when iOS builds start, or when a `firebase_messaging` upgrade needs a `firebase_core` that does
not match this pin.
