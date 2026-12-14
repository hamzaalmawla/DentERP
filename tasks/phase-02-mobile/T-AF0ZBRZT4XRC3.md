# T-AF0ZBRZT4XRC3: P2.7d Route the diagnosis queue from the supervisor home

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.7

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-03; US-10

## Objective

The supervisor home's "Patients waiting" row opens the diagnosis queue (`DiagnosisQueueView`, P2.7a) at `/supervisor/approvals/diagnosis-queue`, inside the Approvals tab. Back from the queue shows the home, which loads its counts again.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how T-41EV98BY5CS09 routed the approvals queue)

## In scope

- A `diagnosis-queue` sub-route of the Approvals tab building `DiagnosisQueueView()` (its default `onChooseStudent`, which pushes the student list on the same navigator, stays)
- A path helper `diagnosisQueue()`
- `onOpenDiagnosisQueue` on `SupervisorHomeView` pushing it, then refreshing the home (as `onOpenApprovals` does)

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The queue screen itself (T-6CPGRQZTA2M5B)
- The home's Referrals and clinic rows (P2.7e, P2.8d)

## Dependencies

- T-6CPGRQZTA2M5B
- T-6BTJT8Q5PRQ3C (P2.6f, also edits `supervisor_routes.dart`; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Router tests first
2. Sub-route, path helper and the home callback

## Required tests

- Tapping "Patients waiting" on the home opens the diagnosis queue at `/supervisor/approvals/diagnosis-queue`, inside the tab shell
- Assigning a waiting patient from the queue opens the student list on the same navigator and comes back to the queue
- Back from the queue shows the home, which loads its counts again

## Acceptance criteria

- The diagnosis queue is reachable from the supervisor home in the running app, inside the Approvals tab
- Back from it shows the home with fresh counts
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

Structured evidence: `tri/evidence/T-AF0ZBRZT4XRC3-20261214.md`. Latest runs: `analyze` exit 0, `supervisor-tests` exit 0.

- `analyze`: `flutter analyze` on the whole app, no issues found. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- `supervisor-tests`: `flutter test test/features/supervisor`, 389 tests passed. New router tests in `supervisor_routes_test.dart`: "Patients waiting" on the home opens the diagnosis queue at `/supervisor/approvals/diagnosis-queue` inside the tab shell (**test_sv03_patients_waiting_opens_the_diagnosis_queue**); Assign on a waiting patient pushes the student list on the same navigator (bottom navigation still shown), choosing a student and confirming assigns and comes back to the queue without the patient (**test_us10_assigning_opens_the_students_and_comes_back**); back from the queue shows the home, which loads its counts again (**test_sv02_back_from_the_diagnosis_queue_loads_the_home**); the `diagnosisQueue` path helper.
- SV-03, US-10: the diagnosis queue is reachable from the supervisor home inside the Approvals tab.
- Arabic RTL screenshot: no emulator on this machine, left for the developer.

What changed: `SupervisorRoutes` gets the `diagnosis-queue` sub-route of the Approvals tab (`DiagnosisQueueView` with its default student list), the `diagnosisQueue()` path helper and `onOpenDiagnosisQueue` on the home; the home's two pushes share one "push, then refresh the home" helper. Only the task's Expected files changed.

- README "Running everything": nothing new. docs/decisions.md: nothing to record.
