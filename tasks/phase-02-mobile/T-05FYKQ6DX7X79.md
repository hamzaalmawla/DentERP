# T-05FYKQ6DX7X79: P2.12c Open book design: supervisor home, approvals, diagnosis and step review

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (built by Zainab)

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-02, SV-04, SV-07, SV-08, SV-16, US-07, US-13, NFR-08, NFR-09

## Objective

The supervisor's home, approvals list, diagnosis review and step review have the layout agreed in the "Open book"
design: what waits for approval first and large, and a step graded and approved on one screen, still in two taps.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-28 "Open book"](../../docs/decisions.md)
- [SRS, SV-02, SV-04, SV-07, US-07, NFR-08](../../docs/SRS.md)

## In scope

- Home: the two approval counts as large buttons, my clinics today and the patient counts in grouped cards
- Approvals list, diagnoses to refer and cases to confirm: grouped rows
- Diagnosis review: the patient in the header, each section in a card, the decision in the bottom bar
- Step review: the step and the patient in the header, large images, the grade pad under them, and the common grades
  with approve and return in the bottom bar
- The shared grade input, which only the step review uses

## Out of scope

- Any change to the API, the view models' behaviour or the wording of existing texts
- Core, the packages, and the other supervisor screens

## Dependencies

- T-869HSYS0FMBTM (P2.12b Open book design: student home, case and step screens)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/widgets/`
- `mobile/lib/shared/grading/`
- `mobile/lib/features/supervisor/home/view/`
- `mobile/lib/features/supervisor/approvals/view/`
- `mobile/lib/features/supervisor/step_review/view/`
- `mobile/l10n/supervisor/home/`
- `mobile/l10n/supervisor/approvals/`
- `mobile/l10n/supervisor/step_review/`
- `mobile/test/shared/`
- `mobile/test/features/supervisor/`
- `mobile/test/features/sensor/`
- `docs/decisions.md`

## Implementation steps

1. Shared row, decision buttons and grade input
2. Home and the lists
3. Diagnosis review and step review

## Required tests

- Every item of SV-02, SV-04 and SV-07 is still on its screen, in Arabic and English
- A graded step is approved in two taps after opening, without scrolling, also on a small phone with an alert banner
- Nothing overflows on a 360 pixel phone with large text

## Acceptance criteria

- All tests above and the whole mobile suite pass
- The screens are checked in Arabic on a phone

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-05FYKQ6DX7X79-20261228.md` (`l10n`, `analyze`, `tests-1-of-2`, `tests-2-of-2`; the
suite runs in two shards that together are the whole of `flutter test`).

- The first full run had one failure: `test_us07_approving_returns_to_the_queue_without_the_step` tapped a pad key that
  is now below the fold. The test scrolls to the key first; its expectations are unchanged. The later runs pass.
- Checked in Arabic on a phone (1080 x 2400, Android, 2026-12-28): the home with and without clinics today, approvals
  (steps, diagnoses), step review with a short and a long step name, diagnosis review from top to bottom, cases to
  confirm, diagnoses to refer; and two layouts of P2.12b: the student home with sessions today and with a returned step.
- Not seen on the phone: an X-ray inside a diagnosis (the demo diagnosis opened has none), a case with an alert
  banner, English and large text. The widget tests cover these.
- The phone used a temporary copy of the server and data, removed afterwards: the local server ran code older than
  `cases/to-complete/`, so the supervisor home shows its error state there until that server is updated and migrated.
- Existing tests changed because the layout moved what they look for: the step review title and patient are now one
  header, present and absent are two texts, and the X-ray is scrolled into view before the tap. No test was removed.
- README: no change. `docs/decisions.md`: one entry, 2026-12-28.
- Found, not fixed: in Arabic, file numbers draw backwards (`2026-000013` shows as `000013-2026`) in every text that
  puts `{fileNo}` in a sentence.
