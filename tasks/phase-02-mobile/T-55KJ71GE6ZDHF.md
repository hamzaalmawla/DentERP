# T-55KJ71GE6ZDHF: P2.9g Open a ticket from its notification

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

P2

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SYS-03, MT-05; US-19, US-24

## Objective

A technician who taps a "ticket opened" notification lands on that ticket's detail, inside the Tickets tab, and back returns to the ticket list (US-24: "Tapping it opens the item"). Before this task `notification_target.dart` mapped it to `/maintenance/tickets/:id`, no such route existed, and the app fell back to the Notifications tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS](../../docs/SRS.md): SYS-03, MT-05, US-19, US-24
- [API](../../docs/openapi.yaml): `GET /tickets/`, `GET /chairs/{id}/history/`
- `backend/apps/maintenance/application/queries.py` (`MaintenanceQueries.tickets`: what the list returns; read only)
- `mobile/lib/features/notifications/model/notification_target.dart` (already maps `ticket:<id>` to `/maintenance/tickets/<id>`; unchanged)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/tickets/view/ticket_detail_view.dart` (`TicketDetailView(ticketId, chairId)`)

## In scope

- A `:id` sub-route of the Tickets tab, and a path helper `ticket(id)`
- `MaintenanceTicketsRepository.find(ticketId)`: the ticket from `GET /tickets/`, or null
- A lookup ViewModel and a small screen that shows loading, the existing detail once the chair is known, "not available", or the failure with Retry

Decided at clarify (2026-12-22):

- **Mobile only, no API change.** The notification carries only the ticket id and the detail needs its chair. `GET /tickets/` gives a technician every ticket of every clinic, resolved ones included, in one unpaginated list, so every ticket a technician can be told about is found there.
- **Two reads at most.** `find` asks for the unresolved tickets first (`?unresolved=1`, a short list and the usual case), then for the resolved ones (`?status=resolved`) only when it is not among them. A ticket never leaves "resolved", so one resolved between the two reads is still found.
- **A resolved ticket opens its detail**, which shows "Resolved", the repair note and its moves and offers no action. That says more than a message would.
- **An unknown ticket** (or one outside what the API lists for the user) shows a localized "not available" message; Retry is not offered, because the answer would be the same.

## Out of scope

- The supervisor's ticket notification: there is no supervisor ticket screen
- A `GET /tickets/{id}/` read
- Opening a ticket from the list, which stays as it is

## Dependencies

- T-CCNHKJAGAY9VT

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/tickets/model/maintenance_tickets_repository.dart`
- `mobile/lib/features/maintenance/tickets/viewmodel/ticket_lookup_view_model.dart`
- `mobile/lib/features/maintenance/tickets/view/ticket_lookup_view.dart`
- `mobile/l10n/maintenance/tickets/tickets_ar.arb`
- `mobile/l10n/maintenance/tickets/tickets_en.arb`
- `mobile/test/features/maintenance/maintenance_routes_test.dart`
- `mobile/test/features/maintenance/tickets/maintenance_tickets_fixtures.dart`
- `mobile/test/features/maintenance/tickets/maintenance_tickets_repository_test.dart`
- `mobile/test/features/maintenance/tickets/ticket_lookup_test.dart`

## Implementation steps

1. Tests for the repository's `find`, the lookup ViewModel and screen, and the route
2. `find` on the port and the API repository
3. `TicketLookupViewModel` (family by ticket id): the ticket, or null when there is none
4. `TicketLookupView(ticketId)` and its "not available" string in Arabic and English
5. The `:id` sub-route; a non-numeric id redirects to the Tickets tab

## Required tests

- `find` returns an unresolved ticket with one read; a resolved one with a second read; null when neither list has it; an API failure is thrown as an `ApiError`
- A `ticket:70` notification opens `/maintenance/tickets/70` with `TicketDetailView`, inside the tab shell; back returns to the ticket list
- A second notification, while a ticket is open, shows the second ticket
- A resolved ticket opens its detail with the "Resolved" status
- An unknown ticket shows the "not available" message in Arabic and English, with no Retry
- A network error shows its message with Retry, and Retry opens the ticket
- A non-numeric id goes to the Tickets tab

`maintenance_routes_test.dart` had a test that a `ticket:70` notification opens the Notifications tab. That recorded the gap this task closes, so it is replaced by the new behaviour.

## Acceptance criteria

- Tapping a "ticket opened" notification opens that ticket, with the bottom navigation, and back shows the ticket list
- No ticket id leads to a crash or an endless spinner
- The lookup is in the repository and a ViewModel, not in a widget
- Every case in Required tests passes; `flutter analyze` is clean; the full `flutter test` passes
- Arabic RTL screenshot (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance test/features/notifications`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-55KJ71GE6ZDHF-20261222.md` (Flutter 3.50.2).

- `l10n`: `merge_arb` and `gen-l10n`, exit 0. One new string, `mtTicketsNotAvailable`, in Arabic and English.
- `analyze`: `flutter analyze`, no issues.
- `test-features`: `flutter test test/features/maintenance test/features/notifications`, 210 passed.
- `test-full-shard-1-of-2` and `test-full-shard-2-of-2`: the full `flutter test`, run as its two halves side by side, 774 + 710 = 1484 passed.

Before the route existed, the four new route tests failed; a `ticket:70` notification went to `/maintenance/notifications`.

`test_us24_a_ticket_notification_opens_the_notifications_tab` recorded the gap this task closes; `test_us24_a_ticket_notification_opens_the_ticket_in_its_tab` replaces it.

Left to the developer: the Arabic RTL screenshot, and a tap on a real push message (no emulator here).
For the integration commit: README and docs/decisions.md need nothing.
