# T-EF23M1VRJ69ZS: P2.2d Local data on a shared phone: owner of drafts and uploads, clean up at logout

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.2

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-15, NFR-10

## Objective

Everything the app keeps on a phone belongs to the user who made it, and is dealt with when they log out. Today logout deletes only the tokens and roles. The diagnosis drafts are safe to share a phone with (P2.4e: the student id is in the payload, and each read asks for it), but patient data stays in the local database after logout, unencrypted, and `upload_queue` has no owner at all: an image one user left waiting is sent with the token of the next user who logs in.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- `upload_queue` knows its user; the sender sends only the images of the logged-in user
- `diagnosis_drafts` gets a `student_id` column in place of the one in the payload (schema version 2, with a migration)
- What logout does with data already sent, and with data still waiting (to be confirmed; the proposal: delete what was sent, warn before logging out with something waiting, and keep it for that user)
- Drafts nobody can open any more (the patient was transferred, or it was approved elsewhere) are removed after a time (to be confirmed)

## Out of scope

- Encrypting the database (a new package, so its own task and ADR)

## Dependencies

- T-DEKN1XH2PSDPH (P2.4e Diagnosis offline draft)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be fixed when the task is clarified; at least:

- `mobile/lib/core/db/`
- `mobile/lib/core/uploads/`
- `mobile/lib/features/auth/session/`
- `mobile/lib/features/student/diagnosis/model/draft_store.dart`
- `mobile/test/core/`

## Implementation steps

1. Migration test first, then schema version 2
2. The sender takes only its user's images
3. Logout

## Required tests

- The migration keeps the drafts and the queue of version 1
- User B logs in on user A's phone: A's images are not sent and A's drafts are not shown; A logs in again and both go on
- Logout with something waiting warns first

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core test/features/auth test/features/student/diagnosis`

## Evidence

N/A
