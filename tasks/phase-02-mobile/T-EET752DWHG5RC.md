# T-EET752DWHG5RC: P2.4c Clinical widgets: dental chart and periodontal indices

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4

## Priority

P1

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-05

## Objective

A dental chart widget (4 × 8 FDI grid, permanent and primary, tap → multi-select code chips coloured from lookups, read-only mode) and an indices widget (six teeth × surface, 0–3 segmented, live index) exist for the diagnosis wizard and the supervisor review.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/clinical/`: dental chart, code chips, indices

## Out of scope

- The wizard (P2.4d)

## Dependencies

- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/clinical/`
- `mobile/test/shared/clinical/`
- `mobile/l10n/shared/clinical/`

## Implementation steps

1. Chart widget with edit and read modes
2. Indices widget

## Required tests

- FDI order in RTL and LTR
- Several codes per tooth
- Primary teeth
- Indices accept only 0–3 and compute the index live

## Acceptance criteria

- Widget tests above pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/clinical`

## Evidence

Structured evidence: `tri/evidence/T-EET752DWHG5RC-20261211.md` (checks `l10n`, `analyze`, `test`, all exit 0).

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/shared/clinical/clinical_{ar,en}.arb` fragment (19 `clinical*` keys, Arabic and English) without problems.
- `analyze`: `flutter analyze` — No issues found.
- `test`: `flutter test test/shared/clinical` — 35 tests passed: FDI order (18→11, 21→28, 48→41, 31→38) in Arabic RTL and English LTR on a phone (quadrants stacked) and a tablet (side by side); primary teeth (55→51, 61→65, 85→81, 71→75) after the toggle and when only primary teeth have codes; several codes per tooth through the code sheet, removing one code; primary teeth take codes; read-only mode shows letters, legend and screen reader label and opens no sheet; lookup hex colours; indices offer only 0–3 per site, the index is the live mean of scored sites per kind (calculus, plaque), changing and clearing a score; read-only indices. The full mobile suite (`flutter test`, 452 tests, including the directional layout scan) also passes.

What was built (`mobile/lib/shared/clinical/`, exported by `clinical.dart`): `DentalChart` (controlled widget: `findings` in, `onChanged` out, read-only when `onChanged` is null), `ToothCodeChips` and `ToothCodeBadge` (colours from the `ToothCode.color` lookup value), `PeriodontalIndices` (controlled, read-only when `onChanged` is null), and pure helpers in `fdi.dart` (`Fdi.quadrants`, `Fdi.dentitionOf`, `toggleToothCode`, `codesOfTooth`) and `periodontal_index.dart` (`isScoreInRange`, `setIndexScore`, `periodontalIndex`, `formatIndex`). No API calls; the P2.4d wizard ViewModel owns the findings and scores.

For docs/decisions.md (orchestrator): the dental chart is never mirrored in Arabic; the patient's right (18→11) stays on the viewer's left as on the paper F1 chart, so the tooth rows are laid out left to right in both languages. The index shown live is the mean of the scored sites of each kind (sum / number of sites scored, as in the simplified OHI), shown with two decimals; sites without a score are left out. On narrow screens each quadrant is its own row of 8 (4 × 8); from 16 × 44 px the two quadrants of a jaw sit side by side.

For README: nothing new to run. No shared file needed changes; no follow-ups.
