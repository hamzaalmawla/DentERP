# T-16KFERYZ1YRVC: P2.7e Route the referral screens and New referral from an approved diagnosis

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

SV-05, SV-06; US-14, US-15

## Objective

The Referrals tab of the Supervisor interface shows the referral inbox and sent list; assigning an accepted referral opens its eligible students inside the tab; and a supervisor who has approved a diagnosis can open "New referral" for it, landing back on the referrals once it is sent.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (the Referrals tab is still a `PlaceholderTab`; how T-41EV98BY5CS09 routed the diagnosis review)
- `mobile/lib/features/supervisor/referrals/view/` (`ReferralsView(onAssign)`, `AssignReferralView(referralId)` popping `true` once assigned, `CreateReferralView(diagnosisId, onCreated)`, T-B71DJ9P10FG64)
- `mobile/lib/features/supervisor/approvals/view/diagnosis_review_view.dart` (`DiagnosisReviewView(diagnosisId, onDecided)`, T-41EV98BY5CS09)

## In scope

- The Referrals tab builds `ReferralsView`, with `onAssign` pushing a `:id/assign` sub-route that builds `AssignReferralView` and pops `true` back to the list
- A `new/:diagnosisId` sub-route building `CreateReferralView` with `onCreated` going back to the referrals (sent tab), and path helpers for both routes
- An entry to "New referral" for an approved diagnosis: a "Refer plan items" action on the diagnosis review once the diagnosis is approved (callback on `DiagnosisReviewView`, wired in the routes); to be confirmed in clarify whether the entry should instead (or also) come from the case finder

## Out of scope

- The referral screens themselves (T-B71DJ9P10FG64)
- The case finder screen
- Showing the patient's name on referral cards (the `Referral` schema carries only `patient_id`; that would be a backend change)

## Dependencies

- T-B71DJ9P10FG64

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`
- `mobile/lib/features/supervisor/approvals/view/diagnosis_review_view.dart`
- `mobile/test/features/supervisor/approvals/approvals_views_test.dart`
- `mobile/l10n/supervisor/approvals/`

## Implementation steps

1. Referrals tab, assign and create routes, path helpers
2. "Refer plan items" on an approved diagnosis review
3. Router and view tests

## Required tests

- The Referrals tab shows the inbox; assign opens the eligible students in the tab's shell and, once assigned, the list shows again and loads again
- A bad referral or diagnosis id redirects to the tab
- An approved diagnosis offers "Refer plan items", which opens New referral; a submitted one does not

## Acceptance criteria

- The referral inbox, sent list, assign and New referral are reachable in the running app

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
