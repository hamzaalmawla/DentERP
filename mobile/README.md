# SPU Dental mobile app

The Flutter app for students, supervisors and maintenance staff (System Design section 10).
Android and iOS only. Package id `sy.edu.spu.spu_dental`; the display name is "SPU Dental" for now
(to be confirmed by the faculty). Arabic, right to left, is the default language.

## Requirements

- Flutter **3.50.2** (stable, Dart 3.14.2), the version CI uses; `pubspec.yaml` requires exactly it.
- For running on a device: Android Studio with an Android SDK and an emulator, or Xcode on macOS.
  Analysis and tests need neither.

## First run

```bash
cd mobile
dart run tool/merge_arb.dart   # l10n/**/*_ar.arb + *_en.arb -> lib/l10n/app_ar.arb, app_en.arb
flutter pub get                # also runs gen-l10n (pubspec: generate: true)
flutter gen-l10n               # lib/l10n/app_localizations*.dart
flutter run                    # on a running emulator or a connected phone
```

`lib/l10n/` is generated and gitignored. Run the merge again after changing any ARB fragment
(`flutter pub get` fails while `lib/l10n/` does not exist, so merge first on a fresh clone).

## Checks (the same as CI, `.github/workflows/mobile-ci.yml`)

```bash
dart run tool/merge_arb.dart && flutter pub get && flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs   # freezed, json_serializable, drift
flutter analyze                                            # fails on any issue; covers packages/ too
flutter test
flutter test packages/nanopix_bridge_client/test           # the local package
```

`test/tool/directional_layout_test.dart` fails when `lib/` uses `EdgeInsets.only`,
`EdgeInsets.fromLTRB`, `Alignment.centerLeft`-style values, `BorderRadius.only` or
`TextAlign.left/right`: use the `...Directional` forms and `start` / `end` so right-to-left works.
A line that must not mirror is marked `// directional-ok` with the reason.

## Layout

```
lib/
  main.dart, app.dart   entry point and the root MaterialApp (Arabic default)
  core/                 API client, auth, router, theme, error mapping, offline storage
  shared/               widgets and models used by every role
  features/<area>/<feature>/{model,viewmodel,view}/   MVVM, see lib/features/README.md
l10n/<area>/<feature>/<feature>_ar.arb, _en.arb       the strings of each feature
tool/merge_arb.dart     merges the fragments; fails on a duplicate key, a key missing in one
                        language, or a fragment without its partner
test/                   mirrors lib/; test/tool/ tests the tools
packages/nanopix_bridge_client/   client of the X-ray sensor bridge, with its own tests and README
```

## Packages

Every package is pinned to an exact version in `pubspec.yaml` (and locked in `pubspec.lock`):
the System Design section 3 list plus their companions (`freezed_annotation`, `json_annotation`,
`drift_dev`, `build_runner`, `flutter_lints`, and `material_ui`, where Flutter 3.47+ keeps the
Material widgets and their localizations). A new package is its own task with an ADR in `tri/adr/`.

`firebase_core` is a direct dependency only to start Firebase for push (ADR-39VTCYPDJDZPM).
`packages/nanopix_bridge_client` is a local package (ADR-C5SVB6GZV3TAM); `features/sensor/` uses it
(P2.10).

## Error reports

Off by default. A build made with `--dart-define=SENTRY_DSN=<the project's DSN>` reports the errors
nothing in the app catches to Sentry (`lib/core/monitoring/`, ADR-B1MV69Z2CRVTJ): the kind of the
error and its place in the code, never its message, a patient or a user. The Sentry project is to be
confirmed.

## Push notifications

Push is off by default: a normal `flutter run` or `flutter build` never starts Firebase and
registers no device. A push build needs two things:

1. **The Firebase file (to be confirmed: the Firebase project is not created yet).** A person with
   access to the faculty's Firebase project adds an Android app with package id
   `sy.edu.spu.spu_dental`, downloads `google-services.json` and puts it at
   `mobile/android/app/google-services.json`. The file is gitignored and never committed (for CI
   or a release build it comes from a secret). The Google services Gradle plugin is applied only
   when the file is there, so builds without it keep working. iOS (`GoogleService-Info.plist`,
   APNs key) is not set up yet.
2. **The build flag.**

   ```bash
   flutter run --dart-define=PUSH_ENABLED=true
   flutter build apk --dart-define=PUSH_ENABLED=true
   ```

At startup `lib/core/startup/push_startup.dart` calls `Firebase.initializeApp()`. If it fails
(no file, a wrong file, no Google Play services on the device) the app logs
`Push is off: Firebase did not start` and starts normally without push. After login the profile
feature sends the FCM token to `POST /me/devices/`. For the server to send pushes, set
`FIREBASE_CREDENTIALS_FILE` on the backend to a service-account key of the same Firebase project
(`deploy/.env.example`).
