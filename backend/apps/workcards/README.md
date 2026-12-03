# workcards

Students' clinical work cards, the cases on them and their graded steps (ST-07, ST-08, ST-09,
SV-07, SV-08; US-07, US-08, US-16; BR-06 to BR-09). Lab cases are deferred. Design:
[system-design.md](../../../docs/system-design.md) sections 5 to 9. Decisions:
[decisions.md](../../../docs/decisions.md), "Work cards module (P1.6)". The layout is the one in
[core's README](../core/README.md).

## Rules

- `domain/workflow.py`: the step state machine (pending → submitted → approved, submitted →
  returned → submitted; an approved step is locked), the order rule (BR-06), the required
  photo / X-ray, and the case rules (open, every step approved before completion).
- `application/services.py`: `CreateWorkCard`, `CreateCaseFromReferral`, `SubmitStep`,
  `ApproveStep`, `ReturnStep`, `CompleteCase`, `TransferOpenCases`.
- `application/queries.py`: `WorkcardsQueries` (scope, progress, cards, cases, the approvals
  queue), `DisplayNames` (dashboard).
- `application/facade.py`: what other modules call.

## Tests

`tests/test_domain.py` and `tests/test_services.py` run without a database (fakes in
`testing/`); `test_repositories.py`, `test_api.py` and `test_dashboard.py` use PostgreSQL.
