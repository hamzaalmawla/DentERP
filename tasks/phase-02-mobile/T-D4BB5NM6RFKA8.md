# T-D4BB5NM6RFKA8: P2.1e Shared widgets: states, alert banner, status chip, confirm dialog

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

hamzaalmawla

## Requirements

ST-04, NFR-09

## Objective

Every screen can use the same loading, error, empty, patient-alert banner, status chip and confirm dialog widgets, in RTL and LTR.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/widgets/` with the six widgets and their strings

## Out of scope

- Clinical widgets (dental chart, indices: P2.4c) and grade input (P2.6b)

## Dependencies

- T-2N760HW6WEM00 (P2.1c Theme, Arabic font, RTL and language switch)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/widgets/`
- `mobile/test/shared/widgets/`
- `mobile/l10n/shared/widgets/`

## Implementation steps

1. Build the widgets with directional insets only

## Required tests

- Widget tests for each widget in RTL and LTR
- Error state shows the localized message and a retry action

## Acceptance criteria

- All six widgets exist with tests

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/widgets`

## Evidence

- gen-l10n: merge_arb and flutter gen-l10n pass (tri evidence `gen-l10n`).
- analyze: `flutter analyze` no issues (tri evidence `analyze`).
- widget-tests: `flutter test test/shared/widgets` 16 passed, each widget in Arabic RTL and English LTR (tri evidence `widget-tests`). Full `flutter test` 318 passed.
- For README at integration: nothing new to run. `lib/shared/widgets/widgets.dart` exports LoadingState, ErrorState (`ErrorState.fromError` maps an ApiError code through the one message map), EmptyState, PatientAlertBanner, StatusChip (StatusTone), ConfirmDialog / showConfirmDialog.
