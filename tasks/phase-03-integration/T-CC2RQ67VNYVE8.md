# T-CC2RQ67VNYVE8: Delete, restore and edit clinics from clear buttons in the dashboard

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

B

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

DB-04, DB-25, SYS-05, SYS-10; BR-13; US-01

## Objective

The super admin can add, open, edit, delete and restore a clinic from buttons that are easy to find. Delete switches the clinic off and keeps its history; nothing is erased.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS: SYS-10 and BR-13, nothing is deleted](../../docs/SRS.md)
- [Contracts, setup and patients](../../docs/contracts.md)

Seen on 2026-12-29 while testing at the clinic: a clinic was added by mistake and no way to delete
it could be found. The only way is to tick its row and choose "Deactivate the selected records" from
the actions list. A clinic that is off opens read-only without saying why or how to turn it on.
Two more problems came from the same step: the clinic that was off had a patient waiting in its queue
whom nobody could see from another clinic, and its sensor bridge number stayed taken.

## In scope

- A Delete button on the clinic's page and in its row of the list, for whoever may change clinics
- A confirmation page that says what delete does (the clinic is switched off, its history stays) and what the clinic holds: chairs, patients waiting, students seated now
- Delete is refused while patients wait in the clinic's queue or students are seated in it, and the message says what to do first
- Deleting frees the clinic's sensor bridge number and stops its upload key, so another clinic can use the bridge
- A Restore button for a clinic that is off, and a notice on its page that says it is off and why it cannot be edited
- The list shows the clinics that are on by default; the deleted ones are one filter away
- After an edit the message says the clinic was changed (in Arabic it now says it was added)
- Every text in Arabic and English; each delete and restore is written in the audit log

## Out of scope

- Erasing a clinic from the database (SYS-10, BR-13)
- The same buttons for the other setup tables
- Moving the waiting patients to another clinic automatically
- Changes in the mobile app

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/setup/admin.py
- backend/apps/setup/container.py
- backend/apps/setup/domain/errors.py
- backend/apps/setup/application/services.py
- backend/apps/setup/application/ports.py
- backend/apps/setup/infrastructure/repositories.py
- backend/apps/setup/testing/stores.py
- backend/apps/setup/templates/setup/delete_clinic.html
- backend/apps/setup/tests/test_delete_clinic.py
- backend/apps/setup/tests/test_dashboard.py
- backend/apps/setup/README.md
- backend/locale/ar/LC_MESSAGES/django.po
- docs/contracts.md
- docs/decisions.md

## Implementation steps

1. See which facades already tell how many patients wait and which chairs are busy in a clinic. If one is missing, add that facade change as its own small task first (AGENTS.md section 3).
2. Services: delete a clinic (guards, bridge number and key, audit) and restore it, in one transaction.
3. Dashboard: the buttons, the confirmation page, the notice, the default filter and the messages. The existing bulk action goes through the same service for clinics, so it cannot skip the guards.
4. Arabic text and documents.

## Required tests

With fakes: delete allowed, refused for waiting patients, refused for seated students, refused for a role that may not change clinics, bridge number and key cleared, restore, delete twice. Against PostgreSQL: the buttons and pages in both languages, the bulk action with the same guards, the default filter, and the history still readable after a delete.

## Acceptance criteria

- A super admin deletes an empty clinic from its page in two clicks (Delete, Confirm); it leaves the default list and the app
- A clinic with a waiting patient or a seated student is not deleted by the button or by the bulk action, and the message says why
- After a delete, another clinic can be saved with the same sensor bridge number, and the old upload key is refused
- A deleted clinic can be found with the filter and restored, with its chairs and history as before; its bridge is entered again
- The page of a deleted clinic says it is off and offers Restore
- A role without the right to change clinics sees no Delete or Restore button, and its request is refused
- Checked in the browser in Arabic, right to left

## Checks

- backend-tests: pytest
- lint: ruff check and ruff format --check
- migrations: makemigrations --check
- schema: spectacular --validate --fail-on-warn

## Evidence

Structured evidence: `tri/evidence/T-CC2RQ67VNYVE8-20261229.md`. The last `backend-tests` and `lint-migrations-schema` entries are the ones for the final code.

- `backend-tests`: the whole suite in ten parallel parts, each with its own database and cache; 2,911 tests collected and 2,911 run, no failure, 63 skipped by their own conditions
- `lint-migrations-schema`: ruff check and format, `makemigrations --check`, `spectacular --validate --fail-on-warn`

By hand in the browser on 29 December 2026, in Arabic, right to left, with demo data: the buttons in the list and on the page, the refusal of a clinic with 4 waiting patients, delete, the notice on the deleted clinic's page, the "deleted" filter, and restore. After that check, "Chairs to add" and the empty sensor part were taken off a deleted clinic's page; this last change was tested but not looked at again in the browser.

No facade was changed: patients `waiting_in_queue` and scheduling `occupancies_on` already gave what was needed. `admin.py` puts the refusal, the pages and the filter on the clinics only.

To know: patients already given to a student, open cases and future chair plans do not stop a delete.
