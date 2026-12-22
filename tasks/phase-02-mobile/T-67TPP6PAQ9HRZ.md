# T-67TPP6PAQ9HRZ: P2.5d Open the student Case screen from the work card, Home and notifications

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.5

## Priority

P1

## Risk

Low

## Assignee

Zainab19hm

## Requirements

ST-02, ST-08, ST-09, ST-14; US-06 (clinical), US-08

## Objective

The Case screen (`CaseView(caseId)`, P2.5b) opens from everywhere a student meets a case: a case on the Work card screen, a returned or waiting step on the Home, and a `case` notification. It opens under the Work cards tab at `/student/work-cards/cases/<caseId>`, the location `notification_target.dart` already gives for the target `case`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/student/student_routes.dart` (`StudentHomeView.onOpenCase`)
- `mobile/lib/features/student/workcards/view/work_cards_routes.dart` (`WorkCardDetailView.onOpenCase`)
- `mobile/lib/features/student/cases/view/case_view.dart` (it pushes `StepSubmitView` itself with `Navigator.push`)

## In scope

- The route `cases/:caseId` under the Work cards tab, listed before `:cardId`
- `onOpenCase` of the Home and of the Work card screen

**One after the other, not in parallel:** the routing follow-up of the diagnosis wizard (T-5ZZN6SM9CE9M2, P2.4d) edits `student_routes.dart` and `student_routes_test.dart` too. Whichever starts second branches from a `main` that has the first.

## Out of scope

- Any change inside `features/student/cases/`
- A route of its own for a step
- The diagnosis wizard's routes

## Dependencies

- T-A54KH4615ZDA4 (P2.5b Case screen and step submit with photos)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/student/workcards/view/work_cards_routes.dart`
- `mobile/test/core/router/student_routes_test.dart`
- `mobile/test/core/router/notifications_tabs_test.dart`

## Implementation steps

1. Route tests first
2. The route and the two callbacks

## Required tests

- A case on the Work card screen opens `CaseView` inside the tab in Arabic RTL; back returns to the card
- A returned step on the Home opens its case
- A `case` notification opens the case
- `/student/work-cards/<cardId>` still opens the Work card screen

## Acceptance criteria

- The Case screen is reachable in the running app from the work card, the Home and a notification
- Every case in Required tests passes; `flutter analyze` is clean
- Arabic RTL screenshot (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/router test/features/student`

## Evidence

Structured evidence: `tri/evidence/T-67TPP6PAQ9HRZ-20261222.md`. All exit 0: `l10n`, `analyze`, `test`. Flutter 3.50.2.

- `l10n`: `merge_arb` and `gen-l10n`.
- `analyze`: `flutter analyze`, no issues found.
- `test`: `flutter test test/core/router test/features/student`, 270 passed.

Required tests (`student_routes_test.dart` unless said otherwise; they run the whole app as a student):
- From the work card, in Arabic RTL, back to the card: **test_st08_a_case_opens_from_the_work_card_in_arabic_rtl**.
- From a returned step on the Home: **test_st02_a_returned_step_opens_its_case**.
- From a notification: **test_us24_a_case_notification_opens_the_case**, **test_us24_a_case_notification_on_the_home_opens_the_case**, and a push in `notifications_tabs_test.dart`: **test_us24_opening_a_case_push_shows_the_case_to_a_student**.
- `/student/work-cards/<cardId>` still opens the card: **test_st12_a_work_card_opens_under_the_tab**.
- A case id that is not a number goes back to the Work cards tab: "a case id that is not a number goes back to the tab".

Choices made:
- The case's route is in `student_routes.dart` and is passed to `WorkCardsRoutes.roleTab`, so the work cards feature does not import the cases feature.
- From the work card the case is pushed over the card, and the card loads again on the way back (a sent step changes its progress).
- From the Home and from a notification the app moves to the Work cards tab, so back shows the work cards, not the Home.

Not done: the Arabic RTL screenshot. No emulator on this machine; it is left to the developer.
