# T-AHS5H81K9SGD3: P2.6d Step review, grading and case complete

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

High

## Assignee

Zainab19hm

## Requirements

SV-07, SV-08; US-07, US-16

## Objective

A supervisor reviews a step (photos full screen with zoom, student note, grade input), approves in two taps after opening or returns it, and confirms a case complete when all its steps are approved.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/step_review/`

## Out of scope

- Grade input widget itself (P2.6b)

## Dependencies

- T-6CRPYRFRTJZMN (P2.6c Approvals queue and diagnosis review)
- T-4H8GFWBXXNK6W (P2.6b Grade input widget)
- T-0ZFBKS1WMD8VT (P1.15 Grading schemes in the lookups: the step only carries `grading_scheme_id`)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/step_review/`
- `mobile/test/features/supervisor/step_review/`
- `mobile/l10n/supervisor/step_review/`

## Implementation steps

1. Step review, approve / return
2. Confirm case complete

## Required tests

- A widget test counts 2 taps for a normal approval
- Complete shown only when all steps are approved
- test_us07_*, test_us16_*

## Acceptance criteria

- US-07 and US-16 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/step_review`

## Evidence

Structured evidence: `tri/evidence/T-AHS5H81K9SGD3-20261213.md`. `gen-l10n` exit 0, `analyze` exit 0, `step-review-tests` exit 0, `full-tests` exit 0, each on the first recorded run.

- `gen-l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/step_review/step_review_{ar,en}.arb` fragments (40 strings each) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `step-review-tests`: `flutter test test/features/supervisor/step_review`, 52 tests passed: repository (GET `cases/{id}/`, `patients/{id}/`, `media/{id}/`; POST `steps/{id}/approve/` with `grade_value` for a number and `grade_code` for a code or pass / fail, `steps/{id}/return/` with the comment, `cases/{id}/complete/`; `invalid_grade` and `steps_not_approved` thrown as `ApiError`), model (the step and its scheme from the case and `Lookups.gradingScheme`; approve needs a grade that fits the scheme; a step without a scheme is approved without a grade; a scheme missing from the lookups blocks approval; **complete only when every step is approved and the case is open**; only a submitted step of an open case can be decided; the given grade read back), ViewModel with in-memory fakes (load; approve sends the grade and locks the step; nothing sent without a fitting grade; approving the last step makes the case ready, an earlier one does not; **return without a comment refused before the server**; return trimmed; a refused approve keeps the grade; complete closes the case; complete not sent while a step waits; refused complete; a missing scheme refreshes the lookups; load failure and retry) and views (Arabic RTL with the alert banner, step, case, tooth, photos, note and the 0–10 number pad; photo full screen in an `InteractiveViewer`; no note / no photos; **test_us07_numeric_grade_approval_takes_2_taps_after_opening**, the same for code chips and pass / fail (a counter around every tap: 2 taps, then the approve is sent with the grade); approve disabled until a grade fits; one tap without a scheme; missing scheme blocks and refreshes; after an approval that leaves the case waiting the screen closes; **test_us07_return_blocked_without_a_comment**; return with a comment; `comment_required`, `invalid_grade` and `steps_not_approved` from the server shown localized; **test_us16_approving_the_last_step_offers_complete**, **test_us16_confirm_case_complete** (confirm dialog, then completed), cancel completes nothing, **test_us16_complete_hidden_while_a_step_is_not_approved**, an approved step shows its grade, load failure with retry, a step no longer in the case, English LTR).
- `full-tests`: the full `flutter test` (741 tests, including the directional-layout scan) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- US-07 criteria on the phone: an approval with a grade is 2 taps after opening (the grade input and approve stay fixed under the scrolling step, so neither needs a scroll); a return needs a comment. The queue listing only my courses and the student notification within a minute are the server's (SV-07, SYS-03).
- US-16 criteria on the phone: after the last step is approved the screen stays open and offers "Confirm case complete"; confirming calls `POST cases/{id}/complete/`, and the server completes the case, the referral and the plan item and notifies the referring clinic.
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is routed (follow-up T-6BTJT8Q5PRQ3C), and there is no emulator on this machine, so the Arabic screenshot is left for the developer.

What was built: `features/supervisor/step_review/` with `StepReviewRepository` (on the API client), `StepReview` (step inside its case, scheme from the lookups, `withStep` working out `ready_to_complete` by the server's rule so an approval needs no second request), `approveRequest`, `StepReviewViewModel` (family on `(caseId, stepId)`: the API reads a step only through its case; grade, approve, return, complete, refresh lookups; one action at a time), `stepPhotoLinksProvider`, `StepReviewView` with `StepReturnCommentDialog`, and `StepPhotoStrip` / `StepPhotoFullScreen` (the pattern of the diagnosis review's X-rays; no new package). The grade input is the shared `GradeInput` (P2.6b); errors go through `localizedMessage`.

Follow-ups (outside this task's Expected files):
- T-6BTJT8Q5PRQ3C (P2.6f): route the step review from the approvals queue (`onOpenStep` in `supervisor_routes.dart`). Until then steps in the queue stay not tappable.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.6d Step review, grading and case complete done.
- docs/decisions.md: nothing to record.
