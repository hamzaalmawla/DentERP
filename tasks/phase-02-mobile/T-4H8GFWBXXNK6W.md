# T-4H8GFWBXXNK6W: P2.6b Grade input widget

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.6

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-07

## Objective

A grade input built from the grading scheme (number pad for a numeric range, code chips, pass / fail) exists for the step review.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/grading/`

## Out of scope

- Step review screen (P2.6d)

## Dependencies

- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/grading/`
- `mobile/test/shared/grading/`
- `mobile/l10n/shared/grading/`

## Implementation steps

1. Widget for each scheme type

## Required tests

- Numeric range enforced
- Codes
- Pass / fail

## Acceptance criteria

- Widget tests pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/grading`

## Evidence

Structured runs: `tri/evidence/T-4H8GFWBXXNK6W-20261213.md` (Flutter 3.50.2, Dart 3.14.2, Windows). The earlier failed runs are recorded there too; the last run of each check passed.

- `l10n`: `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`: exit 0, wrote `lib/l10n/app_ar.arb` and `app_en.arb`.
- `analyze`: `cd mobile && flutter analyze`: exit 0, "No issues found!".
- `test`: `cd mobile && flutter test test/shared/grading`: exit 0, 25 tests passed. Rules (`grading_scheme_test.dart`): numeric range with both ends included and open ends, non-numbers rejected, the pad keeps the API format (four digits, two decimals, one point), codes compared without case, pass / fail, unknown type accepts nothing, `fromJson` with decimal strings and an unknown type. Widgets (`grade_input_test.dart`): number pad gives a grade in range, an out-of-range number shows the error and gives none, backspace and clear, phone key order in Arabic, keys at least 48 px; one code chip at a time and deselect; no codes message; pass / fail toggle in Arabic and English; read-only code and number (no pad); unknown scheme message; Arabic RTL and English LTR.
- `full-test`: `cd mobile && flutter test`: exit 0, 580 tests passed, including the directional-layout scan and the ARB merge test.

Built: `mobile/lib/shared/grading/` with `GradingScheme`, `GradingType`, `Grade` (maps to `grade_value` / `grade_code` of `StepApproveRequest`), `isValidGrade` (the backend's `check_grade` rule) and `GradeInput` (`NumericGradeInput`, `CodeGradeInput`, `PassFailGradeInput`). Strings in `mobile/l10n/shared/grading/`.

For the integration commit: the API sends a step only its `grading_scheme_id`, no scheme. Follow-up task T-0ZFBKS1WMD8VT (P1.15) adds the schemes to the lookups; P2.6d (T-AHS5H81K9SGD3) needs it before the step review can build the input. README status can list the grade input under P2.x. This machine's `C:\dev\flutter` is 3.41.6; the checks ran with 3.50.2 unzipped to `C:\dev\flutter-3.50.2`.
