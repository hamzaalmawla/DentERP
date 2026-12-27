# T-F7ACNAMJ8T5J0: The diagnosis form says what is missing

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-05; ST-06; US-11

## Objective

The diagnosis form always says what is missing, where the student is looking, and marks a step as done only when something was filled in.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- "Next" on an incomplete step scrolls to the first problem and names it (gap G9)
- "Submit" names what is missing, and points to the supervisor choice when that is all that is left (gap G9)
- In the review, a step left empty is not ticked (gap G17, second half)

## Out of scope

- The "Start or continue the diagnosis" button on the patient's record (gap G17, first half)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- mobile/l10n/student/diagnosis/
- mobile/lib/features/student/diagnosis/
- mobile/test/features/student/diagnosis/
- docs/flows-and-gaps.md

## Implementation steps

1. Widget tests. 2. Scroll to the first problem and the messages. 3. The review's marks. 4. The gaps document.

## Required tests

Next with an unanswered question far down the page brings it into view and says so; submitting with no supervisor names the supervisor; submitting with several problems names the first and its step; an empty optional step has no tick; Arabic and English.

## Acceptance criteria

- Pressing Next or Submit with something missing always shows a message on the screen
- The first question without an answer is visible after pressing Next
- An empty step in the review looks different from a filled one

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-F7ACNAMJ8T5J0-20261227.md`:

- mobile-analyze: no issues. mobile-tests: 1,604 passed.

The new widget tests (Arabic and English, on a short screen) failed on the old code: five of six. Not run
on a phone. No backend code changed.
