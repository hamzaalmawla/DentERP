# referrals

Referrals of plan items from the Diagnosis clinic to a treatment clinic, and their assignment
to a student (SV-05, SV-06, DB-13; US-14, US-15; BR-04, BR-05, BR-07). Design:
[system-design.md](../../../docs/system-design.md) sections 5 to 9. Decisions:
[decisions.md](../../../docs/decisions.md), "Referrals module (P1.7)". The layout is the one in
[core's README](../core/README.md).

## Rules

- `domain/workflow.py`: the referral state machine (sent → accepted / rejected, accepted →
  assigned → in treatment → completed), the reason and department rules.
- `application/services.py`: `CreateReferral`, `AcceptReferral`, `RejectReferral`,
  `AssignReferral`, `StartTreatment`, `CompleteReferral`.
- `application/queries.py`: `ReferralsQueries` (scope, inbox and sent lists, eligible
  students), `DisplayNames` (dashboard).
- `application/facade.py`: what other modules call (workcards' case flow, home figures).

## Tests

`tests/test_domain.py`, `test_services.py` (with the end-to-end flow through the real workcards
services) and `test_queries.py` run without a database (fakes in `testing/`);
`test_repositories.py`, `test_api.py` and `test_dashboard.py` use PostgreSQL.
