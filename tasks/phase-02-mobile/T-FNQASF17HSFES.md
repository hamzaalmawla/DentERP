# T-FNQASF17HSFES: P2.4f Route the diagnosis wizard in the Student interface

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

Zainab19hm

## Requirements

ST-02, ST-05, ST-06; US-11, US-12, US-24

## Objective

A student opens the diagnosis wizard from the app: from the patient record (start or continue the diagnosis), from a diagnosis row of the Home, and from a diagnosis notification. The wizard is built (P2.4d) but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Decisions log, the diagnosis module: versions and who may create](../../docs/decisions.md)
- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/student/patients/view/patient_record_view.dart`
- `mobile/lib/features/student/diagnosis/view/diagnosis_wizard_view.dart` (`DiagnosisWizardView(target: DiagnosisTarget.ofPatient(id))` or `.ofDiagnosis(id)`)
- `mobile/lib/features/student/home/view/student_home_view.dart` (`onOpenDiagnosis`)
- `mobile/lib/features/notifications/model/notification_target.dart` (maps `diagnosis:<id>` to `/student/patients/diagnoses/<id>`)
- `mobile/lib/features/profile/viewmodel/profile_providers.dart` (`myProfileProvider`: my user id)

## In scope

- Two routes under the Patients tab, both opening the wizard:
  - `/student/patients/diagnoses/:id`, listed before `:id`: `DiagnosisTarget.ofDiagnosis(id)`. The Home row and the `diagnosis` notification open it
  - `/student/patients/:id/diagnosis`, under the patient's record: `DiagnosisTarget.ofPatient(id)`. Back, and a submission, return to the record
- An id that is not a number goes back to the Patients tab
- A button on the patient record, under "My work with this patient": "Start or continue the diagnosis" / "ابدأ التشخيص أو أكمله". The record gets it as a callback from the routes (features do not import each other)
- When the button shows: only when the patient has an active assignment of purpose `diagnosis` **and that assignment is mine**. `GET /patients/{id}/` lists the active assignments of every student, and only the diagnosis student may start one (404 for others), so the routes pass my user id from `myProfileProvider`. Until it is known the button is hidden
- The record loads again after the wizard closes: the answers can change its red alert banner (US-12)
- `not_in_diagnosis_queue`, `diagnosis_status` and `duplicate_entry` in the one error-message map: today they show the generic message

Known and accepted: a diagnosis assignment stays active after the approval, and the server does not send a student the patient's diagnoses yet (T-0R1JXKXYPXQPB, P1.14). So the button also shows after an approval, and opening it then starts the next version (BR-02, decisions log). The label says "Start" for that reason.

## Out of scope

- Any change inside `features/student/diagnosis/`
- The case screen's routes
- A separate "change the approved diagnosis" action (`revise`)
- Keeping the answers when the student leaves the wizard (P2.4e, T-DEKN1XH2PSDPH)

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/student/patients/patients_routes.dart`
- `mobile/lib/features/student/patients/view/patient_record_view.dart`
- `mobile/test/features/student/patients/patients_views_test.dart`
- `mobile/l10n/student/patients/`
- `mobile/test/core/router/student_routes_test.dart`
- `mobile/lib/core/api/api_error_messages.dart`
- `mobile/l10n/core/api/`
- `mobile/test/core/api/api_error_messages_test.dart`

The routing follow-up of the case screen (T-67TPP6PAQ9HRZ, P2.5d) edits `student_routes.dart` too: run the two one after the other, never at the same time.

## Implementation steps

1. Tests first: the routes, the button, the three messages
2. The three messages
3. The button and its callback on the record
4. The two routes, the Home callback, and the outdated comment in `student_routes.dart`

## Required tests

- The wizard opens inside the Patients tab in Arabic RTL from the patient record; back returns to the record, which loads again
- It opens from a returned diagnosis on the Home and from a `diagnosis` notification
- `/student/patients/<id>` still opens the record
- `/student/patients/diagnoses/abc` and `/student/patients/abc/diagnosis` go to the Patients tab without a crash and without starting a diagnosis
- The button is hidden without a diagnosis assignment, for another student's diagnosis assignment, while my id is not known, and without a callback
- Each new error code has its message in Arabic and English

## Acceptance criteria

- A student reaches the wizard of an assigned patient in the running app, in Arabic, from the record, the Home and a notification
- Every case in Required tests passes; `flutter analyze` is clean
- Arabic RTL screenshot (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student test/core`

## Evidence

Structured evidence: `tri/evidence/T-FNQASF17HSFES-20261222.md`. All exit 0: `l10n`, `analyze`, `test-student-core`, `test-rest`. Flutter 3.50.2.

- `l10n`: `merge_arb` and `gen-l10n`.
- `analyze`: `flutter analyze`, no issues found.
- `test-student-core`: `flutter test test/features/student test/core` (this task's check), 352 passed.
- `test-rest`: every other test file, 1017 passed. The two runs are at the same time, share no file and together hold all 115 test files: 1369 passed.

Required tests (`student_routes_test.dart` unless said otherwise; they run the whole app as a student):
- From the patient record, in Arabic RTL, back to the record, which loads again: **test_us11_the_wizard_opens_from_the_patient_record_in_arabic_rtl**; "the wizard under a record has the record below it".
- From a returned diagnosis on the Home: **test_st02_a_returned_diagnosis_opens_the_wizard**.
- From a notification: **test_us24_a_diagnosis_notification_opens_the_wizard**, **test_us24_a_diagnosis_notification_on_the_home_opens_the_wizard**.
- `/student/patients/<id>` still opens the record: **test_st04_a_patient_opens_its_record_under_the_tab**.
- Ids that are not numbers: "an id that is not a number goes back to the tab", for both paths.
- The button (`patients_views_test.dart`, group "the diagnosis button"): shown in both languages for my diagnosis; hidden for a treatment assignment, another student's diagnosis, an unknown user id, and without a callback.
- The three messages: `api_error_messages_test.dart`.

To know:
- Leaving the wizard with Back asks first, but tapping the Patients tab again, or opening a notification about another patient or diagnosis, closes it without asking and the answers are lost. Seen for the tab with a temporary test (not kept). P2.4e (T-DEKN1XH2PSDPH) keeps the draft on the phone and removes the problem.
- Submit stays disabled in the running app until the list of supervisors exists (P1.19, T-5K9YRERY0WS0P).
- After an approval the button still shows and starts the next version (see In scope).

Not done: the Arabic RTL screenshot. No emulator on this machine; it is left to the developer.
