# T-305SZFVHV3Q8S: P2.2h Photos of a round, ticket or fault report left behind, and the picker's copies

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

P2

## Risk

Medium

## Assignee

N/A

## Requirements

SV-13, MT-03, MT-05, NFR-06, NFR-10

## Objective

No image stays on a phone, or in the "not sent yet" warning at logout, without its user having a way to finish or drop it. Today the form of a round, a repair or a fault report is only in memory: when it is closed unfinished, its photos stay in the upload queue under an owner nobody can open again.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-22, "Local data on a shared phone (P2.2f)"
- `mobile/lib/core/uploads/upload_queue.dart` (`UploadOwner`, `released`)
- The owners made from the time of opening: `maintenance_round`, `maintenance_repair`, `fault_report`

## In scope

- To be confirmed with the clinic: whether an unfinished form is offered again with its photos, or its photos are dropped after asking when it is closed
- The same for drafts and images nobody can open any more (the patient was transferred, or it was approved elsewhere)
- Images from schema version 1, which have no user
- The same images in the storage of a browser (iPhone PWA)
- The picked image: the picker leaves its own full-size copy in the app's cache; delete it once the compressed copy is queued (the gallery's original is never touched)

## Out of scope

- Deleting unsent work on a timer, or without asking its user

## Dependencies

- T-EF23M1VRJ69ZS (P2.2f Local data on a shared phone)
- T-45R33J6D30Y0T (P2.11d Photo uploads in the browser)

## Blocking decisions

What happens to an unfinished form (to be confirmed by the clinic).

## Applicable ADRs

N/A

## Expected files

To be fixed when the task is clarified; at least:

- `mobile/lib/core/uploads/`
- `mobile/lib/features/maintenance/rounds/`
- `mobile/lib/features/maintenance/tickets/`
- `mobile/lib/features/supervisor/report_fault/`

## Implementation steps

1. Clarify the decision above, then the picker copy, then each form

## Required tests

- A form closed with a photo: the user can finish it or drop the photo, and logout then no longer warns about it
- The same in a browser: once it is finished or dropped, the browser storage no longer holds the photo
- After queueing, the picker's copy is gone and the gallery's original is not

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/uploads test/features/maintenance test/features/supervisor/report_fault`

## Evidence

N/A
