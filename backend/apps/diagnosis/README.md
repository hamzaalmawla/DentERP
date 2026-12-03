# diagnosis

The diagnosis of a patient (form F1): draft, submit, approve, return and versions (ST-05,
ST-06, SV-04, SYS-05; US-11, US-12, US-13; BR-02, BR-04, BR-07). Design:
[system-design.md](../../../docs/system-design.md) sections 5 to 9. Decisions:
[decisions.md](../../../docs/decisions.md), "Diagnosis module (P1.4)". The layout is the one in
[core's README](../core/README.md).

## Rules

- `domain/teeth.py`: `FdiTooth`, permanent (11-48) and primary (51-85) teeth.
- `domain/workflow.py`: the state machine (draft → submitted → approved, submitted → returned
  → submitted) and what may be edited.
- `domain/f1.py`: the F1 sections, how each is checked against the setup lists, and the
  sections needed to submit.
- `application/services.py`: `CreateDiagnosis` (also the next version), `UpdateDraft`,
  `SubmitDiagnosis`, `ApproveDiagnosis`, `ReturnDiagnosis`.
- `application/queries.py`: `DiagnosisQueries` (who reads which diagnosis), `DisplayNames`
  (dashboard).
- `application/facade.py`: what other modules call (plan items, medical alerts, approvals
  queue, scope for media).

## Tests

`tests/test_domain.py` and `tests/test_services.py` run without a database (fakes in
`testing/`); `test_repositories.py`, `test_api.py` and `test_dashboard.py` use PostgreSQL.
