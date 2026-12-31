# T-CTYZBKHQGSSHG: P3.2e Show the photos of a chair fault on its ticket

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

B: Operations (Zainab)

## Build prompt

P3.2

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

SV-13, MT-03, MT-05; US-18, US-19

## Objective

A photo sent with a chair fault, a failed check of a round or a repair can be seen by the people who work on or follow the ticket. Today it is uploaded and linked to the ticket, but no answer of the API, no app screen and no dashboard page shows it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [What was seen on the phone](../../docs/phone-check.md)
- `backend/apps/maintenance/api/serializers.py`: `TicketSerializer` has no media ids; the media module already lets a technician read a ticket's photo
- `mobile/lib/features/maintenance/tickets/view/ticket_detail_view.dart`

## In scope

- The media ids of a ticket in the API answers that return a ticket with its events, and in docs/openapi.yaml
- The photos on the app's ticket screen, opened full size, and on the dashboard's ticket page
- Fault photos and repair photos told apart, if the data allows it

## Out of scope

- Deleting or replacing a photo of a ticket

## Dependencies

- T-EBPRBGETRPCVJ (P3.2d Try the untested app screens on a real Android phone)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/maintenance/`
- `backend/apps/media/application/`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `mobile/lib/shared/models/maintenance.dart`
- `mobile/lib/shared/models/maintenance.freezed.dart`
- `mobile/lib/shared/models/maintenance.g.dart`
- `mobile/lib/features/maintenance/tickets/`
- `mobile/l10n/maintenance/tickets/`
- `mobile/test/features/maintenance/tickets/`

## Implementation steps

1. API and dashboard, with the scope tests
2. The app's ticket screen

## Required tests

- A ticket's photos are in its answer; a ticket without photos gives an empty list
- A user outside the clinic's scope gets neither the ids nor the image
- The app shows the photos, and the ticket still opens when an image does not load

## Acceptance criteria

- A photo sent from the fault form and one from a round are both seen on the ticket, on an Android phone and on the dashboard

## Checks

- `make test`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
