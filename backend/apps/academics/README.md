# academics

Courses with their clinics, case requirements, step templates and supervisors; grading schemes;
enrollments; the supervisor scope; the Excel import of students and enrollments (DB-03, DB-05,
DB-07; US-02, US-03; BR-05). Design: [system-design.md](../../../docs/system-design.md)
sections 5, 6, 8 and 11; SRS sections 4 and 9. The layout is the one in
[core's README](../core/README.md). Academics has no app endpoints in Release 1.

## Records and their rules

Every record the super admin edits is described once in `domain/records.py` (`Table`): its
values and how each is checked, which values are unique (deactivated records included), which
values never change after it is created, and which records it points to. `SaveRecord` and
`SetRecordActive` apply those rules to every table (as setup does). Records of other modules
are checked through their facades: terms, departments, clinics and case types through
`SetupFacade`, students and supervisors through `AccountsFacade`. An enrollment belongs to its
course's term. `domain/grading.py` holds the grading rule that `validate_grade` applies.

## Other modules

Call the facade (`AcademicsFacade`, [docs/contracts.md](../../../docs/contracts.md)); in
service tests use `apps.academics.testing.InMemoryAcademicsFacade`. Academics' own service
tests use `InMemoryAcademicsStore`, the in-memory fakes of its repository ports. The container
passes the setup and workcards facades lazily (`core.lazy`), because workcards also needs
academics.

## Excel import

Dashboard → Academic setup → Import students (`/dashboard/academics/enrollment/import/`), with
a template for each sheet. **Students:** university ID, full name (AR), full name (EN), mobile,
study year; the rows go to `AccountsFacade.import_students` (the university ID is the
username). They are imported by the worker (`StartStudentImport`, then `RunStudentImportBatch`
for each 20 rows; the accounts and the progress are saved together) and followed on the
import's own page. The new passwords are derived from the import's `password_key`, never
stored, and shown until the administrator confirms or 24 hours pass. **Enrollments:** university ID,
course code, term (empty: the current term). Each row is saved on its own; rejected rows are
listed with the reason; importing the same file again creates nothing.

## Default data

`python manage.py seed_academics` (after `seed_defaults`; `make seed` runs both) loads
`seed/defaults.json`: the 0–100 grading scheme, the Diagnosis course and the Endodontics course
with its case requirements and 7 step templates, in the current term. Safe to run again.
