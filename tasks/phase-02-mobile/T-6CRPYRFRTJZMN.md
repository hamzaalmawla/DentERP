# T-6CRPYRFRTJZMN: P2.6c Approvals queue and diagnosis review

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.6

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-04; US-13

## Objective

A supervisor sees diagnoses and steps waiting (filter by clinic) and reviews a diagnosis read-only (chart in read mode, X-rays full screen), then approves it or returns it with a required comment.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/approvals/`

## Out of scope

- Step review (P2.6d)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)
- T-EET752DWHG5RC (P2.4c Clinical widgets: dental chart and periodontal indices)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/approvals/`
- `mobile/test/features/supervisor/approvals/`
- `mobile/l10n/supervisor/approvals/`

## Implementation steps

1. Queue, diagnosis review, approve / return

## Required tests

- Return blocked without a comment
- API error codes shown localized
- test_us13_*

## Acceptance criteria

- US-13 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/approvals`

## Evidence

Structured evidence: `tri/evidence/T-6CRPYRFRTJZMN-20261213.md`. `l10n` exit 0, `analyze` exit 0, `test` exit 0, each on the first run.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/approvals/approvals_{ar,en}.arb` fragments (51 strings each) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test`: `flutter test test/features/supervisor/approvals`, 45 tests passed: repository (GET `approvals/`, `clinics/`, `diagnoses/{id}/`, `patients/{id}/`, `media/{id}/`; POST `approve/` and `return/` with the comment; `comment_required` and `own_work` thrown as `ApiError`), model (clinic options only for clinics with items, by number; clinic and type filters keep the server order; a stale clinic filter falls back to all; sections named from the lookups; only a submitted diagnosis can be decided; a blank comment is not a comment), ViewModels with an in-memory fake (queue opened on a type, refresh keeps the filter, load failure; review loads diagnosis, patient and lookups; approve locks; return sends the trimmed comment; **return without a comment blocked before the server**; a refused decision keeps the diagnosis and gives the error; no second decision) and views (queue in Arabic RTL and English LTR, filter by clinic, filtered empty, empty, **API error codes shown localized** with retry, steps not tappable yet, diagnosis opens its review and the queue reloads; review shows every section read-only in Arabic RTL with the alert banner, read-only chart and indices, X-ray full screen, approve after confirming, cancel approves nothing, **test_us13_return_blocked_without_a_comment** (send disabled, error text, nothing sent), return with a comment, `own_work` and `comment_required` from the server shown localized, load failure with retry, approved diagnosis shows its status and no actions, previous return comment shown, English LTR).
- Full `flutter test` (647 tests, including the directional-layout scan) also passed. Run with Flutter 3.50.2 / Dart 3.14.2 (`C:\dev\flutter-3.50.2\flutter`; the `flutter` on PATH on this machine is 3.41 and cannot resolve the app).
- US-13 criteria: approval locks the diagnosis (the server does; the screen then shows Approved and no actions); a return needs a comment (blocked in the dialog and in the ViewModel, and the server's `comment_required` is shown localized) and sends it back as Returned; logging with name and time is the server's (SYS-05).
- Arabic RTL is checked by widget tests only: the screens are not reachable in the app until they are routed (follow-up T-41EV98BY5CS09), so no emulator screenshot yet.

What was built: `features/supervisor/approvals/` with `ApprovalsRepository`, `buildApprovalsQueue` (filters run on the phone over the one `GET approvals/` list, so switching clinic or type needs no request), `DiagnosisReview` (sections named from the cached lookups), `ApprovalsQueueViewModel` (family on the initial type, so the home's Diagnoses / Steps rows open it filtered), `DiagnosisReviewViewModel` (approve, return with comment; one decision at a time), `xrayLinksProvider`, `ApprovalsQueueView`, `DiagnosisReviewView` with `ReturnCommentDialog`, and `XrayStrip` / `XrayFullScreen` (`Image.network` on the signed link in an `InteractiveViewer`; no new package).

Follow-ups (outside this task's Expected files):
- T-41EV98BY5CS09 (P2.6e): route the supervisor home, the queue and the review on the Approvals tab. Until then `ApprovalsQueueView` pushes the review with `Navigator` when no `onOpenDiagnosis` is given.
- T-D90Q2R4AHEKBQ (P1.16): `ApprovalItem` has only `patient_id` and `student_id`, so queue rows say "Patient no. {id}"; the review shows the patient's name and file number from `GET patients/{id}/`.
- Steps in the queue are listed but not tappable until the step review (P2.6d) passes `onOpenStep`.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.6c Approvals queue and diagnosis review done.
- docs/decisions.md: nothing to record.
