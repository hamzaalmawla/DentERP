# T-55KJ71GE6ZDHF: P2.9g Open a ticket from its notification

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

P2

## Risk

Medium

## Assignee

N/A

## Requirements

SYS-03, MT-05; US-19, US-24

## Objective

A technician who taps a "ticket opened" notification lands on that ticket's detail. Today `notification_target.dart` maps it to `/maintenance/tickets/:id`, no such route exists, and the app falls back to the Notifications tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- `mobile/lib/features/notifications/model/notification_target.dart`
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/tickets/view/ticket_detail_view.dart` (`TicketDetailView(ticketId, chairId)`)

## In scope

- A `:id` sub-route of the Tickets tab that opens the ticket
- How it finds the chair is to be confirmed in clarify: the notification carries only the ticket id, the detail reads `GET /chairs/{id}/history/`, and the API has no single-ticket read. Either look the ticket up in `GET /tickets/` (mobile only), or add `GET /tickets/{id}/` (backend, API change)

## Out of scope

- The supervisor's ticket notification: there is no supervisor ticket screen

## Dependencies

- T-CCNHKJAGAY9VT

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify: `mobile/lib/features/maintenance/maintenance_routes.dart`, the tickets feature, their tests, and `notification_target.dart` only if the location changes.

## Implementation steps

1. 

## Required tests

To be written at clarify; at least: the notification opens the ticket, an unknown or resolved ticket gives a clear message, a non-numeric id goes back to the Tickets tab.

## Acceptance criteria

To be written at clarify.

## Checks

N/A

## Evidence

N/A
