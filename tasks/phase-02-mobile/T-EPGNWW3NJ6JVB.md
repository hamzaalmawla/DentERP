# T-EPGNWW3NJ6JVB: P2.1f API models from docs/openapi.yaml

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

Medium

## Assignee

worker-4

## Requirements

SYS-07

## Objective

Freezed/json_serializable models for every schema the app uses exist in one place and match docs/openapi.yaml; a test fails when the schema and the models drift apart.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/models/`: freezed models for auth, lookups, patients, diagnoses, media, workcards, referrals, scheduling, maintenance, notifications, sensor bridges
- `tool/check_models.dart` or a test that compares model fields with docs/openapi.yaml

## Out of scope

- Repositories (each feature writes its own)

## Dependencies

- T-87JBFKMGQ1V3C (P2.1a Flutter project skeleton, pinned packages and mobile CI)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/models/`
- `mobile/test/shared/models/`

## Implementation steps

1. Generate or write the models
2. Add the drift check

## Required tests

- Each model parses an example response taken from the schema
- The drift check fails when a required field is removed

## Acceptance criteria

- Every endpoint used in Phase 2 has its request and response models

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/models`

## Evidence

Structured runs: [tri/evidence/T-EPGNWW3NJ6JVB-20261210.md](../../tri/evidence/T-EPGNWW3NJ6JVB-20261210.md).

- `merge-arb`: `dart run tool/merge_arb.dart && flutter gen-l10n` passed.
- `build-runner`: `dart run build_runner build --delete-conflicting-outputs` passed; the generated
  `*.freezed.dart` / `*.g.dart` of `lib/shared/models/` are committed.
- `analyze`: `flutter analyze` - no issues.
- `test`: `flutter test test/shared/models` passed (249 tests), then the full `flutter test`
  passed (262 tests).
- What was built: freezed + json_serializable models for every schema of docs/openapi.yaml that
  the app sends or reads (auth/me, lookups, clinics and chairs, patients and the diagnosis queue,
  diagnoses, media, workcards/cases/steps/approvals, referrals, scheduling, maintenance,
  notifications, the `Paginated<T>` envelope, `ApiError`), one file per area, with every schema
  enum as a Dart enum with an `unknown` fallback. `Step` is named `CaseStep` and `Notification`
  `AppNotification` (Flutter has both names); `Error` is `ApiError`.
- Drift check: `test/shared/models/drift_check_test.dart` reads `../docs/openapi.yaml` with a
  small line reader (the `yaml` package is only transitive, and importing it from a test trips
  `depend_on_referenced_packages`). For every schema it builds an example from the schema, and
  fails when a property is missing on either side, when the model's nullability differs from
  `required`/`nullable`, when an enum value differs, or when a new schema has no model. Tests on
  in-memory edited copies of the schema prove it fails when a required field is removed from the
  schema or the model, made nullable, retyped or added, and when an enum value is added.
- Not mapped: `UploadRequest` (multipart with the file; the media repository builds the form) and
  `NullEnum`. Sensor bridges are not in docs/openapi.yaml yet (P1.13); their models come with it.
- The model files carry `// ignore_for_file: invalid_annotation_target`: `@JsonSerializable` on a
  freezed factory is the freezed way to set `fieldRename: snake` and is flagged by the analyzer.
- For README at integration: nothing new to run; `dart run build_runner build` already listed.
