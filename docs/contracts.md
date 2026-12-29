# Module contracts (Release 1)

Nov 22, 2026 · P0.5

This file is the agreement between **Track A** and **Track B** (design section 13). Each module
publishes a **facade**: the only functions another module may call. A facade takes and returns
ids and DTOs (frozen dataclasses), never Django model instances. Until a module is built, its
facade raises `NotImplementedError` and other modules test against its in-memory fake.

## How the contract works

| Piece | Where | What |
| --- | --- | --- |
| Facade | `apps/<module>/application/facade.py` | `<Module>Facade`, a `typing.Protocol`, with a docstring per function; `<Module>FacadeService`, the implementation the container hands out |
| DTOs | `apps/<module>/application/dtos.py` | Frozen dataclasses other modules read; the status and type enums are re-exported here |
| Fake | `apps/<module>/testing/fakes.py` | `InMemory<Module>Facade`, with `add_…` helpers to set up a test |
| Container | `apps/<module>/container.py` | `facade()` builds the real facade; other modules' containers call it to pass the port to their services |
| Ports | `apps/<module>/application/ports.py` | The module's repository ports and the facades of the other modules it needs (re-exported, with a comment on why) |

**Rules** (checked by `backend/tests/test_import_rules.py`, kept for the whole project):

- A module imports another module's `application/facade.py` and `application/dtos.py` only.
- Only `container.py` may import another module's `container` (to build the port).
- `api/` may import `apps.accounts.api` (permission classes, `request_actor`); `admin.py` may
  import `apps.accounts.dashboard.navigation` (`register_screen`) and `apps.core.dashboard`.
- Every module may import `apps.core`; core imports no other module.
- A facade file imports only its own DTOs and core, so facades never import each other.

**Shared ports are not repeated.** `Clock`, `Notifier`, `FileStorage`, `UnitOfWork` and
`AuditLogger` are in `apps/core/application/ports.py`, their fakes in `apps/core/testing`.
Services that send notifications take core's `Notifier` (fake: `FakeNotifier`), not the
notifications facade.

**Containers that need each other.** academics ↔ workcards (and later referrals ↔ workcards,
patients ↔ diagnosis, and from P1.15 setup ↔ academics) call each other's facades. A container passes the other module's facade
lazily, `core.lazy(other.facade)` from `apps.core.container` (P1.2): the facade is built the
first time a service calls it, so building one container never builds the other in a loop.

**Changing a contract.** Change the Protocol, the service, the fake and this file in the same
pull request; `backend/tests/test_contracts.py` fails when the three do not match. Tell the
other track in the pull request description. Repository ports inside a module may change freely.

**Errors.** A missing or inactive row raises `NotFoundError` (404 `not_found`). Other refusals
raise `DomainError` with the code named in the table.

## Who owns what

| Module | Owner | Built in | Dashboard sidebar group (`register_screen`) |
| --- | --- | --- | --- |
| accounts | Base (phase 0) | P0.3; facade P1.2 | `Group.USERS` (users, roles, audit log) |
| setup | Setup and academics (built first) | P1.1 | `Group.FACILITIES` (departments, clinics with chairs, sessions, terms) · `Group.LISTS` · `Group.SETTINGS` |
| academics | Setup and academics (built first) | P1.2 | `Group.ACADEMIC_SETUP` (courses with inlines, grading schemes, enrollments, import students) |
| patients | Track A | P1.3 | `Group.PATIENTS` (patients, diagnosis queue) |
| diagnosis | Track A | P1.4 | `Group.CLINICAL` (diagnoses, read-only) · `Group.APPROVALS` (approve / return) |
| media | Track A | P1.5 | none: photos show inside the screens of their records |
| workcards | Track A | P1.6 | `Group.CLINICAL` (work cards and cases, read-only) · `Group.APPROVALS` (steps, complete case) |
| referrals | Track A | P1.7 | `Group.CLINICAL` (referral board) |
| scheduling | P1.5b (live chairs), then Track B | P1.5b, P1.8 (built) | `Group.LIVE_CHAIRS` (live chair board, board access; shown per user) · `Group.SCHEDULING` (distribution planner, attendance) |
| maintenance | Track B | P1.9 (built) | `Group.MAINTENANCE` (chair status board, tickets, rounds) |
| notifications | Track B | P1.10 (built) | none in Release 1 |
| reports | Track B | P1.11 (built) | `Group.REPORTS` (F8, chair status F6/F18, referral statistics) · figures on `Group.HOME` |

`Group` is `apps.accounts.dashboard.navigation.Group`; the role → groups map is fixed there
(design section 11). A screen inherits `apps.core.dashboard.DashboardModelAdmin` (inlines:
`DashboardTabularInline`) and passes `self.actor(request)` to its services. Department on users
(P0.3 #15) was added by P1.1: accounts checks it through `SetupFacade.get_department`.

## accounts

`AccountsFacade` · DTOs in `apps.accounts.application.dtos` · fake `InMemoryAccountsFacade` ·
**built (P1.2)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_user(user_id)` | `UserSummaryDTO` | Active users only; names, university ID, roles, study year |
| `has_role(user_id, role)` | `bool` | False for a missing or deactivated user |
| `users_with_role(role)` | `Sequence[UserSummaryDTO]` | Active users by Arabic name (dashboard choices) |
| `find_by_university_id(university_id)` | `UserSummaryDTO \| None` | |
| `get_users(user_ids)` | `Mapping[int, UserSummaryDTO]` | P1.5b: active users among the ids, in one query; missing ids are left out |
| `search_users(query, *, role=None, limit=20)` | `Sequence[UserSummaryDTO]` | P1.5b: active users whose name contains `query` or whose university ID starts with it, by Arabic name |
| `import_students(actor, students, *, password_key)` | `Sequence[StudentImportResult]` | US-03. Super admin only (`permission_denied`). One result per `StudentRow`: `created` (username = university ID; the temporary password is derived from `password_key`), `updated`, `unchanged` or `rejected` with the error's code and message (`university_id_required`, `full_name_required`, `username_invalid`, `username_taken`, `study_year_invalid`, `not_a_student`, `user_deactivated`). Safe to run twice |
| `temporary_passwords(actor, *, password_key, university_ids)` | `Mapping[str, str]` | US-03. Super admin only. The passwords `import_students` gave the students it created with this key. The caller keeps the key only while they may be shown |

Enum: `ImportOutcome`. Roles are passed by code (`"student"`, `"supervisor"`, …).
`dtos` also exports `RoleCode` and `ADMIN_ROLES` (`{super_admin, dean}`, P1.5b): other modules
check super admin rights with it.
Uses: setup (department of a user). Used by: academics (enrollments, supervisor scope, the
student import).

## setup

`SetupFacade` · DTOs in `apps.setup.application.dtos` · fake `InMemorySetupFacade` · **built
(P1.1)**

| Function | Returns | Notes |
| --- | --- | --- |
| `current_term()` | `TermDTO` | The one current term. Here, not in academics, because setup owns `Term` |
| `list_terms()` | `Sequence[TermDTO]` | P1.2: active terms, newest first (a course's term, the enrollment import) |
| `get_department(department_id)` | `DepartmentDTO` | P1.1: a user's department (accounts, DB-02) |
| `list_departments()` | `Sequence[DepartmentDTO]` | P1.1: active departments by Arabic name |
| `get_clinic(clinic_id)` | `ClinicDTO` | |
| `list_clinics(*, type=None)` | `Sequence[ClinicDTO]` | By number (2 before 10); filter by `ClinicType` |
| `sensor_bridges(clinic_ids)` | `Sequence[SensorBridgeDTO]` | P1.13: the X-ray sensor bridges of these clinics by number (active clinics with a sensor number and pairing code). The code is a secret: only scheduling's `GET /sensor-bridges/` gives it out (BR-16) |
| `clinic_of_sensor_key(key)` | `int \| None` | The clinic whose PC uploads sensor images with this key (media); `None` for a wrong or replaced key, a deactivated clinic or one without a sensor |
| `get_chair(chair_id)` | `ChairDTO` | P1.5b: with `label`, `display_name`, `layout_row`, `layout_col`, `status_reason`, `status_since` |
| `list_chairs(clinic_id, *, in_service_only=False)` | `Sequence[ChairDTO]` | Out-of-service chairs left out on request (BR-12) |
| `set_chair_status(chair_id, status, *, reason, by_user_id)` | `ChairDTO` | Writes history; `reason_required`; `by_user_id=None` for the system; the caller checks the role |
| `list_sessions(clinic_id)` | `Sequence[SessionDTO]` | The clinic's own sessions, or those of its clinic type |
| `get_case_type(case_type_id)` | `CaseTypeDTO` | |
| `list_case_types(*, kind=None)` | `Sequence[CaseTypeDTO]` | P1.2: active case types in their order; filter by `CaseKind` |
| `get_treatment_type(treatment_type_id)` | `TreatmentTypeDTO` | Gives `department_id` and `case_type_id` |
| `get_fault_category(category_id)` | `FaultCategoryDTO` | `blocks_chair` |
| `list_fault_categories()` | `Sequence[FaultCategoryDTO]` | P1.9: active fault categories in order (reporting a fault on the dashboard) |
| `list_checklist_items()` | `Sequence[ChecklistItemDTO]` | Round checklist in order |
| `list_tooth_codes()` | `Sequence[ToothCodeDTO]` | P1.4: dental chart codes in order |
| `list_medical_history_items()` | `Sequence[MedicalHistoryItemDTO]` | P1.4: questions in order, with `answer_type` and `is_alert` |
| `list_soft_tissue_sites()` | `Sequence[SoftTissueSiteDTO]` | P1.4: F1 sites in order |
| `list_index_definitions()` | `Sequence[IndexDefinitionDTO]` | P1.4: calculus and plaque surfaces with `min_score`, `max_score` |
| `get_setting(key, default=None)` | JSON value | `SystemSetting`: the keys are in `apps/setup/domain/settings.py` (`photo_max_mb`, `round_morning_start` "HH:MM", …) |
| `get_lookups_version()` | `int` | Changes whenever a list changes |
| `bump_lookups_version()` | `int` | P1.15: adds one and returns it, for a list another module keeps in `/lookups/` (academics calls it when a grading scheme is created, changed, deactivated or activated; ADR-DS9AA4EBQNDGB). Call in the unit of work of the change |
| `chair_layout_version(clinic_id=None)` | `str` | P1.5b: newest change of chairs, their status and layout (the live board's ETag) |

Missing and deactivated rows raise `NotFoundError`. A deactivated chair is left out of
`list_chairs` altogether; its history stays.

Deleting a clinic on the dashboard deactivates it. It is refused with `clinic_has_waiting_patients` or
`clinic_has_seated_students` (`details`: `count`) while someone is in it, and it empties the clinic's
sensor number, pairing code and upload key.

The sessions of `list_sessions` do not overlap: saving or activating one on the dashboard is refused
with `session_overlap` when its hours meet another active session of the same clinic, or of the same
clinic type (`details`: the other session's `session_id`, `name_ar`, `name_en`, `start_time` and
`end_time`). Sessions saved before 2026-12-27 may still overlap.

DTOs: `TermDTO`, `DepartmentDTO` (with `head_id`), `ClinicDTO`, `SensorBridgeDTO` (P1.13), `ChairDTO`, `SessionDTO`,
`CaseTypeDTO`, `TreatmentTypeDTO`, `FaultCategoryDTO`, `ChecklistItemDTO`, and for
`/lookups/`: `ToothCodeDTO`, `MedicalHistoryItemDTO`, `SoftTissueSiteDTO`,
`IndexDefinitionDTO`, `LookupsDTO` (P1.15: with `grading_schemes`, academics' `GradingSchemeDTO`). Enums: `ClinicType` (diagnosis, treatment, lab),
`ChairStatus` (in_service, out_of_service), `CaseKind`, `AnswerType`, `IndexKind`, `Surface`.
Uses: academics (`list_grading_schemes` for `/lookups/`, P1.15, passed lazily), scheduling (`tell_chair_out`, and
`occupancies_on` before a clinic is deleted), patients (`waiting_in_queue`, the same), passed lazily. Used by: accounts
(department of a user), and the modules listed below.

## academics

`AcademicsFacade` · fake `InMemoryAcademicsFacade` · `term_id=None` means the current term ·
**built (P1.2)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_course(course_id)` | `CourseDTO` | With `clinic_ids`, `students_per_chair`, `any_step_order` |
| `get_courses(course_ids)` | `Mapping[int, CourseDTO]` | P1.14: the active courses among the ids in one read, by id; missing and deactivated courses left out (names on the work cards) |
| `courses_in_clinic(clinic_id, *, term_id=None)` | `Sequence[CourseDTO]` | |
| `students_per_chair(course_id)` | `int` | 1–3 |
| `case_requirements(course_id)` | `Sequence[CaseRequirementDTO]` | |
| `step_templates(course_id, case_type_id)` | `Sequence[StepTemplateDTO]` | Course-wide and case-type steps, in order |
| `get_grading_scheme(scheme_id)` | `GradingSchemeDTO` | |
| `list_grading_schemes()` | `Sequence[GradingSchemeDTO]` | P1.15: active schemes by id, for `GET /lookups/` (ADR-DS9AA4EBQNDGB) |
| `validate_grade(scheme_id, *, value=None, code=None)` | `None` | `invalid_grade` |
| `get_enrollment(enrollment_id)` | `EnrollmentDTO` | |
| `enrollments_of_course(course_id, *, term_id=None)` | `Sequence[EnrollmentDTO]` | |
| `enrollments_of_student(student_id, *, term_id=None)` | `Sequence[EnrollmentDTO]` | |
| `eligible_students(clinic_id, *, term_id=None)` | `Sequence[EligibleStudentDTO]` | BR-05, with progress from workcards |
| `supervisor_scope(user_id)` | `SupervisorScopeDTO` | `clinic_ids`, `course_ids`, `covers(clinic_id=, course_id=)` |
| `supervisor_clinic_ids(user_id)` | `frozenset[int]` | P1.4: the clinics a supervisor works in: their scope's clinics and the clinics where their scope's courses run. The one rule used by patients (queue, assign) and diagnosis (submit to, approve, return) |

Enums: `CourseType`, `GradingType` (numeric, code, pass_fail).
Uses: setup (current term, terms, departments, clinics, case types; P1.15
`bump_lookups_version` when a grading scheme changes), accounts (students and
supervisors, the student import), workcards (`progress_of` for `eligible_students`; from P1.6
`create_work_card` on enrollment, which P1.6 adds together with the cards of students enrolled
before it). The workcards and setup facades are passed lazily (`core.lazy`).
Deactivated enrollments, clinic rows, requirements, step templates and scope rows are left
out; a scope row of a deactivated course is left out. `validate_grade`: a number within min to
max (both included), a code of the list (case ignored), or `pass` / `fail`.

## patients

`PatientsFacade` · DTOs in `apps.patients.application.dtos` · fake `InMemoryPatientsFacade` ·
**built (P1.3)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_patient_summary(patient_id)` | `PatientSummaryDTO` | No clinical data |
| `get_patient_summaries(patient_ids)` | `Mapping[int, PatientSummaryDTO]` | P1.16: the same for many patients in one query, by id; missing and deactivated patients left out (names on the approvals queue) |
| `ensure_assignment(patient_id, student_id, purpose, *, case_id=None)` | `AssignmentDTO` | Safe to call twice (same patient, student, purpose and case) |
| `end_assignments(patient_id, *, student_id=None, purpose=None, case_id=None)` | `Sequence[AssignmentDTO]` | The ones it ended |
| `has_active_assignment(patient_id, student_id, *, purpose=None)` | `bool` | BR-03 |
| `can_read_patient(actor, patient_id)` | `bool` | Scope (section 8), for media |
| `registered_count(*, from_day, to_day)` | `int` | Home figures; days in the clinic's time zone |
| `waiting_in_queue(*, clinic_ids=None)` | `int` | Home figures |
| `diagnosis_queue_entry(patient_id)` | `QueueEntryDTO \| None` | P1.4: the patient's latest entry given to a student and not done; its clinic is the diagnosis' clinic |
| `complete_queue_entries(patient_id)` | `Sequence[QueueEntryDTO]` | P1.4: on approval the patient's assigned entries become done (audited) |

Enums: `AssignmentPurpose` (diagnosis, treatment), `Sex`, `QueueStatus` (waiting, assigned,
done, cancelled). Patient alerts are not here: `GET /patients/{id}/` reads `DiagnosisFacade.medical_alerts`.
Scope (`can_read_patient`, the API and the dashboard): reception, management and the super admin
see every patient (reception never gets clinical data); a student the patients with an active
assignment to them; a supervisor the patients of their diagnosis clinics' queues and those
assigned to students enrolled this term in their courses or in courses run in their clinics (a
supervisor's clinics include those where their scope's courses run).
Uses: diagnosis (`medical_alerts` for the record, `medical_alerts_of` for the list, P1.4; `transfer_in_progress` on transfer), workcards (`transfer_open_cases`, P1.6), academics
(`supervisor_scope`, `get_course`, `courses_in_clinic`, `enrollments_of_course`,
`enrollments_of_student`; not `eligible_students`), accounts (`has_role`, `get_user`; `get_users`
for the students' names on the record's assignments, P1.17), setup
(`get_clinic`, `list_clinics(type=diagnosis)`). Every facade is passed lazily (`core.lazy`).
Since P1.6 the transfer moves the open cases through workcards, and the diagnosis in progress
through diagnosis (`transfer_in_progress`).

## diagnosis

`DiagnosisFacade` · DTOs in `apps.diagnosis.application.dtos` · fake `InMemoryDiagnosisFacade` ·
**built (P1.4)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_diagnosis_summary(diagnosis_id)` | `DiagnosisSummaryDTO` | Without the F1 sections |
| `approved_plan_items(diagnosis_id)` | `Sequence[PlanItemDTO]` | `diagnosis_not_approved` (BR-04) |
| `get_plan_items(plan_item_ids)` | `Sequence[PlanItemDTO]` | |
| `mark_plan_items(plan_item_ids, status)` | `Sequence[PlanItemDTO]` | planned → referred → done; referred → planned on reject; `plan_item_status` |
| `medical_alerts(patient_id)` | `Sequence[MedicalAlertDTO]` | The red banner (US-12): positive answers ("yes", or any text) to alert questions in the patient's newest diagnosis, in question order |
| `medical_alerts_of(patient_ids)` | `Mapping[int, Sequence[MedicalAlertDTO]]` | P1.4: the same for many patients in one query; patients without alerts left out |
| `submitted_for(actor)` | `Sequence[DiagnosisSummaryDTO]` | Approvals queue in scope |
| `submitted_count()` | `int` | Home figures: submitted diagnoses of every clinic |
| `can_read_diagnosis(actor, diagnosis_id)` | `bool` | For media |
| `readable_diagnoses(actor, diagnosis_ids)` | `frozenset[int]` | P1.14: `can_read_diagnosis` for many at once: the ids the actor may read (the media of a patient's record) |
| `transfer_in_progress(patient_id, from_student_id, to_student_id, *, by_user_id)` | `DiagnosisSummaryDTO \| None` | SV-09: the patient's diagnosis in progress (draft, submitted, returned) written by the old student now belongs to the new one; `None` when there is none or another student wrote it. Called by `TransferPatient` |

Enums: `DiagnosisStatus`, `PlanItemStatus`. `mark_plan_items` moves: planned → referred →
done, referred → planned, planned → cancelled. Scope of `can_read_diagnosis`: the student who
wrote it, a student with an active assignment to the patient (approved ones), a supervisor of
its clinic (`supervisor_clinic_ids`), management and the super admin.
`GET /patients/{id}/diagnoses/` (P1.14) gives a student the diagnoses this scope covers for a
patient assigned to them. `GET /diagnoses/to-refer/` (T-CAGWW12G0Z48J) gives a supervisor the
approved diagnoses of their clinics with items still planned that a treatment clinic can receive.
Uses: patients (`has_active_assignment`, `can_read_patient` P1.14, `diagnosis_queue_entry`, `complete_queue_entries`,
`get_patient_summary`, `get_patient_summaries`), academics (`supervisor_clinic_ids`),
accounts (`has_role`, `users_with_role`, `get_user`),
setup (the F1 lists, `get_treatment_type`, `get_clinic`, `list_clinics(type=treatment)`), media (`attach` for X-rays, with the
student as `by_user_id`), core
`Notifier` (the notifications facade). Every facade is passed lazily (`core.lazy`).

## referrals

`ReferralsFacade` · DTOs in `apps.referrals.application.dtos` · fake `InMemoryReferralsFacade`
(`add_referral(ReferralDTO(...))`) · **built (P1.7)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_referral(referral_id)` | `ReferralDTO` | With `plan_item_ids`, `assigned_student_id` |
| `mark_in_treatment(referral_id)` | `ReferralDTO` | assigned → in treatment on the first step submit; unchanged when already in treatment; `referral_status` (409) from any other state |
| `complete_referral(referral_id)` | `ReferralDTO` | Called by `CompleteCase` (BR-08), which tells the referring clinic; frees the plan items (BR-04); `referral_not_in_treatment` |
| `open_referrals_count(*, clinic_ids=None)` | `int` | Home figures: open referrals sent to these clinics |
| `referrals_sent_between(*, from_day, to_day, clinic_ids=None)` | `Sequence[ReferralDTO]` | P1.11: sent between the days (both included, clinic time zone), to or from these clinics or all, oldest first (referral statistics) |

DTOs: `ReferralDTO` (P1.7: `diagnosis_id`, `procedure`, `note`, `accepted_by_id`,
`reject_reason`, `rejected_at`, `assigned_at`; `is_open`, `age_days(now)`), `CandidateDTO` (an
eligible student with names and progress). Enums: `ReferralStatus`, `OPEN_STATUSES` (BR-04).
Scope: a supervisor the referrals sent to or from the clinics they work in
(`AcademicsFacade.supervisor_clinic_ids`); only a supervisor of the receiving clinic accepts,
rejects, assigns or lists the eligible students (others get 404); management and the super
admin read all (referral board); a student every referral of a patient assigned to them
(`GET /patients/{id}/referrals/`, P1.14). Errors: `diagnosis_not_approved`, `plan_items_required`,
`plan_item_not_in_diagnosis`, `plan_item_in_open_referral` (409), `plan_item_status` (409),
`clinic_not_found`, `clinic_not_treatment`, `clinic_department_mismatch`, `referral_status`
(409), `reason_required`, `student_not_eligible`.
Uses: diagnosis (`get_diagnosis_summary`, `approved_plan_items`, `mark_plan_items`), setup
(`get_clinic`), academics (`supervisor_clinic_ids`, `eligible_students`), accounts (supervisors
to notify, students' names), workcards (`create_case_from_referral`), patients
(`ensure_assignment` for treatment, with the case id; `can_read_patient` for a student's
patients, P1.14; `get_patient_summaries` for the patients'
names on every referral the API answers, P1.17), core `Notifier` (`referral_received`,
`referral_accepted`, `referral_rejected`, `referral_assigned`).

## workcards

`WorkcardsFacade` · DTOs in `apps.workcards.application.dtos` · fake `InMemoryWorkcardsFacade`
(set `referrals[id] = CaseRequest(...)`; `enrollment_lookup` reads enrollments it was not
given) · **built (P1.6)**

| Function | Returns | Notes |
| --- | --- | --- |
| `create_work_card(enrollment_id)` | `WorkCardDTO` | One per enrollment, `card_no` 1, 2, … per term; safe to call twice. Academics calls it when a student is enrolled (P1.6) |
| `create_case_from_referral(referral_id, student_id)` | `CaseDTO` | Patient, tooth (first tooth of the first plan item) and case type (its treatment type's) from the referral; the card of the student's course run in the receiving clinic (`no_work_card`); steps copied from the templates; same case on a second call |
| `transfer_open_cases(patient_id, from_student_id, to_student_id)` | `Sequence[CaseDTO]` | To the new student's card of the same course (`no_work_card`). BR-09: each step keeps the student who submitted it |
| `progress_of(enrollment_id)` | `WorkCardProgressDTO` | Completed cases per case type against the requirements (BR-09); makes the card if missing |
| `get_case(case_id)` | `CaseDTO` | |
| `can_read_case(actor, case_id)` | `bool` | For media (case photos) |
| `can_read_step(actor, step_id)` | `bool` | P1.5: the step's case is in scope, or the student did the step; for media (step photos) |
| `readable_cases(actor, case_ids)` | `frozenset[int]` | P1.14: `can_read_case` for many at once: the ids the actor may read (the media of a patient's record) |
| `readable_steps(actor, step_ids)` | `frozenset[int]` | P1.14: `can_read_step` for many at once |
| `steps_waiting_count(actor)` | `int` | Home figures: submitted steps in the supervisor's scope, not their own |
| `submitted_steps_count()` | `int` | Home figures: submitted steps of every clinic |
| `steps_done_on(clinic_id, day)` | `Sequence[StepDTO]` | P1.11: steps approved on the day (clinic time zone) in cases of the clinic, by approval time; `student_id` is who did the step (F8) |

DTOs: `WorkCardDTO` (P1.6: `term_id`), `CaseDTO` (P1.6: `course_id`, `exercise_no`,
`completed_by_id`, `completed_at`, `created_at`), `StepDTO` (P1.6: the template's name, grading
scheme and required files copied onto the step, `note`, `comment`, `returned_at`,
`media_ids`), `ProgressDTO`, `WorkCardProgressDTO`; read models `CaseDetailDTO`,
`WorkCardDetailDTO` (its card is a `NamedWorkCardDTO`, P1.14: the course's and term's names);
the steps of both are `NamedStepDTO` (P1.18: the names of the supervisor who decided),
`WaitingStepDTO`, `ApprovalItemDTO`. Enums: `CaseStatus`, `StepStatus`.
Scope: a student their own cards and cases (and a step they did, after a transfer); a
supervisor the cards of the courses in their scope or run in their clinics, and the cases whose
clinic or course their scope covers (`SupervisorScopeDTO.covers`, BR-07); management and the
super admin all. Errors: `step_status`, `step_locked`, `step_out_of_order`,
`step_media_required`, `invalid_grade` (field `grade`), `comment_required`, `own_work` (403),
`case_not_open`, `steps_not_approved`, `case_exists`.
Uses: academics (enrollments, courses, `get_courses` for the names on the cards P1.14,
templates, requirements, `validate_grade`, scope),
referrals (`get_referral`, `mark_in_treatment` on the first submit, `complete_referral`),
diagnosis (`get_plan_items`, `mark_plan_items` → done, `submitted_for` for the approvals queue),
patients (`end_assignments` of the case on completion; `get_patient_summaries` for the names on
the approvals queue, P1.16), media (`attach`, `media_of`), accounts (`users_with_role` for the
supervisors to notify; `get_users` for the students' names on the approvals queue, P1.16, and the
supervisors' names on the steps, P1.18), setup
(`get_treatment_type`, `current_term`, `list_terms` P1.14), core `Notifier`. Every facade is passed lazily (`core.lazy`). Until referrals
is built (P1.7), opening a case and completing one with a referral answer 501.

## media

`MediaFacade` · DTOs in `apps.media.application.dtos` · fake `InMemoryMediaFacade` ·
**built (P1.5)**

| Function | Returns | Notes |
| --- | --- | --- |
| `get_media(media_ids)` | `Sequence[MediaDTO]` | In the order of the ids; to check a step has its photo or X-ray |
| `attach(media_ids, owner, *, by_user_id=None)` | `Sequence[MediaDTO]` | `owner = MediaOwner(OwnerKind.STEP, id, patient_id)`. Same patient as the files (`media_wrong_patient`); attached to another record → `media_already_attached` (409), except between diagnoses: versions share their X-rays and the file stays with the first. P1.5: with `by_user_id`, a file not attached yet must be that user's upload, else `NotFoundError` |
| `media_of(owner)` | `Sequence[MediaDTO]` | Oldest first |
| `signed_url(media_id)` | `SignedUrlDTO` | Expires after 10 minutes; caller checks scope |

Enums: `MediaKind` (photo, xray), `OwnerKind` (diagnosis, case, step, ticket). `MediaDTO` has
`patient_id` (P1.5; `None` for fault photos).
Read scope (`GET /media/{id}/`): a file not attached yet, its uploader only; else the patient
(`PatientsFacade.can_read_patient`) and the owner (`DiagnosisFacade.can_read_diagnosis`,
`WorkcardsFacade.can_read_case` / `can_read_step`, `MaintenanceFacade.can_read_ticket`). A
technician sees fault photos only. Until P1.9, ticket files answer 501.
`GET /patients/{id}/media/` (P1.14) lists for a student the attached files of a patient assigned
to them that this scope lets them open; it asks `readable_diagnoses`, `readable_cases` and
`readable_steps` once each.
Uses: core `FileStorage` (S3 adapter), `Clock`, `AuditLogger`; patients, diagnosis, workcards,
maintenance (`can_read_*` and, from P1.14, `readable_*`; passed lazily); setup (`get_setting("photo_max_mb")`,
`clinic_of_sensor_key`); scheduling (`sensor_clinic_ids`).
Sensor images (`SensorImage`, decisions.md 2026-12-27) stay inside media: a taken one is a `MediaFile`.
Errors: `sensor_key_invalid` (403), `sensor_export_invalid`.

## scheduling

`SchedulingFacade` · DTOs in `apps.scheduling.application.dtos` · fake `InMemorySchedulingFacade` ·
**built (P1.5b, P1.8)**

| Function | Returns | Notes |
| --- | --- | --- |
| `assignments_on(clinic_id, day)` | `Sequence[ChairAssignmentDTO]` | P1.8: the clinic's distribution of the day with attendance (`present` is `None` until marked), by session and chair (F8) |
| `affected_assignments(chair_id, *, from_day)` | `Sequence[ChairAssignmentDTO]` | P1.8: active assignments on the chair from `from_day` on, by day and session, for the supervisor to move when the chair goes out of service (BR-12) |
| `occupancies_on(clinic_id, day)` | `Sequence[OccupancyDTO]` | P1.5b: who sat at which chair and when (F8, reports) |
| `tell_chair_out(chair_id, *, by_user_id)` | `None` | BR-12, SYS-03: the chair just went out of service; notifies the students sitting there or planned on it in the next 7 days and the clinic's supervisors, except the person who did it |
| `can_view_board(user_id)` | `bool` | P1.5b: the dean, or an active `ChairBoardAccess` grant (the dashboard hides Live chairs otherwise) |
| `sensor_clinic_ids(actor)` | `frozenset[int]` | BR-16: the clinics whose sensor images the user may see now (media): a seated student's clinic, a supervisor's clinics, none for others |

Enums: `ChairState` (available, busy, reserved, out_of_service), `OccupancyEndReason` (freed, session_end).
Errors (P1.5b): `no_session_now`, `chair_out_of_service`, `chair_busy`, `chair_not_busy`, `students_count`,
`not_a_student`, `student_already_seated`, `not_an_admin`, `permission_denied`. P1.8: `date_range_invalid`,
`day_in_past`, `course_not_in_clinic`, `session_not_in_clinic`, `chair_not_in_clinic`, `chair_taken`,
`chair_full`, `not_enrolled`, `student_twice` (already planned at overlapping hours, in any clinic),
`attendance_in_future`, `invalid_distribution` (dashboard form).
Uses: setup (chairs, layout, sessions, `chair_layout_version`, `sensor_bridges` P1.13), academics (enrollments, students per chair,
scope), accounts (`has_role`, `get_users`, `search_users`, `users_with_role`), maintenance (`blocking_tickets_of`, P1.9),
notifications (as `Notifier`).

## maintenance

`MaintenanceFacade` · DTOs in `apps.maintenance.application.dtos` · fake
`InMemoryMaintenanceFacade` · **built (P1.9)**

| Function | Returns | Notes |
| --- | --- | --- |
| `rounds_on(clinic_id, day)` | `Sequence[RoundDTO]` | F6/F18; morning first, with their `checks` (P1.11) |
| `tickets_opened_on(clinic_id, day)` | `Sequence[TicketDTO]` | P1.11: faults reported in the clinic on the day (clinic time zone), whatever their status now, oldest first (F6/F18) |
| `open_tickets(*, clinic_id=None)` | `Sequence[TicketDTO]` | Oldest first |
| `can_read_ticket(actor, ticket_id)` | `bool` | For fault photos |
| `blocking_tickets_of(chair_ids)` | `Mapping[int, TicketDTO]` | P1.9: the oldest open ticket in a blocking category per chair that has one (BR-12), for the live chair board's reason and ETag |

Enums: `RoundKind`, `TicketStatus`; `UNRESOLVED`. `TicketDTO` (P1.9) adds `blocks_chair`,
`description`, `resolution`, `chair_check_id`, `round_id`; `RoundDTO` adds `late`, `checks` and
`ticket_ids`. Errors: `round_exists` (409), `note_required`, `category_required`,
`fault_category_not_found`, `chair_not_in_clinic`, `checklist_item_not_found`, `check_twice`,
`ticket_status` (409), `reason_required`, `chair_has_blocking_ticket` (409),
`permission_denied`. Notifications (core `Notifier`): `ticket_opened`, `ticket_resolved`.
Uses: setup (`set_chair_status`, chairs, checklist, fault categories), accounts
(`users_with_role`), media (`attach`), academics (`supervisor_clinic_ids`), core `Notifier`.
Used by: scheduling (`blocking_tickets_of`), media (`can_read_ticket`).

## notifications

`NotificationsFacade` (extends core's `Notifier`) · fake `InMemoryNotificationsFacade`
(core's `FakeNotifier` plus the unread count)

| Function | Returns | Notes |
| --- | --- | --- |
| `notify(recipient_ids, type, title_key, body_key, params=None, target=None)` | `None` | Core's `Notifier` port (P1.10): one row per recipient in their language, then a push by a Celery task after the commit. Callers notify after their own commit, so a failure is logged and never raised |
| `unread_count(user_id)` | `int` | |

`type` is one of `domain/events.py` `EVENT_TEXTS`; `title_key` / `body_key` are
`notifications.<type>.title` / `.body`, and `params` fill the texts' placeholders (a pair
`<name>_ar` / `<name>_en` gives `<name>` in the recipient's language). A new event adds its
texts there, with the Arabic in `locale/ar`.

DTOs: `NotificationDTO`, `NotificationPage`, `PushOutcome`. Uses: accounts' `DeviceTokens`
(tokens and each user's phone language) and `ForgetDeviceTokens` (dead tokens) services,
passed by the container behind its `DeviceTokenReader` and `DeadTokenRemover` ports.

## reports

`ReportsFacade` · fake `InMemoryReportsFacade` · no tables · **built (P1.11)**

| Function | Returns | Notes |
| --- | --- | --- |
| `home_figures(actor)` | `HomeFiguresDTO` | A figure outside the role is `None` (DB-16) |

Figures per role: reception `patients_today`, `patients_this_term`, `diagnosis_queue`; the super
admin, the dean and management those plus `open_referrals`, `approvals_waiting` and
`chairs_out_of_service`, for every clinic; a supervisor `diagnosis_queue`, `open_referrals`, `approvals_waiting` (diagnoses
and steps waiting for them) and `chairs_out_of_service`, for the clinics they work in
(`supervisor_clinic_ids`); other roles none. Accounts' home page reads it through
`accounts.container.reports()`.

The report pages (`/dashboard/reports/…`, `admin.py`) use reports' own query services
(`ReportScope`, `DailyClinicReport`, `ChairStatusReport`, `ReferralStatistics`), not the facade.
A clinic outside the actor's scope is `NotFoundError`; reception and app roles get
`permission_denied`. DTOs: `HomeFiguresDTO` and the report DTOs (`DailyClinicReportDTO`,
`ChairStatusReportDTO`, `ReferralStatsDTO` and their rows).

Uses: setup (clinics, chairs, sessions, current term, fault categories), academics
(`supervisor_clinic_ids`, `get_course`), accounts (`get_users`), patients (`registered_count`,
`waiting_in_queue`), referrals (`open_referrals_count`, `referrals_sent_between`), diagnosis
(`submitted_for`, `submitted_count`), workcards (`steps_waiting_count`, `submitted_steps_count`,
`steps_done_on`), scheduling
(`assignments_on`), maintenance (`rounds_on`, `tickets_opened_on`). Every facade is passed lazily
(`core.lazy`).

## API outline (Release 1)

Every endpoint below is routed and in the schema at `/api/v1/schema/` (browse it at
`/api/v1/docs/`). Until its module is built it checks the role, then answers **501** in the
standard error format: `{"code": "not_implemented", "message": "…", "details": {"planned_in":
"P1.x"}}`. Roles come from `apps.accounts.api.permissions`. Auth and `/me/` (P0.3) are built;
`/lookups/` and `/clinics/` are built (P1.1).

| Module | Method and path | Roles | Built in |
| --- | --- | --- | --- |
| setup | `GET /lookups/` | All | P1.1 |
| setup | `GET /clinics/` (`?type=`, `?with=chair_status`) | All | P1.1 |
| patients | `GET /patients/` · `GET /patients/{id}/` | Student, Supervisor | P1.3 |
| patients | `POST /patients/{id}/transfer/` | Supervisor | P1.3 |
| patients | `GET /diagnosis-queue/` · `POST /diagnosis-queue/{id}/assign/` | Supervisor | P1.3 |
| patients | `POST /diagnosis-queue/{id}/cancel/` (reason) | Supervisor; reception on the dashboard | T-FVJXHCW8Q0KBY (built) |
| diagnosis | `POST /diagnoses/` · `PATCH /diagnoses/{id}/` · `POST /diagnoses/{id}/submit/` | Student | P1.4 (built) |
| diagnosis | `GET /diagnoses/{id}/` | Student, Supervisor | P1.4 (built) |
| diagnosis | `GET /diagnoses/{id}/supervisors/` (the supervisors submit accepts; the diagnosis' student only) | Student | P1.19 (built) |
| diagnosis | `GET /patients/{id}/diagnoses/` (a patient assigned to the student) | Student | P1.14 (built) |
| diagnosis | `POST /diagnoses/{id}/approve/` · `/return/` | Supervisor | P1.4 (built) |
| diagnosis | `POST /diagnoses/{id}/xrays/` (while it is submitted) | Supervisor | T-DR12B8G3DP4TA (built) |
| diagnosis | `GET /diagnoses/to-refer/` (approved, with items not referred yet) | Supervisor | T-CAGWW12G0Z48J (built) |
| media | `POST /media/` · `GET /media/{id}/` | Student, Supervisor, Technician | P1.5 (built) |
| media | `GET /patients/{id}/media/` (a patient assigned to the student) | Student | P1.14 (built) |
| media | `POST /sensor-bridges/images/` | The clinic's PC, with the clinic's upload key | T-6R35ZM9XHXRMV (built) |
| media | `GET /sensor-bridges/taken/` | The clinic's PC, with the clinic's upload key | T-D3E3EY4WEWXG2 (built) |
| media | `GET /sensor-images/` | Student, Supervisor | T-6R35ZM9XHXRMV (built) |
| media | `POST /sensor-images/{id}/attach/` | Student, Supervisor | T-6R35ZM9XHXRMV, T-DR12B8G3DP4TA (built) |
| media | `DELETE /sensor-images/{id}/` | Supervisor | T-6R35ZM9XHXRMV (built) |
| workcards | `GET /workcards/` · `GET /workcards/{id}/` · `GET /cases/{id}/` | Student, Supervisor | P1.6 (built) |
| workcards | `POST /steps/{id}/submit/` | Student | P1.6 (built) |
| workcards | `GET /cases/to-complete/` | Supervisor | T-9XYTTK7VYKMD6 (built) |
| workcards | `POST /steps/{id}/approve/` · `/return/` · `POST /cases/{id}/complete/` · `GET /approvals/` | Supervisor | P1.6 (built) |
| workcards | `POST /steps/{id}/xrays/` (while it is submitted) | Supervisor | T-DR12B8G3DP4TA (built) |
| referrals | `GET /referrals/` · `POST /referrals/` · `POST /referrals/{id}/accept/` · `/reject/` · `/assign/` · `GET /referrals/{id}/eligible-students/` | Supervisor | P1.7 |
| referrals | `GET /patients/{id}/referrals/` (a patient assigned to the student) | Student | P1.14 (built) |
| scheduling | `GET /schedule/` | Student, Supervisor | P1.8 (built) |
| scheduling | `GET /clinics/mine/` | Supervisor | T-7B9R4TVXZEQJK (built) |
| scheduling | `GET /clinics/{id}/today/` · `POST /attendance/` · `POST /assignments/{id}/move/` | Supervisor | P1.8 (built) |
| scheduling | `GET /clinics/{id}/chairs/now/` · `GET /clinics/{id}/seatable-students/` · `POST /chairs/{id}/seat/` · `POST /chairs/{id}/free/` | Supervisor | P1.5b |
| scheduling | `GET /sensor-bridges/` | Student, Supervisor | P1.13 (built) |
| maintenance | `POST /rounds/` · `POST /tickets/{id}/start/` · `/external/` · `/resolve/` · `POST /chairs/{id}/status/` · `GET /chairs/{id}/history/` | Technician | P1.9 (built) |
| maintenance | `GET /tickets/` · `POST /tickets/` | Technician, Supervisor | P1.9 (built) |
| notifications | `GET /notifications/` · `POST /notifications/read/` | All | P1.10 (built) |

Not planned (deferred, build-prompts section 1): `POST /cases/` (lab cases), `GET /logbook/`,
`GET /case-finder/`. `GET /clinics/?with=chair_status` is served by setup (chair status is
setup data), not by maintenance. Academics and reports have no app endpoints in Release 1.

**A module not built yet.** A built endpoint that calls a facade still raising
`NotImplementedError` answers **501 `not_implemented`** in the same format (core's exception
handler, P1.3), never 500; its transaction is rolled back.

**Building an endpoint.** Replace its `planned_view(...)` in `api/views.py` with the real view
under the same URL name, keeping the same roles; its placeholder test in
`backend/tests/test_api_outline.py` then drops out on its own, and the module's own API tests
take over.
