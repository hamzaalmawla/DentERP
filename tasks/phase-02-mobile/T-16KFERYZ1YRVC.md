# T-16KFERYZ1YRVC: P2.7e Route the referral screens and New referral from an approved diagnosis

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

Structured evidence: `tri/evidence/T-16KFERYZ1YRVC-20261214.md`. Latest runs: `analyze` exit 0, `supervisor-tests` exit 0 (a first `analyze` run failed on import order in the two routing files; fixed and run again).

- `analyze`: `flutter analyze` on the whole app, no issues found. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- `supervisor-tests`: `flutter test test/features/supervisor`, 403 tests passed.
  - View tests in `approvals_views_test.dart` (group "refer plan items (P2.7e)", appended at the end of the file): an approved diagnosis shows "Refer plan items" next to its status when `onRefer` is set, and tapping it calls `onRefer` (**test_sv05_an_approved_diagnosis_offers_refer_plan_items**); the English string; a submitted, returned or draft diagnosis does not show it; without `onRefer` it never shows.
  - Router tests in `supervisor_routes_test.dart`: the Referrals tab shows the inbox and the sent list in Arabic RTL (**test_sv06_referrals_tab_shows_the_inbox_and_sent_list**); Assign on accepted referral 2 opens `/supervisor/referrals/2/assign` inside the tab shell, choosing a student and confirming comes back to the list, which loads again (**test_us15_assign_opens_the_students_and_comes_back**); "Refer plan items" on an approved diagnosis's review opens `/supervisor/referrals/new/1` (**test_sv05_refer_plan_items_opens_new_referral**), and a diagnosis still waiting shows no button; creating the referral lands on `/supervisor/referrals?list=sent` with the sent list shown and the new referral on it (**test_us14_creating_a_referral_lands_on_the_sent_list**); the home's Referrals row opens the Referrals tab on the inbox; non-numeric ids in `:id/assign` and `new/:diagnosisId` go back to the Referrals tab; the path helpers.
- SV-05, SV-06, US-14, US-15: the referral inbox, sent list, assign and New referral are reachable; New referral only from an approved diagnosis.
- Strings: `approvalsReferPlanItems` in `l10n/supervisor/approvals/` (Arabic "إحالة بنود الخطة", English "Refer plan items").
- Arabic RTL screenshot: no emulator on this machine, left for the developer.

What changed: the Referrals tab builds `ReferralsView` (Assign pushes `:id/assign`, `AssignReferralView` pops `true` and the list loads again); `new/:diagnosisId` builds `CreateReferralView`, whose `onCreated` reloads the sent list and goes to `/supervisor/referrals?list=sent`; `DiagnosisReviewView` gets the optional `onRefer` and the "Refer plan items" button (approved only); the home's Referrals row goes to the tab; path helpers `referralAssign`, `newReferral`, `referralsSent`. "Refer plan items" uses `go`, so New referral opens in the Referrals tab (its back goes to the inbox) and the Approvals tab keeps the review on its stack.

- **One file outside the Expected files**: `mobile/lib/features/supervisor/referrals/view/referrals_view.dart` gets an optional `initialDirection` (default the inbox, so existing callers and tests are unchanged). `ReferralsView` always opened on the inbox, so "lands on the sent list" could not be done from the routes alone. Covered by the router test above; the PR says so.
- README "Running everything": nothing new. docs/decisions.md: nothing to record.
