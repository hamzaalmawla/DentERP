# T-87JBFKMGQ1V3C: P2.1a Flutter project skeleton, pinned packages and mobile CI

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.1

## Priority

P0

## Risk

High

## Assignee

worker-1

## Requirements

SYS-07, NFR-09

## Objective

`mobile/` holds a Flutter app with every Release 1 package pinned, the feature-first folder layout, per-feature ARB fragments merged by a script, and a mobile CI workflow that runs analyze and test.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `flutter create` for Android and iOS (org `sy.edu.spu`, app name to be confirmed), Dart 3, pinned packages from design section 3: flutter_riverpod, go_router, dio, freezed, json_serializable, build_runner, flutter_secure_storage, drift, image_picker, flutter_image_compress, firebase_messaging, flutter_local_notifications, flutter_localizations, intl, connectivity_plus, mocktail
- Folder layout: `lib/core/`, `lib/shared/`, `lib/features/<area>/<feature>/{model,viewmodel,view}/`, `test/` mirroring `lib/`, `l10n/<area>/<feature>/` ARB fragments
- `tool/merge_arb.dart`: merges every `l10n/**/*_ar.arb` and `*_en.arb` fragment into `lib/l10n/app_ar.arb` / `app_en.arb` (generated, gitignored) and fails on a duplicate key or a key missing in one language; `l10n.yaml` for gen-l10n
- `analysis_options.yaml` with strict lints; a lint that forbids `EdgeInsets.only`/`Alignment.centerLeft`-style non-directional values
- `.github/workflows/mobile-ci.yml`: merge ARB, gen-l10n, build_runner, `flutter analyze`, `flutter test` on changes under `mobile/`
- `mobile/README.md` and the README 'Running everything' section for the app

## Out of scope

- Any screen beyond an empty Arabic RTL login placeholder
- Firebase project files (to be confirmed)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/`
- `.github/workflows/mobile-ci.yml`
- `README.md`

## Implementation steps

1. Create the project, pin packages, add the layout and the merge tool
2. Add the CI workflow and run it on the branch

## Required tests

- merge_arb: merges fragments, fails on duplicate keys, fails on a key missing in Arabic or English
- Widget smoke test: the app starts in Arabic RTL

## Acceptance criteria

- `flutter analyze` and `flutter test` pass locally and in CI
- The app starts on the Android emulator to an empty Arabic RTL screen

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Structured records: `tri/evidence/T-87JBFKMGQ1V3C-20261210.md` (worker-1, Flutter 3.50.2 / Dart 3.14.2, Windows 11).

- `merge-arb` (exit 0): from a deleted `lib/l10n/`, `dart run tool/merge_arb.dart` wrote `lib/l10n/app_ar.arb` and `app_en.arb` from `l10n/app/` and `l10n/auth/login/`, and `flutter gen-l10n` generated `AppLocalizations` (ar, en).
- `analyze` (exit 0): `flutter analyze` reported "No issues found!" with strict-casts, strict-inference, strict-raw-types and the extra lint rules in `analysis_options.yaml`.
- `test` (exit 0): `flutter test` ran 13 tests, all passed: merge_arb merges fragments, fails on a duplicate key, on a key missing in Arabic, on a key missing in English, on a fragment without its partner, on invalid JSON / a bad file name, and on no fragments; the app's own fragments merge cleanly; the directional-layout check finds no `EdgeInsets.only` / `fromLTRB` / `Alignment.*Left|Right` / `BorderRadius.only` / `TextAlign.left|right` in `lib/` and its scanner catches each pattern; widget smoke test: the app starts with locale `ar`, `TextDirection.rtl` and the Arabic login placeholder title (and English is LTR).
- Also run by hand (not recorded as evidence): `dart run build_runner build --delete-conflicting-outputs` exit 0 (no sources yet); `flutter pub get --enforce-lockfile` passes.
- Packages pinned exactly (no ranges), resolved by `flutter pub get` on 2026-12-10: flutter_riverpod 3.5.0, go_router 18.2.0, dio 5.11.1, freezed_annotation 3.1.0, json_annotation 4.12.0, flutter_secure_storage 11.2.0, drift 2.36.0, image_picker 1.2.4, flutter_image_compress 2.5.1, firebase_messaging 17.1.0, flutter_local_notifications 23.0.4, intl 0.20.3, connectivity_plus 7.3.2, material_ui 1.13.0, cupertino_icons 1.0.9; dev: freezed 4.0.3, json_serializable 6.15.2, build_runner 2.17.1, drift_dev 2.36.0, mocktail 1.0.5, flutter_lints 6.0.0. SDK pinned to Dart 3.14.2 / Flutter 3.50.2.
- **Not checked:** "The app starts on the Android emulator to an empty Arabic RTL screen". The Android command-line tools and SDK licenses are not installed on this machine, so no APK was built and no emulator was run; Arabic RTL start-up is covered only by the widget test. iOS was not built either (Windows).
- **Not checked:** the `mobile-ci` workflow has not run on GitHub yet (the worker does not push); its steps were run locally in the same order.
- For integration: Flutter 3.47+ moves Material widgets and their localizations into the `material_ui` package (added by `flutter create`), so `app.dart` uses `GlobalMaterialLocalizations.delegates` from `material_ui`; `flutter_localizations` stays pinned as listed in the design. `docs/decisions.md` may want a line on this and on the app display name "SPU Dental" (to be confirmed). `flutter pub get` fails until `lib/l10n/` exists (pubspec `generate: true`), so the merge runs first in CI and in the README.
