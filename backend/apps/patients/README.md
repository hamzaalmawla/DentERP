# patients

Patients and their file numbers, the diagnosis waiting queue, students' assignments to patients
and transfers (DB-08 to DB-11, DB-20, ST-03, SV-03, SV-09; US-09, US-10; BR-03). Design:
[system-design.md](../../../docs/system-design.md) sections 5 to 8 and 11. Decisions:
[decisions.md](../../../docs/decisions.md), "Patients module (P1.3)". The layout is the one in
[core's README](../core/README.md).

## Rules

- `domain/patient.py`: how details are checked, the normalized name and phone used for the
  duplicate warning and search, and the file number format.
- `application/services.py`: `RegisterPatient`, `EditPatientDetails`, `SendToDiagnosisQueue`,
  `AssignFromQueue`, `TransferPatient`.
- `application/queries.py`: `ResolveScope` (who sees which patients), `PatientQueries` and
  `QueueQueries`. Every read that depends on the user goes through them.

## Other modules

Call the facade (`PatientsFacade`, [docs/contracts.md](../../../docs/contracts.md)); in service
tests use `apps.patients.testing.InMemoryPatientsFacade`. Patients' own service tests use
`InMemoryPatientsStore`, the in-memory fakes of its repository ports. Patients reaches setup,
academics, accounts, diagnosis and workcards through their facades, passed lazily
(`core.lazy`).

## API and dashboard

`GET /api/v1/patients/` (`?search=`, pages), `GET /api/v1/patients/{id}/`,
`POST /api/v1/patients/{id}/transfer/`, `GET /api/v1/diagnosis-queue/` (`?clinic=`),
`POST /api/v1/diagnosis-queue/{id}/assign/`. Dashboard: Patients group (reception, super admin,
management read-only) and, for supervisors, the same screens read-only under Clinical.
