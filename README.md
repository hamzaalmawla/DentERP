# SPU Dental Clinic System

A software system that replaces the paper forms used in the clinics and labs of the **Faculty of Dentistry at Syrian Private University (SPU)**.

Today, patient diagnosis, referrals, student work cards, chair schedules and chair maintenance are all recorded on paper (SPU/AQM forms M-09-Den-F1 to F18). There is no patient archive: a patient is often treated for one tooth and the rest of the treatment plan is lost. This project moves the whole flow into one system, so every patient has a complete record, every step a student performs is approved and graded by a supervisor, and the faculty has live reports.

## Status

What is built, prompt by prompt ([build-prompts.md](docs/build-prompts.md)). From Phase 2 on, the
work left is the tri task register in [tasks/](tasks/README.md): see the live state with `/tri:status`
or on the Trello board, and how the two of us run it in [tasks/TEAM.md](tasks/TEAM.md). The API endpoints
of modules not built yet already exist and answer **501 `not_implemented`**; the contract each
module will honour is in [docs/contracts.md](docs/contracts.md).

| Prompt | What | State |
| --- | --- | --- |
| P0.1 | Repository, Docker, CI, conventions | Done |
| P0.2 | `core`: base model, soft delete, audit log, history, error format, shared ports | Done |
| P0.3 | `accounts`: login (JWT), roles, lockout, password change, push tokens | Done |
| P0.4 | Web dashboard shell (Unfold, Arabic RTL), users, roles, audit log viewer | Done |
| P0.5 | Skeletons and facades of the 11 other modules, API outline, import rule | Done |
| P1.1 | `setup`: terms, departments, clinics and chairs (status with history), sessions, lookup lists, system settings; `GET /lookups/` (ETag) and `GET /clinics/`; Facilities, Lists and Settings screens; `seed_defaults`; department on users | Done |
| P1.2 | `academics`: courses with their clinics, case requirements, step templates and supervisors; grading schemes; enrollments; supervisor scope; eligible students (BR-05); `validate_grade`; Excel import of students and enrollments; Academic setup screens; `seed_academics`; `AccountsFacade` (users, student import) and `core.lazy` | Done |
| P1.3 | `patients`: registration with the file number (`YYYY-NNNNNN`) and duplicate checks, details with history, diagnosis queue, assignment (US-09, US-10), transfer (service and endpoint); `GET /patients/`, `GET /patients/{id}/`, `POST /patients/{id}/transfer/`, `GET /diagnosis-queue/`, `POST /diagnosis-queue/{id}/assign/`; Patients and Diagnosis queue screens; `NotImplementedError` → 501 | Done |
| P1.4 | `diagnosis`: F1 draft with every section (FDI teeth, several codes per tooth, index ranges), submit, approve, return, versions after approval (SYS-05), medical alerts (also batched for the patient list); `POST /diagnoses/`, `GET`/`PATCH /diagnoses/{id}/`, `/submit/`, `/approve/`, `/return/`, `GET /diagnoses/{id}/supervisors/` (P1.19: who the student can submit to); Clinical → Diagnoses and Approvals → Diagnoses to approve screens; setup, academics and patients facade additions; notifications `notify` logs only until P1.10 | Done |
| P1.5 | `media`: photo and X-ray upload (JPEG/PNG checked by content, size from `photo_max_mb`, Idempotency-Key), metadata removed, random names in the private bucket, thumbnails by a Celery task, signed links valid 10 minutes for `S3_PUBLIC_ENDPOINT_URL`, read scope through the owners' facades; `POST /media/`, `GET /media/{id}/`; diagnosis X-rays now attached; core's S3 `FileStorage` adapter | Done |
| P1.5b | `dean` role (dashboard only, all of the super admin's rights; `grant_dean` command; only the dean gives or removes it), `ADMIN_ROLES` in every module; chair labels and a floor plan per clinic (**Floor plan** on Facilities → Clinics); `scheduling`: supervisors seat 1–3 students at a free in-service chair during a session and free it (`GET /clinics/{id}/chairs/now/`, `/clinics/{id}/seatable-students/`, `POST /chairs/{id}/seat/`, `/chairs/{id}/free/`), a Celery beat job frees chairs at session end; **Live chairs → Live chair board** (`/dashboard/live-chairs/`, refreshed every 10 s) for the dean and users the dean grants under **Board access**; facade `occupancies_on`, `can_view_board` | Done |
| P1.6 | `workcards`: one work card per enrollment (made on enrollment; a migration gives cards to earlier enrollments), cases from referrals with steps copied from the templates, submit (order rule BR-06, required photo / X-ray), approve with a grade by the step's scheme, return with a comment, complete (referral completed, plan items done, BR-08), transfer of open cases keeping each step's credit (BR-09), progress counting completed cases; `GET /workcards/`, `/workcards/{id}/`, `/cases/{id}/`, `POST /cases/{id}/complete/`, `/steps/{id}/submit/`, `/approve/`, `/return/`, `GET /approvals/` (steps and diagnoses); Clinical → Work cards, Cases and Approvals → Steps to approve, Cases to complete screens. Referral calls answer 501 until P1.7 | Done |
| P1.7 | `referrals`: refer plan items of an approved diagnosis to a treatment clinic of their department (BR-04: one open referral per plan item, also kept by the database), accept, reject with a reason (plan items planned again), assign to an eligible student (BR-05; opens the case on their work card and the treatment assignment), in treatment on the first step submitted, completed with the case; `POST /referrals/`, `GET /referrals/?direction=in\|out&status=`, `/referrals/{id}/accept/`, `/reject/`, `/assign/`, `GET /referrals/{id}/eligible-students/`; **Clinical → Referral board** (status, age in days, clinic / department / status filters, accept / reject / assign) | Done |
| P1.8 | `scheduling`: chair distribution (`ChairAssignment`) and attendance (`Attendance`): a fair auto-suggestion per clinic, course and date range (never out-of-service chairs, at most the course's students per chair, enrolled students only), save per date and session, move a student to another chair for a session, mark attendance in bulk, assignments affected when a chair goes out of service; `GET /schedule/`, `GET /clinics/{id}/today/`, `POST /attendance/`, `POST /assignments/{id}/move/`; **Scheduling → Chair distribution** and **Attendance** pages; the live chair board shows planned chairs as reserved, seating a planned student marks them present, planned students come first in `/seatable-students/`; facade `assignments_on`, `affected_assignments` | Done |
| P1.9 | `maintenance`: rounds (`Round`, `ChairCheck`; one per clinic, kind and day, BR-11; only the failed checks are sent, so "all OK" is one empty request; only the super admin or the dean changes a submitted check), tickets (`Ticket`, `TicketEvent`: open → in progress → external repair → resolved, notes required, who fixed it), a failed check opens a ticket, a blocking fault category takes the chair out of service until its last blocking ticket is resolved (BR-12), chair status by hand with a reason, chair history; `POST /rounds/`, `GET`/`POST /tickets/`, `/tickets/{id}/start/`, `/external/`, `/resolve/`, `POST /chairs/{id}/status/`, `GET /chairs/{id}/history/`; **Maintenance → Chair status board**, **Tickets** (supervisors: report a fault), **Rounds**; facade `blocking_tickets_of` shown on the live chair board; notifications `ticket_opened`, `ticket_resolved` | Done |
| P1.10 | `notifications`: one row per recipient and event (SYS-03) with the title and body in the recipient's language (the language of their phone, sent as `Accept-Language` to `POST /me/devices/`; Arabic without one), then a push through Firebase Cloud Messaging by a Celery task after the commit (a failure is logged and the row stays; dead tokens are deactivated; skipped without `FIREBASE_CREDENTIALS_FILE`); `GET /notifications/` (newest first, paginated, `unread_count`), `POST /notifications/read/` (`ids` or `all`); patients now notify on assign and transfer; facade `unread_count` | Done |
| P1.11 | `reports` (read-only, no tables) and the main dashboard screens: **Home** cards per role and scope (patients registered today and this term, diagnosis queue, open referrals, approvals waiting, chairs out of service; reception sees only patients and the queue; supervisors their own clinics); **Reports** pages with filters and Excel export (PDF deferred): daily clinic report F8, chair status report F6/F18 and referral statistics, for the super admin, the dean, management and supervisors (own clinics); facade additions `steps_done_on` (workcards), `tickets_opened_on` (maintenance; `rounds_on` now carries the checks), `referrals_sent_between` (referrals); management read-only and role refusal checked on every screen; Arabic pass; [dashboard checklist](docs/dashboard-checklist.md) | Done |
| P1.12 | Backend acceptance and demo data: `seed_demo` (`make seed-demo`; development and staging only; every role, 20 students, 30 patients, diagnoses, referrals, cases and steps in every state, a week of chair distribution, rounds and tickets, floor plans, a board grant; made through the services, safe to run again); the end-to-end API test of the whole Release 1 flow (`backend/tests/test_release1_flow.py`); every Release 1 Must requirement, business rule and user story traced to a test (`backend/tests/test_release1_traceability.py`; gaps: the app home screens ST-02 and SV-02, built by the app from tested endpoints); the OpenAPI schema exported to [docs/openapi.yaml](docs/openapi.yaml) for the mobile track (a test keeps it equal to the code); coverage of `domain/` and `application/` 99% (NFR-12, target 70%) | Done |
| P1.13 | X-ray sensor bridge (Nanopix Bridge on each clinic's PC): `sensor_number` and `sensor_pairing_code` on clinics (**Facilities → Clinics → X-ray sensor**; the code is never shown in the list); `GET /sensor-bridges/` gives a student the bridge of the clinic they are seated in now and a supervisor those of their clinics (BR-16); setup facade `sensor_bridges`. The app part is P2.10 | Done |
| P1.14 | Student reads of a patient assigned to them (ST-04): `GET /patients/{id}/diagnoses/`, `/patients/{id}/referrals/` and `/patients/{id}/media/` (the signed links stay on `GET /media/{id}/`); work cards carry the names of their course and term; facade additions `get_courses` (academics), `readable_diagnoses` (diagnosis), `readable_cases` and `readable_steps` (workcards). The app shows them on the student's patient record and work cards (P2.4g) | Done |
| P2.x | Flutter app (`mobile/`): P2.1a skeleton, pinned packages, ARB merge tool and mobile CI done; student screens built but not yet reachable from the tabs: notifications list and unread badge (P2.3c), My patients and patient record (P2.4b), dental chart and periodontal widgets (`mobile/lib/shared/clinical/`, P2.4c), work cards (P2.5a), My schedule (P2.5c); the rest is in the [task register](tasks/README.md) | In progress |

## Running everything

Everything runs in Docker; only **Docker with Docker Compose** and **make** are needed on your
machine. Run every command from the repository root. `make help` lists them all.

### One command (Windows, no make needed)

Open Docker Desktop, open the repository in VS Code, and in its terminal run:

```powershell
.\run
```

`run.cmd` creates `deploy/.env` if it is missing, builds and starts every service with the web
server on port **8018**, runs `seed_defaults`, `seed_academics` and `create_demo_users`, then
opens http://localhost:8018/dashboard/ (log in as `demo_dean`, password `Spu-Demo-2026`). It is
safe to run again. On a slow connection the image build retries once, and if it still cannot
finish it starts with the image built last time. Every checkout and worktree shares the same
containers, so running it from a different folder recreates them from that folder. `.\run stop`
stops everything (data is kept). Set `WEB_PORT` in your shell first to use another port.

### First run

```bash
make up
```

This creates `deploy/.env` from `deploy/.env.example` (change values there, never in the
example), builds the backend image, then starts PostgreSQL 18, Redis 8, Garage storage (and
creates its bucket), applies the migrations, compiles the Arabic translations, and starts the
web server, the Celery worker and Celery beat. It returns when the web server is healthy.

Then load the default setup data, and create users to log in with:

```bash
make seed
```

`make seed` runs two commands in order. `python manage.py seed_defaults` loads the lists of
SRS section 4 (tooth codes,
medical history items, soft tissue sites, the index set, the chair checklist, fault
categories, round times and the other system settings) and the Release 1 setup: the Oral
Diagnosis and Endodontics departments, a diagnosis clinic (1) and an Endodontics clinic (2)
with 12 chairs each, 5 sessions a day, a current term, and the Endodontics case and treatment
types (data: `backend/apps/setup/seed/defaults.json`). Then `python manage.py seed_academics`
loads the default courses in the current term: the 0–100 grading scheme, the Diagnosis
course (run in clinic 1) and the Endodontics course (run in clinic 2, 1 student per chair,
steps in order) with its case requirements and its 7 step templates (data:
`backend/apps/academics/seed/defaults.json`; it needs `seed_defaults` first). Both are safe
to run again: records already there, including ones changed or deactivated in the
dashboard, are left as they are. Tests never load them unless a test asks for it.



```bash
docker compose -f deploy/docker-compose.yml run --rm web python manage.py create_demo_users
```

This creates one user per role, `demo_dean`, `demo_super_admin`, `demo_management`,
`demo_reception`, `demo_supervisor`, `demo_student` and `demo_technician`, all with the
password `Spu-Demo-2026`. (For your own administrator: `make shell` is a Django shell, or run
`python manage.py createsuperuser` the same way as above.)

For a clinic full of data to try every screen and the app with, load the demo (development
and staging only; it also runs `seed_defaults`, `seed_academics` and `create_demo_users`):

```bash
make seed-demo
```

`python manage.py seed_demo` makes, through the same services the clinic uses (so the audit
log, history and notifications are filled too): 20 students `demo_student_01` to
`demo_student_20` enrolled in the Diagnosis and Endodontics courses, a second supervisor
`demo_supervisor_endo` (Endodontics clinic; `demo_supervisor` gets the diagnosis clinic), a
floor plan with labelled chairs (A1 to C4) for each clinic, the suggested chair distribution of
the coming 7 days, 30 patients with Arabic names (registered only, waiting in the queue,
assigned, and with diagnoses in draft, submitted, returned and approved), referrals sent,
accepted, rejected and assigned, Endodontics cases with steps pending, submitted, returned and
approved (with photos and X-rays) and two completed cases, today's rounds with faults, tickets
open, in progress and resolved (one chair out of service), and the live chair board granted by
`demo_dean` to `demo_management`. Every demo user's password is `Spu-Demo-2026` (or
`--password …`). It is dated today (the real clock). Run it again and nothing changes; `make
clean` starts over. It refuses to run under the production settings (`DEMO_DATA_ALLOWED`).
No push is sent while `FIREBASE_CREDENTIALS_FILE` is empty. It takes about a minute.

The dean role is given only by the dean, or once from the command line to an existing user
(the dean uses the dashboard only; a user with no other role cannot log in to the app):

```bash
docker compose -f deploy/docker-compose.yml run --rm web python manage.py grant_dean <username>
```

### What is running

| What | Where |
| --- | --- |
| Web dashboard (dean, super admin, management, reception, supervisor) | http://localhost:8000/dashboard/ |
| Live chair board (dean, and users the dean granted) | http://localhost:8000/dashboard/live-chairs/ |
| Chair distribution and attendance (super admin, dean, supervisors; management reads) | http://localhost:8000/dashboard/scheduling/chairassignment/planner/ · http://localhost:8000/dashboard/scheduling/chairassignment/attendance/ |
| Reports: daily clinic F8, chair status F6/F18, referral statistics (super admin, dean, management, supervisors; `?export=xlsx` downloads the Excel file) | http://localhost:8000/dashboard/reports/daily-clinic/ · http://localhost:8000/dashboard/reports/chair-status/ · http://localhost:8000/dashboard/reports/referrals/ |
| Clinics, with the X-ray sensor bridge number, pairing code and upload key of each clinic's PC (super admin, dean) | http://localhost:8000/dashboard/setup/clinic/ |
| REST API for the mobile app | http://localhost:8000/api/v1/ |
| iPhone web app (staging and production only; not for users before T-56ZAJAV1SY9N4) | `https://<DOMAIN>/app/` ([deploy/README.md](deploy/README.md), "The web app") |
| API documentation (Swagger) and schema | http://localhost:8000/api/v1/docs/ · http://localhost:8000/api/v1/schema/ |
| Health check (200 when the database and Redis are up) | http://localhost:8000/health/ |
| Privacy policy, no login (`?lang=ar` or `?lang=en`; a draft until the faculty confirms the text) | http://localhost:8000/privacy/ |
| PostgreSQL | `localhost:5432` (user, password and database `spu_dental`) |
| Garage S3 storage | http://localhost:3900 |

Ports can be changed with `WEB_PORT`, `DB_PORT` and `STORAGE_PORT` in your shell. The code in
`backend/` is mounted into the containers and the server reloads on save.

To try the API: log in with `POST /api/v1/auth/login/` (`{"username": "demo_student",
"password": "Spu-Demo-2026"}`), then press **Authorize** in the docs page and paste the
`access` token. A user with several roles also sends the `X-Active-Role` header.
`GET /api/v1/lookups/` and `GET /api/v1/clinics/` answer after `make seed`. The patients
endpoints (`/patients/`, `/diagnosis-queue/`), the diagnosis endpoints (`/diagnoses/`), media
(`/media/`), work cards (`/workcards/`, `/cases/`, `/steps/`, `/approvals/`), referrals
(`/referrals/`) and the chair distribution (`/schedule/`, `/clinics/{id}/today/`,
`/attendance/`, `/assignments/{id}/move/`), maintenance (`/rounds/`, `/tickets/`,
`/chairs/{id}/status/`, `/chairs/{id}/history/`) and notifications (`/notifications/`,
`/notifications/read/`) are built. The other app endpoints answer 501 until their prompt
builds them.

Home and reports (P1.11): http://localhost:8000/dashboard/ opens on **Home**, with one card per
key figure of the active role's scope (reception has no Home and lands on Patients). The
**Reports** group has the daily clinic report (F8), the chair status report (F6/F18) and the
referral statistics: choose the clinic and the date (or the period), then **Export to Excel**
for the same rows as a file. Supervisors see only the clinics they work in. Each role's menus
and what it can do are listed in [docs/dashboard-checklist.md](docs/dashboard-checklist.md).

Notifications (P1.10): every Release 1 event (SYS-03) stores a notification for each recipient,
listed by `GET /api/v1/notifications/` with the `unread_count` and marked read with
`POST /api/v1/notifications/read/` (`{"ids": [...]}` or `{"all": true}`). Each is written in
the language of the recipient's phone (the `Accept-Language` of its `POST /api/v1/me/devices/`),
Arabic for a user with no phone. The `worker` service sends the push through Firebase Cloud
Messaging when `FIREBASE_CREDENTIALS_FILE` in `deploy/.env` names the Firebase service account
JSON file as the `worker` container sees it (mount the file into it; never commit it); left
empty, as in development, push is skipped and the notifications are only in the list. A failed push is logged in the worker log and the
notification stays.

The setup screens (Facilities, Lists, Settings) and the Academic setup screens (courses,
grading schemes, enrollments, supervisors, and **Import students** at
http://localhost:8000/dashboard/academics/enrollment/import/, with downloadable Excel
templates) are in the dashboard for `demo_super_admin`. Import the students first, then
their enrollments. An imported student logs in to the app with their university ID as the
username and the temporary password on the import's page.

Students are imported by the `worker` container (it must be running), 20 rows at a time, and the
page shows the progress; it can be left and opened again from **Import students**. The new
passwords stay on that page until **I have saved the passwords** is pressed, or for 24 hours
(`academics.forget_import_passwords`, every hour, removes them), and are never stored in clear. If
the worker stops half way, the page offers **Continue the import** after two minutes.

Reception (`demo_reception`) works in **Patients** (http://localhost:8000/dashboard/patients/patient/):
register a patient (a national ID already registered blocks saving; the same name and phone
asks to confirm), search by file number, national ID, name or phone, edit details (the page
shows their change history), and **Send to diagnosis clinic** from the patient's page. **Diagnosis
queue** (http://localhost:8000/dashboard/patients/diagnosisqueueentry/) shows today's queue with
each patient's status. Supervisors read the patients and the queue of their scope under
**Clinical**; management reads everything. A supervisor assigns a waiting patient to a student
in the app (`POST /api/v1/diagnosis-queue/{id}/assign/`); the student must be enrolled this
term in a course run in that clinic (with the seed data: the Diagnosis course, clinic 1).

The student then fills the diagnosis in the app (`POST /api/v1/diagnoses/` with the patient,
`PATCH /api/v1/diagnoses/{id}/` with the F1 sections, `POST …/submit/` with a supervisor of the
clinic). Supervisors read diagnoses under **Clinical → Diagnoses**
(http://localhost:8000/dashboard/diagnosis/diagnosis/) and approve or return them under
**Approvals → Diagnoses to approve**
(http://localhost:8000/dashboard/diagnosis/submitteddiagnosis/), or in the app
(`/approve/`, `/return/`); management reads every diagnosis. An approved diagnosis is locked:
`POST /api/v1/diagnoses/` with `"revise": true` starts its next version.

Referrals (P1.7): a supervisor of the clinic where the diagnosis was made refers plan items of
an approved diagnosis (`POST /api/v1/referrals/` with `diagnosis_id`, `plan_item_ids`,
`to_clinic_id`, optional `procedure` and `note`) to a treatment clinic of the items' department.
Supervisors of the receiving clinic see it in their inbox (`GET /api/v1/referrals/?direction=in`;
`out` is the sent list) and on **Clinical → Referral board**
(http://localhost:8000/dashboard/referrals/referral/), where management sees every referral.
They accept it, or reject it with a reason, then assign it to a student from
`GET /api/v1/referrals/{id}/eligible-students/` (students enrolled this term in a course run in
that clinic, with their progress): the case opens on the student's work card. The first step
submitted puts the referral in treatment; confirming the case complete closes it.

Chairs (P1.5b): a clinic's chairs get a label and a place on its floor plan under
**Facilities → Clinics → Floor plan** (drag a chair, type its label); `make seed` labels
unlabelled chairs with their number. A supervisor seats one to three students at a free,
in-service chair of their clinic during a session (`GET /api/v1/clinics/{id}/chairs/now/`,
`GET /api/v1/clinics/{id}/seatable-students/?q=`, `POST /api/v1/chairs/{id}/seat/` with
`{"student_ids": [...]}`, `POST /api/v1/chairs/{id}/free/`). Celery beat runs
`scheduling.end_finished_occupancies` every minute (`CELERY_BEAT_SCHEDULE`), which frees the
chairs whose session is over. The dean (`demo_dean`) watches every clinic at
http://localhost:8000/dashboard/live-chairs/ (refreshed every 10 seconds, full screen button)
and gives other super admin or management users access under **Live chairs → Board access**.
Sessions and "now" are Damascus time.

Chair distribution (P1.8): under **Scheduling → Chair distribution**
(http://localhost:8000/dashboard/scheduling/chairassignment/planner/) pick a clinic, a course
and a date range (up to 31 days), press **Auto-suggest** (a fair plan over the in-service
chairs, shown but not saved; students planned at the same hours in another clinic are left out, so
the clinic planned first has the first pick of shared students), change students with the selects, then **Save** (per date and
session; past days stay as they were). The super admin and the dean plan every clinic,
supervisors their own clinics, management only reads. Students planned on a chair that went out
of service are listed at the top to move. **Scheduling → Attendance**
(http://localhost:8000/dashboard/scheduling/chairassignment/attendance/) marks each planned
student present or absent for a clinic and a date (today or earlier). In the app: a student's
chairs for the next 14 days `GET /api/v1/schedule/?date=`, a supervisor's clinic grid
`GET /api/v1/clinics/{id}/today/?date=`, `POST /api/v1/attendance/` with
`{"marks": [{"assignment_id": 1, "present": true}]}` and
`POST /api/v1/assignments/{id}/move/` with `{"chair_id": 2}`. On the live chair board a
chair planned for the session running now shows **Reserved** until a supervisor seats someone,
and seating a planned student marks them present.

Maintenance (P1.9): a technician (`demo_technician`, app only) submits a round with
`POST /api/v1/rounds/` (`{"clinic_id": 1, "kind": "morning", "failed": []}` is "all OK"; a failed
check is `{"chair_id", "item_id", "note", "category_id", "media_ids"}` and opens a ticket). One
morning and one afternoon round per clinic a day. Faults: `POST /api/v1/tickets/` (technicians,
and supervisors for their clinics' chairs), `GET /api/v1/tickets/?unresolved=1&clinic=&chair=`,
then `/tickets/{id}/start/`, `/external/` (`{"note"}`), `/resolve/` (`{"resolution"}`). A fault
category marked "blocks the chair" (**Lists → Fault categories**) takes the chair out of service
until its last such ticket is resolved. `POST /api/v1/chairs/{id}/status/`
(`{"status": "out_of_service", "reason": "…"}`) and `GET /api/v1/chairs/{id}/history/`. On the
dashboard: **Maintenance → Chair status board**
(http://localhost:8000/dashboard/maintenance/ticket/board/), **Tickets**
(http://localhost:8000/dashboard/maintenance/ticket/; supervisors use **Report a fault**) and
**Rounds** (http://localhost:8000/dashboard/maintenance/round/; the super admin can **Change a
check**). The live chair board shows the open fault of an out-of-service chair.

Photos and X-rays: `POST /api/v1/media/` (multipart: `file`, `kind` = `photo` or `xray`,
`patient_id`, optional `taken_at`; header `Idempotency-Key`) stores the image in the Garage
bucket and returns its id; send the id in the diagnosis' `xray_media_ids`. `GET
/api/v1/media/{id}/` returns links valid 10 minutes. They are signed for
`S3_PUBLIC_ENDPOINT_URL` (`deploy/.env`, default http://localhost:3900), because a browser or
phone cannot reach the internal `http://storage:3900`; to open them from a phone on your Wi-Fi,
set it to your computer's LAN address and publish the storage port there. The thumbnail is made
by the Celery worker a moment after the upload. The S3 adapter's tests use moto (no Garage
needed); against the running Garage container:
`docker compose -f deploy/docker-compose.yml run --rm -e DJANGO_SETTINGS_MODULE=config.settings.test -e GARAGE_INTEGRATION=1 web pytest apps/core/tests/test_s3_storage.py`.

**X-ray sensor images from a clinic's PC.** The full guide is
[docs/nanopix-bridge-setup.md](docs/nanopix-bridge-setup.md). In short: on the clinic's page tick **Make a new upload key**, save,
and copy the key shown (once) into Nanopix Bridge's settings on the PC: `cloud.provider` = `rest`,
`cloud.rest_upload_url` = `https://<domain>/api/v1/sensor-bridges/images/`, `cloud.rest_api_key` = the
key. The PC then sends each exported JPEG or PNG over the internet. Seated students and the clinic's
supervisors read them at `GET /api/v1/sensor-images/` and attach them to a diagnosis or step they review. The Celery beat job
`media.delete_old_sensor_images` runs every hour and deletes those older than 24 hours.

To try it without a clinic PC, send an image yourself, then open the list in the app (a student's
X-ray step or step submit screen, or **Clinic today** of a supervisor):

```bash
curl -H "Authorization: Bearer <upload key>" -F file=@xray.png \
  -F 'payload={"id":"try-1","metadata":{"patient_name":"Test"}}' \
  http://localhost:8000/api/v1/sensor-bridges/images/
```

Each image needs another `id`. In the Android emulator set
`S3_PUBLIC_ENDPOINT_URL=http://10.0.2.2:3900` in `deploy/.env`, or the pictures do not load.

### Everyday commands

| Command | What it does |
| --- | --- |
| `make up` / `make down` | Start (rebuilding if needed) / stop every service; data is kept |
| `make ps` / `make logs` | Service health / follow the logs |
| `make test` | Run all backend tests against PostgreSQL and Redis; `make test ARGS="-k lookups -x"` for some |
| `make lint` / `make format` | Check / fix code style (ruff) |
| `make makemigrations` / `make migrate` | Create migrations after a model change / apply them (and compile translations) |
| `make seed` | Load the default setup data (`seed_defaults`), then the default courses (`seed_academics`); safe to run again |
| `make seed-demo` | Load the demo data (`seed_demo`: demo users, students, patients and their whole flow); development and staging only; safe to run again |
| `make makemessages` | Collect new texts into `backend/locale/ar/LC_MESSAGES/django.po`; then write the Arabic `msgstr` and run `make migrate` (or `make compilemessages`) |
| `make schema` | Build and validate the OpenAPI schema into `backend/schema.yml` |
| `make openapi` | Export the OpenAPI schema to `docs/openapi.yaml` for the mobile app; run it after any API change (a test fails while the file differs from the code) |
| `make shell` | Django shell |
| `make clean` | Stop everything and **delete all data** (database, storage) |

Before you push, the same checks as CI must pass: `make lint`, `make test`, `make schema`, and
`makemigrations --check` (CI runs all of them on every pull request,
`.github/workflows/backend-ci.yml`).

### Production image

Staging and production run the `prod` target of `backend/Dockerfile`: the runtime libraries and
the code only, Gunicorn on port 8000, as the non-root user `app`, who cannot change the code. The
same image runs the Celery worker, Celery beat and the migrations (give the command after the image
name). It uses `config.settings.prod` unless `DJANGO_SETTINGS_MODULE` says otherwise, and does not
start until every required variable of `deploy/.env.example` is set. On a server it runs twice: `web`, and
`web-login` only for the addresses that check a password (`WEB_WORKERS` and `LOGIN_WORKERS` in `.env`
set their number of processes). Build it with:

```bash
docker build --target prod -t spu-dental-backend:prod backend
```

The `test` target is that image plus the test libraries. To run the backend tests in it (the
database and Redis of the development stack must be running):

```bash
docker build --target test -t spu-dental-backend:test backend
docker run --rm --network spu-dental_default --env-file deploy/.env -e DJANGO_SETTINGS_MODULE=config.settings.test spu-dental-backend:test
```

### Staging and production

Both run `deploy/docker-compose.prod.yml`: that image with nginx (HTTPS), certbot, PostgreSQL,
Redis, Garage and a nightly encrypted backup. Only nginx has published ports (80 and 443). First
setup, deploy, roll back, backup, restore and certificates: [deploy/README.md](deploy/README.md).
Their variables have their own part in `deploy/.env.example`; development does not use them.
The load test with 300 users, for staging only: [deploy/loadtest/README.md](deploy/loadtest/README.md).

A merge to `main` that changes `backend/` or `deploy/` runs `.github/workflows/deploy-staging.yml`: it
builds the production image and proves that the migrations, the web process and the Celery worker start
in it. With the repository variable `STAGING_DEPLOY` it also publishes the image (`publish`) and
deploys staging over SSH (`on`). The variable, the GitHub environment `staging` and its secrets
(`SSH_HOST`, `SSH_USER`, `SSH_PRIVATE_KEY`, `SSH_KNOWN_HOSTS`, `SSH_PORT`) do not exist yet; a person
creates them: [The staging workflow](deploy/README.md#the-staging-workflow).

### Without Docker

Needs Python 3.13, [uv](https://docs.astral.sh/uv/), PostgreSQL, Redis and GNU gettext
(`msgfmt`, for the Arabic translations) on your machine.

```bash
cd backend
uv sync
set -a && . ../deploy/.env.example && set +a
export POSTGRES_HOST=localhost REDIS_URL=redis://localhost:6379/0 REDIS_CACHE_URL=redis://localhost:6379/1
unset DJANGO_SETTINGS_MODULE
uv run python manage.py compilemessages --ignore ".venv/*"
uv run pytest
```

`DJANGO_SETTINGS_MODULE` is unset so pytest uses `config.settings.test`. To run the server
instead, keep `config.settings.dev` and run `uv run python manage.py migrate`,
`uv run python manage.py seed_defaults`, `uv run python manage.py seed_academics`, then
`uv run python manage.py runserver`.

### Mobile app

The Flutter app is in `mobile/` (Flutter 3.50.2; Android, and a web app for the iPhone; it does not run in Docker).
On a fresh clone, from `mobile/`:

```bash
dart run tool/merge_arb.dart   # builds lib/l10n/app_ar.arb and app_en.arb from l10n/**
flutter pub get
flutter gen-l10n
flutter analyze && flutter test
flutter run                    # needs an Android emulator or a phone (the web app: mobile/README.md, "Web")
```

Strings live in per-feature ARB fragments under `mobile/l10n/`; `lib/l10n/` is generated and
not committed. CI: `.github/workflows/mobile-ci.yml` on changes under `mobile/`. More in
[mobile/README.md](mobile/README.md).

`node mobile/tool/web_speed.mjs mobile/build/web` measures how fast the web app opens on a slow network
([mobile/README.md](mobile/README.md), "Web").

The teeth, the mouth and the gums of the diagnosis are 3D models (`flutter_scene`, ADR-8AG67XFP6MNRH). The first command on a
machine that runs `mobile/hook/build.dart` compiles the engine's shaders and takes several minutes; later ones
do not. To try the teeth and read their speed without a login: `flutter run --profile -t lib/main_teeth_preview.dart`
(the web: `flutter build web --release --no-web-resources-cdn -t lib/main_teeth_preview.dart -o build/web_preview`).

Which backend the app talks to is chosen at build time:
`--dart-define=APP_ENV=dev` (default, `http://10.0.2.2:8000/api/v1/`, the computer's port 8000
as the Android emulator sees it) or `APP_ENV=staging` (address to be confirmed), and
`--dart-define=API_BASE_URL=http://<your-computer's-LAN-address>:8000/api/v1/` for a phone on
the same Wi-Fi, for example `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1/`.
Push notifications are off unless the app is built with `--dart-define=PUSH_ENABLED=true` and
`mobile/android/app/google-services.json` is in place (from the Firebase project
`sy-edu-spu-spu-dental`; the file is gitignored). Without the file the app still starts, with push off. Steps
in [mobile/README.md](mobile/README.md), "Push notifications".
Error reports (Sentry) are off unless the server has `SENTRY_DSN` in its `.env` (staging and
production only) and the app is built with `--dart-define=SENTRY_DSN=<dsn>`. The Sentry project is to
be confirmed. No report holds a patient's or a user's data.
The language the user picks is kept on the phone (`shared_preferences`, key
`core.locale.languageCode`) and sent to the API as `Accept-Language`. The local database
`spu_dental.enc.sqlite` (drift) is encrypted: diagnosis drafts, the upload queue with its images and
cached lookups. An ordinary SQLite tool cannot open it (ADR-0XENQ4JJ1SRD7).

What a user has not sent yet stays there until they send it or delete it: Profile → "Not sent yet" lists it.
The photos of a round, repair or fault report closed unfinished are back when the same form is opened again.

### When something goes wrong

- **A migration error after pulling** (for example a table that changed before release): the
  development database is disposable, so `make clean` then `make up`.
- **Arabic texts show in English**: run `make migrate` (it compiles the translations), and check
  the entry in `django.po` is not marked `#, fuzzy`.
- **Port already in use**: stop the other program, or start with `WEB_PORT=8001 make up`.
- **Tests fail with "Model class … isn't in an application in INSTALLED_APPS"** when run
  without Docker: `DJANGO_SETTINGS_MODULE` is still set to the dev settings; unset it.

### Task register (tri) and the Trello board

The remaining work is one Markdown file per task in `tasks/phase-NN-*/T-<id>.md`, run with
[tri](AGENTS.md) (install: [tasks/TEAM.md](tasks/TEAM.md), section 7). `/tri:next` shows what can
start, `/tri:status` who is doing what, `/tri:visualize` a board with dependencies, and `/tri:run
<phase>` builds up to four independent tasks at once, each in its own worktree. Configuration:
`tri.config.json` (profile `standard`, `branch-pr` on `main`), task template `tri/TASK-template.md`.

The Trello board stays the place everyone looks at. Two workflows keep it in step:

- `.github/workflows/trello-mirror.yml` runs `.github/scripts/trello_tri_mirror.py` on every push
  to `main`, every claim ref created or deleted (`refs/heads/tri/claims/<ID>`), every pull request
  opened, edited or closed, every 30 minutes and by hand. One card per task, `<ID> · <title>`, in
  Backlog, To Do, In Progress, In Review or Done according to the task's state; the build-prompt
  cards (`P2.4 · …`) follow their tasks. The table is in [tasks/README.md](tasks/README.md).
- `.github/workflows/trello-sync.yml` runs `.github/scripts/trello_sync.py` on every push to
  `main`: a commit whose title starts with a card key (`T-…:` or `P1.5: …`; for a merge commit,
  the pull request title) adds a comment with the commit and pull request links to that card.
  **Start every commit and pull request title with its task ID.**

Both need these, in GitHub → Settings → Secrets and variables → Actions:

| Name | Kind | Value |
| --- | --- | --- |
| `TRELLO_API_KEY` | secret | API key of a Trello Power-Up you own (https://trello.com/power-ups/admin) |
| `TRELLO_TOKEN` | secret | Token for that key with read and write access, from a member of the board |
| `TRELLO_BOARD_ID` | variable | The board's short link, `XPP79w6H` |

Without them both workflows pass and print a notice. Their tests run with
`python3 -m unittest discover -s .github/scripts -p "test_*.py"`.

## Project documents

| Document | Source |
| --- | --- |
| Software Requirements Specification (SRS) | [SRS.md](docs/SRS.md) · [PDF](docs/SPU-Dental-SRS.pdf) · [Word](docs/SPU-Dental-SRS.docx) |
| System Design Document | [system-design.md](docs/system-design.md) · [PDF](docs/SPU-Dental-System-Design.pdf) · [Word](docs/SPU-Dental-System-Design.docx) |
| Release 1 build prompts, in order | [build-prompts.md](docs/build-prompts.md) |
| Module contracts: facades, DTOs, track owners, API outline | [contracts.md](docs/contracts.md) |
| Decisions that change the design | [decisions.md](docs/decisions.md) |
| Dashboard: each role's menus and what it can do (P1.11) | [dashboard-checklist.md](docs/dashboard-checklist.md) |
| App screens tried on a real Android phone, with screenshots ([docs/figures/phone-check](docs/figures/phone-check)) | [phone-check.md](docs/phone-check.md) |
| Conventions every Claude Code session follows | [CLAUDE.md](CLAUDE.md) |
| How tasks are claimed, run and closed with tri | [AGENTS.md](AGENTS.md) |
| Task register, team and lanes | [tasks/README.md](tasks/README.md) · [tasks/TEAM.md](tasks/TEAM.md) |
| Graduation report, part 1 (English) | [part1-en.md](docs/report/part1-en.md) · [PDF](docs/report/SPU-Dental-Report-Part1-EN.pdf) · [Word](docs/report/SPU-Dental-Report-Part1-EN.docx) |
| Graduation report, part 1 (Arabic) | [part1-ar.md](docs/report/part1-ar.md) · [PDF](docs/report/SPU-Dental-Report-Part1-AR.pdf) · [Word](docs/report/SPU-Dental-Report-Part1-AR.docx) |
| Project status: what is done, what is left, notes and open points | [project-status.md](docs/project-status.md) |

The Markdown files are the working source; the PDF and Word files are generated from them (see
[Rebuilding the documents](#rebuilding-the-documents)). The diagrams are in
[docs/figures](docs/figures).

## What the system does

- **Patients and diagnosis**: registration, the full diagnosis form (medical history, FDI dental chart, soft tissue, periodontal indices, X-rays, treatment plan).
- **Referrals**: plan items are referred to department clinics and assigned to eligible students.
- **Clinical work cards**: each case is recorded step by step with photos; supervisors approve and grade every step.
- **Chairs and sessions**: distribution of students to chairs and sessions, attendance, daily clinic reports.
- **Maintenance**: morning and afternoon chair rounds, fault tickets, taking chairs out of and back into service.
- **Reports and audit**: figures for management and a full audit log of every change.

Everything the clinic may change (clinics, chairs, sessions, courses, steps, grading, lists) is
configured from the dashboard, not hard-coded. Release 1 covers the Diagnosis and Endodontics
clinics; labs and the other departments come later as data
([build-prompts.md](docs/build-prompts.md), section 1).

| Interface | Users |
| --- | --- |
| Mobile app: Student | Diagnosis, treatment steps with photos, work cards, schedule |
| Mobile app: Supervisor | Approve and grade, refer, assign patients, attendance |
| Mobile app: Maintenance | Chair rounds and fault tickets |
| Web dashboard | Super admin, reception, supervisors (their own clinics) and management (read-only) |

The app and the dashboard are Arabic first (right to left), with English as a second language.

## Architecture

- **Backend:** Python 3.13, Django 5.2 LTS, Django REST Framework, PostgreSQL 18, Celery + Redis 8, S3-compatible storage (Garage). A modular monolith: 13 modules, each with ports and adapters inside; modules talk only through each other's facades ([contracts.md](docs/contracts.md)).
- **Web dashboard:** Django Unfold, inside the same Django project, at `/dashboard/`.
- **Mobile app:** Flutter (Android, and a web app on the iPhone), one app with three role-based interfaces, MVVM.
- **Deployment:** Docker Compose on a cloud server with HTTPS; CI/CD with GitHub Actions.

## Timeline

| Phase | Dates |
| --- | --- |
| Planning, requirements and design | 24 Oct – 20 Nov 2026 |
| Dean sign-off | 21 Nov 2026 |
| Development: backend first, then mobile, then integration, in two parallel tracks; then hardening | 21 Nov – 25 Dec 2026 |
| User acceptance testing | 26 Dec 2026 – 6 Jan 2027 |
| Production deployment and training | 7 – 15 Jan 2027 |
| Handover | 18 Jan 2027 |

## Repository layout

```
CLAUDE.md          conventions every Claude Code session follows
AGENTS.md          how tasks are claimed, run and closed with tri
tri.config.json    tri configuration
tasks/             the task register: one file per task, by phase; README and TEAM
tri/               task template, Definition of Done, registers, ADRs of Phase 2–3
Makefile           development commands (make help)
run.cmd            one-command start on Windows (.\run, port 8018; .\run stop)
backend/           Django project: API, dashboard, Celery jobs
  config/          settings (base, dev, test, staging, prod), urls, celery, wsgi, asgi, /health/
  apps/            one folder per module, layout in System Design section 5
    core/          base model, soft delete, audit log, error format, shared ports
                   (its README is the template every module follows)
    accounts/      users, roles, login, the dashboard shell and its role map
    setup/         terms, departments, clinics, chairs, sessions, lookup lists, settings;
                   seed/defaults.json is the data of seed_defaults
    academics/     courses, case requirements, step templates, grading schemes,
                   enrollments, supervisor scope, the Excel import;
                   seed/defaults.json is the data of seed_academics
    patients/      patients and their file numbers, the diagnosis queue, assignments,
                   transfers
    diagnosis/ referrals/ workcards/ media/
    scheduling/ maintenance/ notifications/ reports/
                   one module each: domain/, application/ (ports, dtos, facade), api/,
                   infrastructure/, testing/ (fakes), tests/, admin.py, container.py
  locale/ar/       Arabic translations
  tests/           project-level tests: module layout, facade contracts, API outline,
                   the import rule; testapp/ exercises core (installed only in tests)
  pyproject.toml   exact library versions (locked in uv.lock)
  Dockerfile       dev, prod and test images
mobile/            Flutter app (Android, iPhone web app); README.md says how to run it
  lib/             main.dart, app.dart; core/, shared/, features/<area>/<feature>/ (MVVM)
  l10n/            ARB fragments per feature, merged by tool/merge_arb.dart
  assets/          the faculty seal and the bundled font (Readex Pro, SIL Open Font License)
                   models/ and materials/: the 3D teeth (CC BY 4.0, models/README.md), mouth and gums, and their shaders
  tool/            merge_arb.dart and the right-to-left layout check
  test/            mirrors lib/; test/tool/ tests the tools
deploy/            docker-compose.yml for development; docker-compose.prod.yml with nginx/ and backup/
                   for staging and production, README.md is its runbook; .env.example, Garage config;
                   loadtest/ with the load test
docs/              SRS, design, contracts, decisions, build prompts, report, figures
tools/             scripts that generate the PDF and Word documents and the diagrams
.github/workflows/ CI: backend-ci (ruff, migrations check, translations, schema, pytest);
                   mobile-ci (ARB merge, gen-l10n, build_runner, flutter analyze, test and web build);
                   uptime-check (asks /health/ of the server every 15 minutes; off until the
                   repository variable HEALTH_URL is set, e.g. https://<host>/health/);
                   trello-sync (comments the commit on a task's card when it reaches main);
                   trello-mirror (keeps every task's card in the list of its state)
.github/scripts/   trello_sync.py, trello_tri_mirror.py and their tests
```

## Keeping this README up to date

This file is the one place that says how to run the project. **Every task updates it in the
same pull request** (in a batch run, the integration commit does) when it adds or changes anything here: a service, a port, a command
or `make` target, an environment variable, a seed or demo command, a URL, a new folder, or the
state of a prompt in the [Status](#status) table. The standard footer of
[build-prompts.md](docs/build-prompts.md) and [CLAUDE.md](CLAUDE.md) both say so.

## Rebuilding the documents

Requires Python with `python-docx` and Microsoft Word on Windows.

```bash
pip install python-docx
python tools/figures/make_figures.py
python tools/build_docs.py
powershell -ExecutionPolicy Bypass -File tools/export_pdf.ps1
```

## Team

Supervised by Dr. Mouhib Alnoukari and Amer Khourshed.


- Hamza Almawla
- Zeannab Alhommsi

Software Engineering, Syrian Private University — 2026/2027
