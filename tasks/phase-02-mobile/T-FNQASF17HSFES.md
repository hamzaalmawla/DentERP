# T-FNQASF17HSFES: P2.4f Route the diagnosis wizard in the Student interface

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

ST-02, ST-05, ST-06; US-11, US-12, US-24

## Objective

A student opens the diagnosis wizard from the app: from the patient record (start or continue the diagnosis), from a diagnosis row of the Home, and from a diagnosis notification. The wizard is built (P2.4d) but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/student/diagnosis/view/diagnosis_wizard_view.dart` (`DiagnosisWizardView(target: DiagnosisTarget.ofPatient(id))` or `.ofDiagnosis(id)`)
- `mobile/lib/features/student/home/view/student_home_view.dart` (`onOpenDiagnosis`)
- `mobile/lib/features/notifications/model/notification_target.dart` (maps `diagnosis:<id>` to `/student/patients/diagnoses/<id>`)

## In scope

- The routes `/student/patients/diagnoses/:id` and one under a patient's record, both opening the wizard. `patients/:id` is already a route, so `diagnoses/:id` must come before it
- `onOpenDiagnosis` of the Home and a Diagnosis button on the patient record, passed in by the routes (features do not import each other)
- `not_in_diagnosis_queue`, `diagnosis_status` and `duplicate_entry` in the one error-message map: today they show the generic message

## Out of scope

The wizard itself; the case screen's routes.

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/student/patients/`
- `mobile/test/features/student/patients/`
- `mobile/l10n/student/patients/`
- `mobile/test/core/router/student_routes_test.dart`
- `mobile/lib/core/api/api_error_messages.dart`
- `mobile/l10n/core/api/`

The routing follow-up of the case screen (T-67TPP6PAQ9HRZ, P2.5d) edits `student_routes.dart` too: run the two one after the other, never at the same time.

## Implementation steps

1. Route tests first
2. The routes, the two entry points and the three messages

## Required tests

- The wizard opens from the patient record, the Home row and the notification
- A path with an id that is not a number does not crash
- Each new error code has its message in Arabic and English

## Acceptance criteria

- A student reaches the wizard of an assigned patient in the running app, in Arabic

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student test/core`

## Evidence

N/A
