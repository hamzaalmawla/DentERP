# T-9DGQX9EQN3HSR: P2.8e Route Chairs now from the Clinic today tab

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.8

## Priority

P1

## Risk

Low

## Assignee

N/A

## Requirements

SV-15; US-26

## Objective

A supervisor reaches Chairs now (`ChairsNowView`, T-BT8H34930R97G) from the Supervisor interface: today the screen exists and is tested but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/lib/features/supervisor/chairs_now/view/chairs_now_view.dart` (`ChairsNowView`, no arguments; it pushes its own seat-students page)

## In scope

- A route `/supervisor/clinic-today/chairs-now` (or the place clarify decides) that builds `ChairsNowView`, and an entry to it from the Clinic today tab (for example an app bar action)
- Where the entry lives is to be confirmed in clarify, together with P2.8d's question about Chairs now and Report fault

## Out of scope

- The Chairs now screen itself (T-BT8H34930R97G)
- The Clinic today screen and its route (T-BA5VN45KFABS3, T-D0KE497J09TNR)

## Dependencies

- T-BT8H34930R97G
- T-D0KE497J09TNR (P2.8d, also edits `supervisor_routes.dart`; it runs after P2.7f T-63D1WX60EQT9D and P2.7e T-16KFERYZ1YRVC; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Route test first, then the route and its entry

## Required tests

- Opening the Chairs now route as a supervisor shows `ChairsNowView`
- The entry on the Clinic today tab opens it

## Acceptance criteria

- Chairs now is reachable in the running app

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
