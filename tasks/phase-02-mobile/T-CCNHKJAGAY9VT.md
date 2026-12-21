# T-CCNHKJAGAY9VT: P2.9f Route the Maintenance Tickets tab to the ticket list

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.9

## Priority

P1

## Risk

Low

## Assignee

N/A

## Requirements

MT-05, MT-06; US-19

## Objective

A technician opens the Tickets tab of the Maintenance interface and sees the ticket list (`MaintenanceTicketsView`, T-82P31X0F08WNH) instead of the placeholder; today the screen exists and is tested but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/tickets/view/maintenance_tickets_view.dart` (`MaintenanceTicketsView`, no arguments; it pushes `TicketDetailView(ticketId:, chairId:)` itself with `Navigator.push`)

## In scope

- The Tickets `RoleTab` in `maintenance_routes.dart` builds `MaintenanceTicketsView` instead of `PlaceholderTab`
- Whether ticket detail also gets its own route (`/maintenance/tickets/:id?chair=13`, for a "ticket opened" notification to open it, SYS-03) is to be confirmed in clarify; the API has no single-ticket read, so the route needs the chair id too

## Out of scope

- The ticket list and ticket detail screens (T-82P31X0F08WNH)
- Mapping `ticket_status` and `note_required` to their own messages in `core/api/api_error_messages.dart` (today they show the generic message; the screens check the note before sending)

## Dependencies

- T-82P31X0F08WNH

P2.4d (T-1AMHC4227AJ23), P2.9d (T-1296ZN6KPWKT2) and P2.9e (T-8AV0GD4EKZRE3) also edit `maintenance_routes.dart`: run them one after the other, never in parallel.

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/test/features/maintenance/maintenance_routes_test.dart`

## Implementation steps

1. Route test first, then replace the Tickets placeholder

## Required tests

- Opening `/maintenance/tickets` as a technician shows `MaintenanceTicketsView`
- The other tabs are unchanged

## Acceptance criteria

- The ticket list and ticket detail are reachable in the running app from the Maintenance interface

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

N/A
