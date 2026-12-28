# T-C7HNB2SX01PN5: P2.12d Patient file numbers read left to right in the Arabic app

## Status

In Progress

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

Low

## Assignee

Zainab19hm

## Requirements

NFR-08, NFR-09

## Objective

A patient's file number reads `2026-000013` everywhere in the mobile app, in Arabic and in English. Before this task
the two groups of digits changed places in an Arabic sentence, and the number was drawn as `000013-2026`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS, NFR-08, NFR-09](../../docs/SRS.md)

## In scope

- The number has its own direction (Unicode U+2068 and U+2069, as `work_card_title.dart` already does) in every text
  with `{fileNo}`, in both languages
- The same around a file number inside a text the server wrote: the notification list, the student home and the tray
  notification the app shows itself

## Out of scope

- The wording of any text, the API and the stored values
- `mobile/lib/core/`, `mobile/l10n/core/` and the packages
- The dashboard, and pushes Android draws itself while the app is closed

## Dependencies

- T-05FYKQ6DX7X79 (P2.12c Open book design: supervisor home, approvals, diagnosis and step review)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/l10n/student/`
- `mobile/l10n/supervisor/`
- `mobile/lib/shared/text/`
- `mobile/lib/features/notifications/`
- `mobile/lib/features/student/home/view/`
- `mobile/test/shared/text/`
- `mobile/test/features/`

## Implementation steps

1. Tests that read the drawn order from the text layout
2. Isolate the number in the ARB texts
3. Isolate the numbers inside the server's notification texts

## Required tests

- Every text with a file number draws the year left of the number, in Arabic and English
- The texts are otherwise the same as before, character for character
- No text with `{fileNo}` can be added without the isolate
- A notification with a file number draws it in the right order; one without is unchanged

## Acceptance criteria

- Every file number the app draws reads `2026-000013` in Arabic and English
- `flutter analyze` and the whole mobile suite pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-C7HNB2SX01PN5-20261228.md`, all exit 0: `l10n`, `analyze` (no issues) and the full
`flutter test` in three parts that together cover `mobile/test/`: `test-student` (316 passed), `test-supervisor` (478
passed), `test-rest` (946 passed).

- The new tests read the position of every character from the text layout. Before the fix they failed in Arabic for all
  nine texts with `{fileNo}`, for the notification list and for the student home.
- `file_numbers_test.dart` also compares each text with its old wording in both languages, and fails when a new text has
  `{fileNo}` without the isolate.
- No existing test was changed.
- The texts were also drawn with the app's own font, in Arabic and English, and looked at in a picture. Not checked on a
  phone.

Not covered: a push that arrives while the app is closed is drawn by Android from the server's text, so its file number
can still turn around. That needs the two characters in the backend's text.

The branch starts from T-05FYKQ6DX7X79 (`claude/supervisor-open-book-f016c7` at b4a0cfa), so it is merged after it.
