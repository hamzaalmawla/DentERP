# T-0XB4GDRT5NB5Z: P2.4b My patients and patient record

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

ST-03, ST-04

## Objective

A student sees their patients with alerts first and opens a patient record with details, the alert banner, diagnoses, plan items with status, referrals and media.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/patients/`

## Out of scope

- Diagnosis editing (P2.4d)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/patients/`
- `mobile/test/features/student/patients/`
- `mobile/l10n/student/patients/`

## Implementation steps

1. Repository, list and record ViewModels and views

## Required tests

- Alerts sort first
- Alert banner on every patient screen
- Repository with mocked dio

## Acceptance criteria

- ST-03 and ST-04 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/patients`

## Evidence

N/A
