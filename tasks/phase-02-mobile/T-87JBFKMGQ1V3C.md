# T-87JBFKMGQ1V3C: P2.1a Flutter project skeleton, pinned packages and mobile CI

## Status

Planned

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

N/A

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

N/A
