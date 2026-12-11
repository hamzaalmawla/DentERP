# T-B9PABZPTK3C5R: P2.5a Work cards list and detail

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.5

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

ST-07, ST-08

## Objective

A student sees one work card per course and term with done / required per case type and grades.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/workcards/`

## Out of scope

- Lab cases (deferred)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/workcards/`
- `mobile/test/features/student/workcards/`
- `mobile/l10n/student/workcards/`

## Implementation steps

1. Repository, ViewModels, views

## Required tests

- Progress done / required per case type

## Acceptance criteria

- ST-07 and ST-08 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/workcards`

## Evidence

Structured evidence: `tri/evidence/T-B9PABZPTK3C5R-20261211.md` (12 Dec 2026).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed; the new fragments
  `l10n/student/workcards/workcards_ar.arb` and `_en.arb` merge cleanly.
- `analyze` (`flutter analyze`): no issues.
- `test` (`flutter test test/features/student/workcards`): 24 tests passed (repository with a
  fake dio adapter, both ViewModels with a fake repository: loading, data, empty, error and
  reload; widget tests of the list and the card in Arabic RTL and English LTR). Required test:
  `test_us08_progress_shows_done_of_required_per_case_type` and
  `test_us08_list_shows_done_of_required_per_case_type`.
- Whole suite (`flutter test`) also passes, including `test/tool` (directional layout and ARB
  key parity). Arabic RTL was checked in widget tests, not on an emulator: the tab is not
  wired into the router yet (below).

What was built: `WorkCardsRepository` (`GET workcards/`, `GET workcards/{id}/`), a list
ViewModel and a detail ViewModel (Riverpod `AsyncNotifier`, family by card id), the Work cards
list (card number, done / required for the card and per case type with progress bars) and the
Work card screen (progress per case type; each case with case type, tooth, exercise, status,
steps approved and the grades of approved steps). Case type names come from the lookups; when
a name is missing or the lookups fail, "Case type N" is shown. The two providers turn off
Riverpod's automatic retry: the error shows at once with Try again and pull to refresh.

Follow-ups for integration (outside this task's Expected files):
- Router wiring: in `mobile/lib/features/student/student_routes.dart`, replace the Work cards
  placeholder `RoleTab` with `WorkCardsRoutes.roleTab` (from
  `features/student/workcards/view/work_cards_routes.dart`; it carries the list screen and the
  `/student/work-cards/:cardId` sub-route).
- P2.5b (Case screen, T-A54KH4615ZDA4): `WorkCardDetailView` takes
  `onOpenCase(context, caseId)`; wire it in `WorkCardsRoutes.routes` when the Case route exists.
- API gap: `WorkCard` has only `course_id`, `term_id` and `card_no`, so the card shows its
  number, not the course and term names (ST-07 "one card per course and term"). A small backend
  task could add `course_name` and `term_name` to `WorkCard`; until then the card number is
  the title.
- README: the Student Work cards tab (list and card) is built; no new command, variable or
  service. No decision for `docs/decisions.md`.
