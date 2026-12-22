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

Structured evidence: `tri/evidence/T-D27V3BNSQ5BEW-20261222.md`, on Windows with Flutter 3.50.2, both exit 0. Each check ran three times; the last capture counts: the final code with `main` merged in, under a renewed claim, because the task had been closed once too early (nothing was pushed as Done).

- `analyze`: `flutter analyze --no-pub`, no issues found
- `test`: `flutter test --no-pub`, the whole suite, 1487 passed

`merge_arb` and `gen-l10n` ran just before the two checks, outside the captures. The new tests were written before the code but first run after it, so they were not seen failing.

Required tests:

- Repository: `test_st04_patientFile_reads_the_record_and_its_three_lists`, one test for each of the four calls failing, and `mediaLinks` with its failure
- Record: `test_st04_record_shows_details_assignments_plan_referrals_and_media` and `test_st04_an_empty_list_shows_the_empty_text_in_both_languages`
- Photo: the group "a photo" (the link is asked for on opening and again each time, a failed link shows the localized error in Arabic and English and retries, an image that does not load asks for a new link, the red banner), and `test_st04_a_photo_opens_from_the_record_and_closes_to_it` in the real router
- Work card titles: `test_st07_...` in Arabic and English, in the list and the detail, and the group "a card with an empty name"

The Diagnosis button's tests, in the view and in the router, pass as they were.

Outside Expected files:

- `mobile/lib/features/student/workcards/model/work_card_progress.dart`: the views read `WorkCardSummary`, which held only the card number, so it now carries the two course names and the term
- `README.md`: the P1.14 row said the app screens were a separate task

To know:

- `workcards_fixtures.dart` is left as it was on purpose: T-6KQH6HHFN1BH2 (Hamza, in progress) lists it
- The photo screen carries the patient's red banner (US-12). Its link is held in memory while the screen is open, then dropped
- The course and the term are wrapped in Unicode direction isolates; without them "2026-2027" beside Arabic text can be drawn as "2027-2026"

Not done: the Arabic RTL check on an emulator, and a run against a live server with a real photo. There is no emulator on this machine; both are left to the developer. The record and the work card detail were looked at once in Arabic, in images rendered by a temporary test with a Windows font. No real photo was displayed: the tests check the address the image is loaded from.
