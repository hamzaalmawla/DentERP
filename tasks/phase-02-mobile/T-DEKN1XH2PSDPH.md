# T-DEKN1XH2PSDPH: P2.4e Diagnosis offline draft, sync and resubmit after return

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

High

## Assignee

Zainab19hm

## Requirements

ST-05, NFR-10

## Objective

The diagnosis draft is saved to the local database on every change, restored after closing the app, synced to the server draft when online, and a returned diagnosis shows the supervisor comment and reopens for editing and resubmission.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- Draft persistence and sync inside `features/student/diagnosis/`

## Out of scope

- Conflict merge beyond 'server draft wins when newer' (to be confirmed)

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/diagnosis/`
- `mobile/test/features/student/diagnosis/`
- `mobile/l10n/student/diagnosis/`

## Implementation steps

1. Draft repository on the drift table
2. Sync on connectivity
3. Return flow

## Required tests

- Saved on change, restored after restart, then synced
- Returned diagnosis shows the comment and resubmits

## Acceptance criteria

- Tests pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/diagnosis`

## Evidence

Structured evidence: `tri/evidence/T-DEKN1XH2PSDPH-20261222.md`. The last run of each check is on the final code, all exit 0. Flutter 3.50.2.

- `l10n`: `merge_arb` and `gen-l10n`.
- `analyze`: `flutter analyze`, no issues found.
- `test-diagnosis`: `flutter test test/features/student/diagnosis` (this task's check), 128 passed.
- The full suite in three runs at the same time that share no file: `test-student-core` 405, `test-shared-tool` 358, `test-other-features` 659; 1422 passed.

Required tests (`diagnosis_draft_test.dart`, on a drift database in memory; a restart is a new container on the same database):
- Saved on change, restored after a restart, then synced: **st05_saved_on_change_restored_after_a_restart_then_synced**, **test_us11_a_draft_survives_closing_the_app**, **nfr10_restored_without_a_network, with the red alerts**, "offline it waits on the phone; back online it is sent".
- Returned: **test_st05_a_returned_diagnosis_is_changed_and_resubmitted**, and on the screen, on every step (`diagnosis_draft_view_test.dart`).
- Server newer: the group "the server draft wins when it is newer" (on opening, while open, while closed, on submit, locked meanwhile).
- No duplicates after a lost reply: "a lost answer is not sent twice as new", "an answer lost after submitting counts as submitted".
- Two students on one phone: the group "one phone, two students".
- Closing through the router: "closing it through the router, as the Patients tab does, loses nothing". The real tab in the real router was also checked with a temporary test (not kept).

To be confirmed: the conflict rule, "the server draft wins when it is newer", with no merging. `Diagnosis` has no time of its last change, so newer means: neither what the phone last saw nor what it last sent. Replaced answers are announced until the student has read it.

To know:
- Back no longer asks. It asks only when the phone could not store the answers.
- Starting a diagnosis needs a connection; one already changed on the phone opens without it (docs/decisions.md, 2026-12-22, P2.4e).
- Logout keeps the drafts, in the unencrypted local database, and shows them only to their own student. `upload_queue` has no owner, so an image left waiting is sent as the next user who logs in: follow-up T-EF23M1VRJ69ZS (P2.2f, shared code).
- No change to the drift schema, a facade or the API.

Not done: the Arabic RTL screenshot on an emulator, and a run against a live server. There is no emulator on this machine; both are left to the developer. The Arabic layout was looked at once in an image rendered by a temporary test.
