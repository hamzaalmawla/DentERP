# T-0XB4GDRT5NB5Z: P2.4b My patients and patient record

## Status

Done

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

Structured evidence: `tri/evidence/T-0XB4GDRT5NB5Z-20261211.md` (12 Dec 2026, Flutter 3.50.2).

- Tests first: `test/features/student/patients/` (repository on a fake dio adapter, both
  ViewModels with a fake repository, the two screens in Arabic RTL and English).
- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed; new fragment
  `l10n/student/patients/patients_{ar,en}.arb`.
- `analyze` (`flutter analyze`): no issues.
- `test` (`flutter test test/features/student/patients`): 21 tests passed. The whole suite
  (`flutter test`) also passed: 438 tests, including the directional-layout scan.
- Required tests: alerts sort first (`sortAlertsFirst`, list ViewModel across pages, list
  screen order); alert banner on every patient screen (`PatientScreen` pins
  `PatientAlertBanner` above the body; checked in both languages and after scrolling);
  repository with mocked dio (`GET patients/` with page and search, `GET patients/{id}/`,
  `not_found` thrown as `ApiError`).
- The record and list ViewModels do not retry a failed load on their own (Riverpod 3 retries
  by default); the screen shows the error with Retry. The plan's treatment names come from
  the cached lookups without blocking the record.

Not done here, for integration or new tasks:
- Router wiring (shared file, not in Expected files): in `features/student/student_routes.dart`
  the Patients tab should use `builder: (_, _) => const MyPatientsView()` and
  `routes: PatientsRoutes.routes` (`features/student/patients/patients_routes.dart`). Until
  then the tab still shows the placeholder.
- API gap for ST-04: `GET /patients/{id}/` sends details, alerts and active assignments only,
  and no endpoint lets a student list a patient's diagnoses (with plan), referrals or media.
  The record screen already draws these sections from `PatientFile.diagnoses`, `referrals`
  and `media` (tested with a fake repository); with the real API they show "Not available
  from the server yet". A backend task should add them (for example diagnosis summaries with
  plan items, referrals and media ids in `PatientRecord`), then `ApiPatientsRepository`
  fills them. Until then ST-04 is only partly met. For `docs/decisions.md` if accepted.
- Opening a photo or X-ray full screen (signed links from `GET /media/{id}/`) is left for
  when the media list exists; the shared clinical widgets (T-EET752DWHG5RC) were not used.
