# T-94ZT6PTJEGPAF: P2.12f Work card year order and empty progress heading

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

P2

## Risk

Low

## Assignee

Zainab19hm

## Requirements

ST-07, US-08, NFR-08

## Objective

A work card's title shows its academic year as `2026–2027` in Arabic, and the card of a course with no case types has no
empty "Progress by case type" heading. Both were seen on a phone on 2026-12-29: the default term's name,
`2026–2027 الفصل الأول (Fall)`, was drawn with the year as `2027–2026`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS, ST-07, US-08, NFR-08](../../docs/SRS.md)

## In scope

- The title gives the year range inside the term's name its own direction (Unicode U+2068 and U+2069)
- The detail screen leaves the heading out when there is no case type under it

## Out of scope

- The term's name, the API and the wording
- Time ranges and the dashboard

## Dependencies

- T-678CV65EX5R0F (P2.12e A work card with no required cases does not look finished)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/workcards/view/`
- `mobile/test/features/student/workcards/`

## Implementation steps

1. Tests for the drawn order of the year and for the heading
2. The title and the detail screen

## Required tests

- The year is drawn in order in Arabic and English, for a term's name with Arabic words and for one without
- The title reads the same as before, character for character, apart from the two direction characters
- The heading is there with case types and not there without

## Acceptance criteria

- The title reads `2026–2027` in both languages
- `flutter analyze` and the whole mobile suite pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Not started.
