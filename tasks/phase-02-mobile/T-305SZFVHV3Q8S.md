# T-305SZFVHV3Q8S: P2.2h Photos of a round, ticket or fault report left behind, and the picker's copies

## Status

Done

## Specification status

Specified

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

Zainab19hm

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

Decided on 2026-12-31 as the default. **To be confirmed by the clinic:** what happens to an unfinished form.

1. **An unfinished form brings its photos back.** Closing a round, a repair or a fault report asks nothing and deletes
   nothing. When the same user opens the form again, also after the app was closed, the photos are on it again with a line
   that says so: a fault report's photo on the next fault report, a repair's photos on the same ticket, a round's photo on
   its chair and checklist item (the fault is marked again, and the clinic of the photo is chosen). The user finishes the
   form or removes the photo. The marks, the category and the notes are not kept, as before. To allow this, the owner of
   these photos is the record (ticket, or chair and checklist item), no longer the time of opening.
2. **"Not sent yet"**, a screen in the Profile and in the logout warning: everything the logout warns about (images, and
   diagnosis answers the server does not have), what it is for, since when, how to finish it, and a button that deletes it
   after asking. It covers what nobody can open any more: a patient transferred, a case approved elsewhere, a ticket
   resolved by somebody else, and the photos of forms closed before this change.
3. **Images of schema version 1, which name no user**, are on that screen for whoever is logged in, without the picture. "It is
   mine" takes one over, so it is sent and shown as theirs; or it is deleted after asking. Nobody is guessed, and they are
   still not part of the logout warning.
4. **The same in a browser** (iPhone PWA): it is the same queue and the same screen.
5. **The picker's own copy is deleted** as soon as the app is done with the picked image: queued, refused, or nobody logged in
   any more. Only a file inside the app's own temporary folders is ever deleted, so never the gallery's original.

## Out of scope

- Keeping the marks and notes of an unfinished form
- Copies the picker left before this change, or when the app was killed while the camera was open
- Drafts of schema version 1 that name no student
- Deleting unsent work on a timer, or without asking its user

## Dependencies

- T-EF23M1VRJ69ZS (P2.2f Local data on a shared phone)
- T-45R33J6D30Y0T (P2.11d Photo uploads in the browser)

## Blocking decisions

None. The default above is taken; "To be confirmed by the clinic" is in docs/decisions.md.

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/core/local_work/local_work.dart`
- `mobile/lib/core/uploads/`
- `mobile/lib/features/unsent/` (new: the "Not sent yet" screen)
- `mobile/lib/features/profile/view/profile_view.dart`, `mobile/lib/features/auth/session/view/logout_dialog.dart`,
  `mobile/lib/shared/widgets/confirm_dialog.dart` (the way to that screen)
- `mobile/lib/features/student/diagnosis/model/draft_store.dart`, `drafts_work.dart`
- `mobile/lib/features/maintenance/rounds/`
- `mobile/lib/features/maintenance/tickets/`
- `mobile/lib/features/supervisor/report_fault/`
- `mobile/l10n/unsent/`, `mobile/l10n/core/uploads/`, `mobile/l10n/auth/session/`, `mobile/l10n/maintenance/rounds/`
- `mobile/test/` for each of them, and `mobile/test/core/vault/browser_data_test.dart`,
  `mobile/test/core/router/router_test.dart`, `mobile/test/features/supervisor/supervisor_routes_test.dart`
- `README.md`, `docs/decisions.md`, `docs/flows-and-gaps.md`, `tasks/phase-02-mobile/T-305SZFVHV3Q8S.md`

## Implementation steps

1. The queue: owners that name the record, the list of what is kept, delete, take over; the picker's copy
2. The three forms bring their photos back
3. The "Not sent yet" screen, from the Profile and the logout warning

## Required tests

- A form closed with a photo: the user can finish it or drop the photo, and logout then no longer warns about it
- The same in a browser: once it is finished or dropped, the browser storage no longer holds the photo
- A photo comes back on the next fault report, on the same ticket, and on its chair and checklist item; one that was sent or
  removed does not
- Images and answers of a record nobody can open are listed and can be deleted; another user's are neither listed nor deleted
- An image without a user can be taken over or deleted, and is not deleted by anything else
- After queueing, the picker's copy is gone and the gallery's original is not

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/uploads test/features/maintenance test/features/supervisor/report_fault test/features/unsent test/features/auth test/core/local_work`

## Evidence

Run on 2026-12-31 on commit `7ad4822`; the structured records are in
[the evidence file](../../tri/evidence/T-305SZFVHV3Q8S-20261231.md).

- `flutter analyze`: no issues found.
- `flutter test`: 1,827 passed. The task's own test folders: 352 passed.
- The release web build passes. An earlier attempt failed only because Git Bash rewrote the `/app/` argument.
- The first full run found two mistakes in this change, now fixed: a ticket kept its old status after an action because
  the photo list answered during the reload and
  the logout warning overflowed on a small phone with large text.
- Seen in Arabic, right to left, as pictures drawn by the test tool with the app's fonts and test data: "Not sent yet", the
  logout warning, the profile, and the note on the three forms.
- **Not checked:** a real phone, neither Android nor iPhone. That the picker's copy is gone is tested with files on a computer.
- README, `docs/decisions.md` (2026-12-31) and `docs/flows-and-gaps.md` are updated in the same pull request.
