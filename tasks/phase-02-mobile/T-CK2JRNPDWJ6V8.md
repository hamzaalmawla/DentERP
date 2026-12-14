# T-CK2JRNPDWJ6V8: P2.8f Route Report fault in the Supervisor interface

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

SV-13

## Objective

A supervisor reaches Report fault (`ReportFaultView`, T-2SSMR7RQBNBK9) from the Supervisor interface: today the screen exists and is tested but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/lib/features/supervisor/report_fault/view/report_fault_view.dart` (`ReportFaultView`, no arguments; after a report it clears its form, so it works as a pushed page or a tab)

## In scope

- A route `/supervisor/clinic-today/report-fault` (or the place clarify decides) that builds `ReportFaultView`, and an entry to it (for example an app bar action on Clinic today or Chairs now; the string `reportFaultTitle` exists for its label)
- Where the entry lives is to be confirmed in clarify, together with P2.8d's and P2.8e's questions about Chairs now and Report fault

## Out of scope

- The Report fault screen itself (T-2SSMR7RQBNBK9)
- Opening the form with a chair already chosen (from a chair card on Chairs now): a later task if the clinic wants it

## Dependencies

- T-2SSMR7RQBNBK9
- T-9DGQX9EQN3HSR (P2.8e, also edits `supervisor_routes.dart`; it runs after P2.8d T-D0KE497J09TNR, P2.7f T-63D1WX60EQT9D and P2.7e T-16KFERYZ1YRVC; run one after the other)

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

- Opening the Report fault route as a supervisor shows `ReportFaultView`
- The entry opens it

## Acceptance criteria

- Report fault is reachable in the running app

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
