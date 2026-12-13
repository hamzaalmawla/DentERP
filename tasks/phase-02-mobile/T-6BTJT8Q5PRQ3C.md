# T-6BTJT8Q5PRQ3C: P2.6f Route the step review from the approvals queue

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

SV-07, SV-08; US-07, US-16

## Objective

A step in the approvals queue opens the step review inside the Approvals tab; after a decision or a case completion the supervisor is back on the queue, which loads again.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how T-41EV98BY5CS09 routed the diagnosis review)
- `mobile/lib/features/supervisor/step_review/view/step_review_view.dart` (`StepReviewView(caseId, stepId, onDecided)`, T-AHS5H81K9SGD3)

## In scope

- A `cases/:caseId/steps/:stepId` sub-route of the Approvals tab building `StepReviewView` with `onDecided: (context) => context.pop()`, a path helper, and `onOpenStep` on `ApprovalsQueueView` pushing it from the item's `case_id` and `id`, then reloading the queue

## Out of scope

- The step review screen itself (T-AHS5H81K9SGD3)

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

1. Route, path helper, queue callback, router tests

## Required tests

- A step in the queue opens the step review in the tab's shell; a bad id redirects to the tab; after a decision the queue shows again and loads again

## Acceptance criteria

- The step review is reachable from the approvals queue in the running app

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
