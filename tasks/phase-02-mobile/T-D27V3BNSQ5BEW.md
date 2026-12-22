# T-D27V3BNSQ5BEW: P2.4g Patient record shows diagnoses, referrals and photos; work cards show course and term

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4, P2.5

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-04 (patient record), ST-07 (work cards: one per course and term); US-12; NFR-06; BR-03

## Objective

The student's patient record shows the patient's diagnoses with their plan, their referrals and their photos and X-rays instead of "Not available from the server yet", and a work card is titled by its course and term.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/openapi.yaml](../../docs/openapi.yaml), and decisions.md, 2026-12-22 (P1.14)
- `mobile/lib/features/student/patients/`: `PatientFile` already holds `List<Diagnosis>?`, `List<Referral>?` and `List<Media>?` (null means "not available") and `patient_record_view.dart` already draws them; `ApiPatientsRepository.patientFile` leaves them null
- `mobile/lib/features/student/workcards/view/`: the list and the detail use `workcardsCardTitle(cardNo)`

What the API gives since T-0R1JXKXYPXQPB, for students, each a plain JSON list, newest first:

- `GET /patients/{id}/diagnoses/`: `Diagnosis`, the approved ones and the student's own
- `GET /patients/{id}/referrals/`: `Referral`
- `GET /patients/{id}/media/`: `Media`, without links; `GET /media/{id}/` gives `MediaLinks`, valid ten minutes
- A patient not assigned to the student is 404 `not_found` on all three
- `WorkCard.courseNameAr`, `courseNameEn` and `termName`; an empty string when the name cannot be read

## In scope

- `ApiPatientsRepository.patientFile` reads the three lists with the record
- The lists are never null any more: an empty one shows the section's empty text, and the "not available" text is removed if nothing else uses it
- A photo or X-ray of the record opens from its signed link, asked for when it is opened
- The work card title in the list and in the detail is the course name in the app's language and the term; the card number stays as a second line. An empty name falls back to the other language, then to today's title

## Out of scope

- Any API change
- The supervisor's patient record
- Offline copies of the record

## Dependencies

- T-0R1JXKXYPXQPB

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/patients/`
- `mobile/lib/features/student/workcards/view/`
- `mobile/l10n/student/patients/`
- `mobile/l10n/student/workcards/`
- `mobile/test/features/student/patients/`
- `mobile/test/features/student/workcards/`
- `mobile/test/core/router/`

## Implementation steps

1. Tests first: the repository against the fake API, then the views in Arabic and English
2. The three calls in `patientFile`; make the lists of `PatientFile` required
3. Opening a photo through `GET /media/{id}/`
4. The work card titles and their strings

## Required tests

- The repository reads the record and the three lists, and throws the `ApiError` when any of them fails
- The record shows each list, and its empty text for an empty one
- A photo opens from its signed link; a failed link shows the localized error
- Work card titles in Arabic and English, and with empty names

## Acceptance criteria

- The patient record shows everything ST-04 lists, with no "Not available from the server yet"
- A work card names its course and term in the list and in the detail
- Strings exist in Arabic and English; both screens are checked in Arabic RTL on an emulator
- `flutter analyze` and `flutter test` pass

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
