# T-6BTJT8Q5PRQ3C: P2.6f Route the step review from the approvals queue

## Status

In Progress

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

SV-07, SV-08; US-07, US-16

## Objective

A step in the approvals queue opens its review (`StepReviewView`, P2.6d) at `/supervisor/approvals/cases/:caseId/steps/:stepId`, inside the Approvals tab (bottom navigation stays visible). After an approve, a return or a case completion the supervisor is back on the queue, which loads again without the decided step. A path whose case or step id is not a number goes back to the Approvals tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how T-41EV98BY5CS09 routed the diagnosis review)
- `mobile/lib/features/supervisor/step_review/view/step_review_view.dart` (`StepReviewView(caseId, stepId, onDecided)`, T-AHS5H81K9SGD3)

## In scope

- A `cases/:caseId/steps/:stepId` sub-route of the Approvals tab building `StepReviewView(caseId, stepId, onDecided: pop)`, with the same non-numeric-id redirect as `diagnoses/:id`
- A path helper `stepReview(caseId, stepId)`
- `onOpenStep` on `ApprovalsQueueView` pushing that route from the item's `case_id` and `id`, then reloading the queue (as `onOpenDiagnosis` does)

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The step review screen itself (T-AHS5H81K9SGD3)
- An item with no `case_id` stays not tappable

## Dependencies

- T-AHS5H81K9SGD3

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Router tests first (Required tests)
2. Sub-route, path helper and `onOpenStep` in `SupervisorRoutes`

## Required tests

- The steps row of the home opens the queue; a step in it opens the step review at `/supervisor/approvals/cases/:caseId/steps/:stepId`, inside the tab shell
- Approving the step returns to the queue, which loads again without it
- Returning the step (with a comment) returns to the queue the same way
- Back from the review returns to the queue
- A non-numeric case id or step id goes back to the Approvals tab
- The existing diagnosis-review routes still pass

## Acceptance criteria

- A supervisor reaches the step review from the approvals queue in the running app, inside the Approvals tab
- After a decision the app is back on the queue and the decided step is gone from it
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
