# T-CCNHKJAGAY9VT: P2.9f Route the Maintenance Tickets tab to the ticket list

## Status

Done

## Specification status

Specified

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

Zainab19hm

## Requirements

MT-05, MT-06; US-19

## Objective

The Tickets tab of the Maintenance interface (`/maintenance/tickets`) shows the ticket list (`MaintenanceTicketsView`, P2.9c) instead of the placeholder. A ticket in it opens its detail inside the tab; back returns to the list. No Maintenance tab shows a placeholder any more.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/tickets/view/maintenance_tickets_view.dart` (`MaintenanceTicketsView`, no arguments; it pushes `TicketDetailView(ticketId:, chairId:)` itself with `Navigator.push`)

## In scope

- The Tickets `RoleTab` builds `MaintenanceTicketsView`

Decided at clarify (2026-12-21): no ticket detail route here. A notification carries only `ticket:<id>`, while the detail needs the chair id and the API has no single-ticket read, so finding the chair is work of its own (follow-up task). Until then a ticket notification opens the Notifications tab, as today.

The three maintenance routing tasks edit `maintenance_routes.dart` and run one after another: P2.9d → P2.9e → P2.9f.

## Out of scope

- The ticket list and ticket detail screens (T-82P31X0F08WNH)
- Opening a ticket from a notification (follow-up task)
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

- The Tickets tab shows `MaintenanceTicketsView`, not the placeholder
- A ticket opens `TicketDetailView` inside the tab shell; back returns to the list
- A ticket notification still opens the Notifications tab

## Acceptance criteria

- The ticket list and ticket detail are reachable in the running app from the Tickets tab
- No tab of the Maintenance interface is a placeholder
- Every case in Required tests passes in `flutter test test/features/maintenance`; `flutter analyze` is clean
- Arabic RTL screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

Structured evidence: `tri/evidence/T-CCNHKJAGAY9VT-*.md` (Flutter 3.50.2).

- `l10n`: `merge_arb` and `gen-l10n`, exit 0.
- `mobile-analyze`: `flutter analyze`, no issues.
- `mobile-test-maintenance`: `flutter test test/features/maintenance`, 153 passed. New: the Tickets tab shows the ticket list (no placeholder), a ticket opens its detail inside the tab and comes back (both failed before the change), and a ticket notification still opens the Notifications tab.
- `mobile-test-all`: the full `flutter test` with P2.9d, P2.9e and P2.9f together, 1228 passed.

Left to the developer: the Arabic RTL screenshots of the technician's screens (no emulator here); all of them can now be opened in the app.
For the integration commit: README and docs/decisions.md need nothing.
Follow-up: P2.9g, open a ticket from its notification.
