# SPU Dental mobile app

The Flutter app for students, supervisors and maintenance staff (System Design section 10).
Android, and a web app for the iPhone (iOS 16.4 or later) that is not given to users yet ("Web" below). `ios/` stays for a
possible App Store version later. Package id `sy.edu.spu.spu_dental`; the display name is "SPU Dental" for now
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
flutter analyze                                            # fails on any issue
flutter test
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
```

## Packages

Every package is pinned to an exact version in `pubspec.yaml` (and locked in `pubspec.lock`):
the System Design section 3 list plus their companions (`freezed_annotation`, `json_annotation`,
`drift_dev`, `build_runner`, `flutter_lints`, and `material_ui`, where Flutter 3.47+ keeps the
Material widgets and their localizations). A new package is its own task with an ADR in `tri/adr/`.

`firebase_core` is a direct dependency only to start Firebase for push (ADR-39VTCYPDJDZPM).

The X-ray sensor images (`features/sensor/`) come from the server like everything else; the app does
not talk to the clinic's PC.

## Web

The iPhone gets the app as a web app from the same code (docs/decisions.md, 2026-12-25 and 2026-12-29). The
faculty agreed to it on 2026-12-29. It is **not for users yet**: that needs T-BKT4MY9M0X4J0, T-BWF811EGP9SXY
and T-56ZAJAV1SY9N4 (ADR-7ZADWZVWJH4CF).

The login, the drafts and the waiting photos are encrypted before the browser stores them (`lib/core/vault/`). `flutter test`
checks this with a stand-in; Flutter's own Chrome test runner loads no test with this version. After a change of
`browser_vault.dart` run its checks in a real browser: compile them, open a page of `http://localhost` that loads the file, and
read the console, which must end with `PASSED`:

```bash
dart compile js -o vault_check.js test/core/vault/browser_vault_check.dart
```

```bash
flutter build web --release --no-web-resources-cdn --base-href /app/ --dart-define=API_BASE_URL=/api/v1/
```

In Git Bash on Windows run `export MSYS_NO_PATHCONV=1` first, or use PowerShell. The API must be on the same address as
the app. The browser keeps the login only on HTTPS or `localhost`.

- **Nothing comes from another server.** `web/flutter_bootstrap.js` takes the engine and the fonts from our own. A
  character that Readex Pro and Roboto do not have shows as a box.
- **The database** is opened by `web/drift_worker.js` and `web/sqlite3.wasm`. Both are copies out of the locked `drift`
  package: `drift_worker.js` from its root and `sqlite3.wasm` from `extension/devtools/build/`. After a new `drift` version
  copy them again; `test/core/web/web_files_test.dart` fails until they match.
- **How fast it opens:** `node tool/web_speed.mjs` opens `build/web` in Chrome like an iPhone on a slow network, and prints each
  file with its size and time. It needs Node 22, Chrome and openssl. First run `sh ../backend/pack_web_app.sh build/web` (needs
  `brotli`), which the image build does too. Compare only numbers of the same computer, one build after the other. Results and
  what did not help: docs/pwa-trial.md, section 6.
- **Phone or browser:** what differs is in pairs of files, chosen when the app is compiled (`encrypted_database.dart` and
  `browser_database.dart`, `image_bytes_phone.dart` and `image_bytes_browser.dart`). Nothing the browser runs may import
  `dart:io` or `path_provider`; `test/core/web/browser_imports_test.dart` checks it.

## Error reports

Off by default. A build made with `--dart-define=SENTRY_DSN=<the project's DSN>` reports the errors
nothing in the app catches to Sentry (`lib/core/monitoring/`, ADR-B1MV69Z2CRVTJ): the kind of the
error and its place in the code, never its message, a patient or a user. The Sentry project is to be
confirmed.

## Push notifications

Push is off by default: a normal `flutter run` or `flutter build` never starts Firebase and
registers no device. A push build needs two things:

1. **The Firebase file.** The Firebase project is `sy-edu-spu-spu-dental`, with the Android app
   `sy.edu.spu.spu_dental` in it (since 11 December 2026). A person with access to it downloads
   `google-services.json` and puts it at
   `mobile/android/app/google-services.json`. The file is gitignored and never committed (for CI
   or a release build it comes from a secret). The Google services Gradle plugin is applied only
   when the file is there, so builds without it keep working. iOS (`GoogleService-Info.plist`,
   APNs key) is not set up. The project also has a web app and a web push key for the
   iPhone web app, which T-56ZAJAV1SY9N4 will use.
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
