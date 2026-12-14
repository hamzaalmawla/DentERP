# T-16KFERYZ1YRVC: P2.7e Route the referral screens and New referral from an approved diagnosis

## Status

In Progress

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

SV-05, SV-06; US-14, US-15

## Objective

The Referrals tab (`/supervisor/referrals`) shows the referral inbox and sent list (`ReferralsView`, P2.7b). Assigning an accepted referral opens its eligible students at `/supervisor/referrals/:id/assign` and comes back to the list, which loads again. On the review of an **approved** diagnosis, a "Refer plan items" button opens New referral (`CreateReferralView`) at `/supervisor/referrals/new/:diagnosisId`; once the referral is created the supervisor lands on the Referrals tab's sent list. The home's Referrals row goes to the Referrals tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (the Referrals tab is still a `PlaceholderTab`; how T-41EV98BY5CS09 routed the diagnosis review)
- `mobile/lib/features/supervisor/referrals/view/` (`ReferralsView(onAssign)`, `AssignReferralView(referralId)` popping `true` once assigned, `CreateReferralView(diagnosisId, onCreated)`, T-B71DJ9P10FG64)
- `mobile/lib/features/supervisor/approvals/view/diagnosis_review_view.dart` (`DiagnosisReviewView(diagnosisId, onDecided)`, T-41EV98BY5CS09)

## In scope

- The Referrals tab builds `ReferralsView(onAssign: ...)`; the `:id/assign` sub-route builds `AssignReferralView(referralId)`, which pops `true` once assigned, and the list loads again
- The `new/:diagnosisId` sub-route builds `CreateReferralView(diagnosisId, onCreated: ...)`; `onCreated` goes to the Referrals tab on the sent list
- An optional `onRefer` callback on `DiagnosisReviewView`: when it is set and the diagnosis is approved, a "Refer plan items" button shows (new string in `mobile/l10n/supervisor/approvals/`, Arabic and English); the routes set it to push `new/:diagnosisId`
- `onOpenReferrals` on the home going to the Referrals tab
- Path helpers for the new routes; non-numeric ids go back to the Referrals tab

Decided 2026-12-14: the entry to New referral is the approved diagnosis's review. The case finder (not built in Release 1) may add a second entry later as its own task.

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The referral screens themselves (T-B71DJ9P10FG64)
- The case finder screen and any entry from it
- Names on referral cards (new task "Patient and student names on referral cards and the transfer screen")

## Dependencies

- T-B71DJ9P10FG64
- T-AF0ZBRZT4XRC3 (P2.7d, also edits `supervisor_routes.dart`; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`
- `mobile/lib/features/supervisor/approvals/view/diagnosis_review_view.dart`
- `mobile/test/features/supervisor/approvals/approvals_views_test.dart`
- `mobile/l10n/supervisor/approvals/approvals_ar.arb`
- `mobile/l10n/supervisor/approvals/approvals_en.arb`

## Implementation steps

1. View test for the "Refer plan items" button, router tests
2. `onRefer` and the button on `DiagnosisReviewView`; the strings
3. The Referrals tab, its sub-routes and path helpers; the home's Referrals row

## Required tests

- The Referrals tab shows the inbox and sent list in Arabic RTL
- Assign on an accepted referral opens `/supervisor/referrals/:id/assign`; choosing a student comes back to the list, which loads again
- The review of an approved diagnosis shows "Refer plan items" when `onRefer` is set; a submitted or returned diagnosis does not; without `onRefer` the button never shows
- "Refer plan items" opens `/supervisor/referrals/new/:diagnosisId`; creating the referral lands on the Referrals tab's sent list
- The home's Referrals row opens the Referrals tab
- Non-numeric ids go back to the Referrals tab

## Acceptance criteria

- The referral inbox, sent list, assign and New referral are reachable in the running app
- New referral is offered only for an approved diagnosis
- The new strings exist in Arabic and English
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
