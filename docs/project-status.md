# SPU Dental Clinic System — Project Status and Notes

As of 7 December 2026, after P1.12 and the two fixes of 6 December were merged (`main` at
`082bfcd`), with P1.13 (the X-ray sensor bridge, Nanopix Bridge) built and waiting for its pull
request.

This file gathers in one place what the project is, what has been built, what is still to do,
and the notes and open points collected along the way. The detail stays in the documents it
links to: [README.md](../README.md) (how to run everything), [SRS.md](SRS.md) (requirements),
[system-design.md](system-design.md) (design), [build-prompts.md](build-prompts.md) (the build
plan), [contracts.md](contracts.md) (module facades) and [decisions.md](decisions.md) (every
decision that changed the design).

---

## 1. The project

**What it is.** A system that replaces the paper forms (SPU/AQM M-09-Den-F1 to F18) used in the
clinics and labs of the Faculty of Dentistry at Syrian Private University. Today diagnosis,
referrals, student work cards, chair schedules and chair maintenance are on paper, and there is
no patient archive: a patient is treated for one tooth and the rest of the plan is lost. The
system keeps one complete record per patient, has every student step approved and graded by a
supervisor, and gives the faculty live figures and reports.

**Who uses it.**

| Interface | Users |
| --- | --- |
| Mobile app — Student | Diagnosis (F1), treatment steps with photos and X-rays, work cards, schedule |
| Mobile app — Supervisor | Approve and grade, refer, assign patients, attendance, seat students at chairs |
| Mobile app — Maintenance | Chair rounds and fault tickets |
| Web dashboard | Dean, super admin, management (read-only), reception, supervisors (own clinics) |
| Nanopix Bridge (clinic PC) | Not a user interface: a separate program on each clinic's PC that sends the X-ray sensor images to the phones of the students seated in that clinic and its supervisors (section 2) |

Seven roles: dean, super admin, management, reception, supervisor, student, technician. The dean
uses the dashboard only, has every right of the super admin, and is the only one who gives or
removes the dean role and live-board access.

**Graduation project.** Software Engineering, SPU, 2026/2027. Team: Hamza Almawla and Zeannab
Alhommsi. Supervised by Dr. Mouhib Alnoukari and Amer Khourshed.

**Timeline.**

| Phase | Dates | State |
| --- | --- | --- |
| Planning, requirements and design | 24 Oct – 20 Nov 2026 | Done |
| Dean sign-off | 21 Nov 2026 | Done |
| Development (backend, then mobile, then integration; two tracks), hardening | 21 Nov – 25 Dec 2026 | Backend and dashboard done; mobile not started |
| User acceptance testing | 26 Dec 2026 – 6 Jan 2027 | To do |
| Production deployment and training | 7 – 15 Jan 2027 | To do |
| Handover | 18 Jan 2027 | To do |

---

## 2. Architecture and technology

- **Backend:** Python 3.13, Django 5.2 LTS, Django REST Framework, PostgreSQL 18, Celery with
  Redis 8, S3-compatible storage (Garage). JWT login (simplejwt), OpenAPI by drf-spectacular,
  history by django-simple-history, Excel by openpyxl / django-import-export, push by Firebase
  Cloud Messaging (firebase-admin). Versions pinned exactly in `backend/pyproject.toml`, locked
  in `backend/uv.lock`.
- **Shape:** a modular monolith of 13 modules in `backend/apps/` — `core`, `accounts`, `setup`,
  `academics`, `patients`, `diagnosis`, `media`, `workcards`, `referrals`, `scheduling`,
  `maintenance`, `notifications`, `reports`. Each module uses ports and adapters inside
  (`domain/`, `application/`, `infrastructure/`, `api/`, `admin.py`, `models.py`,
  `container.py`). Modules talk only through each other's facades
  ([contracts.md](contracts.md)); `tests/test_import_rules.py` enforces it.
- **Web dashboard:** Django Unfold in the same project at `/dashboard/`, Arabic RTL by default.
- **Mobile app:** Flutter, one app with three role-based interfaces: an Android app, and the same
  code as a web app on the iPhone (iOS 16.4 or later, decisions.md, 29 December), MVVM, Riverpod, go_router, dio, drift for offline drafts and the upload queue.
- **X-ray sensor bridge (linked app):** Nanopix Bridge is a separate program, kept outside this
  repository, that runs on each clinic's PC with the clinic's number. It watches the folder the
  imaging software exports to (`C:\Nanopix_Exports`) and keeps that clinic's image waiting list
  on the clinic Wi-Fi (UDP discovery or mDNS, REST and a WebSocket). The backend never talks to
  it: the clinic record holds the bridge's number and pairing code (Facilities → Clinics →
  X-ray sensor), and `GET /api/v1/sensor-bridges/` gives them only to the students seated in
  the clinic now and to the clinic's supervisors (BR-16). The app finds the bridge by that
  number, pairs with the code, shows the list, and uploads the picked image to `POST /media/`
  as an X-ray through the upload queue, so media, diagnosis and workcards are unchanged
  (decisions.md, 7 Dec 2026).

  ```
  Nanopix ─export→ C:\Nanopix_Exports ─watch→ Nanopix Bridge (clinic PC, number "2")
                                                    │ clinic Wi-Fi: discovery, /api/handshake, /ws
    backend: GET /sensor-bridges/ → {number "2", code} ─→ app (seated student / supervisor)
                                                    │ picked image
                                           POST /media/ (kind xray) → diagnosis or step
  ```

- **Deployment:** Docker Compose; development compose file is done, production and staging are
  P3.1. CI with GitHub Actions (`backend-ci.yml`: ruff, `makemigrations --check`,
  `compilemessages`, schema build, pytest).
- **Language:** Arabic first, English second, everywhere (gettext on the backend, ARB files in
  the app). Time zone Asia/Damascus.

Main rules (from [CLAUDE.md](../CLAUDE.md)): every model inherits `core.BaseModel`, nothing is
hard-deleted (`is_active=False`), business rules live only in `domain/` and application services,
services return frozen-dataclass DTOs, errors are `DomainError(code, message)` turned into one
API error format, reads that depend on the user go through scope-filtered query services, and
clinics / departments / courses / steps are configuration data never named in code.

---

## 3. Release 1 scope

Release 1 is the base of the system and two clinics only: **Diagnosis** and **Endodontics**.

**In Release 1:** base (repository, Docker, `core`, `accounts`, CI); login and roles on the app
and dashboard; Diagnosis clinic (reception → queue → student diagnosis F1 → supervisor
approval); Endodontics clinic (referral → accept and assign → work card F3 → steps with photos
and X-rays → grading → case complete); chairs on mobile (distribution, schedule, clinic today,
attendance F7/F8; rounds, tickets, chairs in and out of service F6/F18); main dashboard screens
with home figures, F8 and chair status reports with Excel export, audit log; the dean's live
chair board; X-ray sensor images from Nanopix Bridge on the phones of the seated students and
the supervisors of the clinic (DB-25, ST-16, SV-16, BR-16, US-27; added 7 Dec 2026).

**Deferred to later releases:** labs (lab work cards and cases, ST-10, BR-10, US-05, US-06, F9);
other department clinics; case finder (SV-10), logbook (ST-13), student progress (SV-12); PDF
printouts (SYS-08) and full statistics; merge duplicate patients (DB-19); round reminders
(MT-09); stale referral alerts; app store release and production deployment.

---

## 4. What we did

### Before coding (24 Oct – 20 Nov 2026)

- SRS, System Design Document (Markdown, PDF, Word) and the project README.
- Architecture review: ports and adapters inside a modular monolith, a Reception role, a
  backend-first plan.
- Graduation report part 1 in English and Arabic (`docs/report/`, Markdown, PDF, Word).
- Release 1 build prompts with explicit tests for each prompt and a standard footer.

### Phase 0 — Base (all done)

| Prompt | What was built |
| --- | --- |
| P0.1 | Repository, Docker Compose (web, worker, beat, PostgreSQL 18, Redis 8, Garage), settings per environment, `/health/`, Makefile, ruff, pytest, CI, CLAUDE.md, decisions log |
| P0.2 | `core`: BaseModel with soft delete and created/updated by, audit log, simple-history, `DomainError` and one error format, API conventions, Swagger, shared ports (Clock, Notifier, FileStorage) with fakes, scope-aware query base |
| P0.3 | `accounts`: JWT login, roles and active role (`X-Active-Role`), lockout, password change, push tokens |
| P0.4 | Dashboard shell (Unfold, Arabic RTL), users, roles, audit log viewer |
| P0.5 | Skeletons and facades of the other modules, API outline (unbuilt endpoints answer 501), import rule test |

### Phase 1 — Backend and dashboard (all done)

| Prompt | What was built |
| --- | --- |
| P1.1 | `setup`: terms, departments, clinics, chairs with status history, sessions, lookup lists, system settings; `GET /lookups/` (ETag), `GET /clinics/`; `seed_defaults` |
| P1.2 | `academics`: courses and their clinics, case requirements, step templates, supervisors, grading schemes, enrollments, supervisor scope, eligible students (BR-05), Excel import of students and enrollments; `seed_academics` |
| P1.3 | `patients`: registration with file number `YYYY-NNNNNN` and duplicate checks, history, diagnosis queue, assignment, transfer |
| P1.4 | `diagnosis`: F1 draft with every section, submit, approve, return, versions after approval (SYS-05), medical alerts |
| P1.5 | `media`: photo and X-ray upload checked by content, metadata removed, private bucket, thumbnails by Celery, signed links (10 min), scope through owners' facades |
| P1.5b | Dean role and `grant_dean`; chair labels and floor plan; seating 1–3 students at a free chair; Celery job frees chairs at session end; **Live chair board** (refresh 10 s) with board access grants |
| P1.6 | `workcards`: work card per enrollment, cases from referrals, steps from templates, submit (order rule BR-06, required photo/X-ray), approve with grade, return, complete (BR-08), transfer keeping credit (BR-09), approvals queue |
| P1.7 | `referrals`: refer plan items of an approved diagnosis (BR-04 one open referral per item, also a DB constraint), accept, reject with reason, assign to an eligible student, in treatment, completed; **Referral board** |
| P1.8 | `scheduling`: fair chair distribution suggestion, save per date and session, move a student, bulk attendance, out-of-service effects; **Chair distribution** and **Attendance** pages |
| P1.9 | `maintenance`: rounds (one per clinic, kind and day, BR-11; "all OK" is one empty request), tickets (open → in progress → external → resolved), blocking faults take the chair out of service (BR-12), manual status with reason, chair history; status board, tickets, rounds screens |
| P1.10 | `notifications`: one row per recipient and event in the recipient's language, FCM push by Celery after commit (skipped without credentials), list with `unread_count`, mark read |
| P1.11 | `reports` and dashboard **Home** cards per role and scope; **Reports**: daily clinic F8, chair status F6/F18, referral statistics, Excel export; [dashboard checklist](dashboard-checklist.md) |
| P1.12 | `seed_demo` (`make seed-demo`; every role, 20 students, 30 patients, every state of every flow); end-to-end API test of the whole Release 1 flow; requirement traceability test; `docs/openapi.yaml` exported for the mobile track; coverage of `domain/` and `application/` 99% (target 70%, NFR-12) |

### P1.13 — X-ray sensor bridge (built, pull request to open)

| Prompt | What was built |
| --- | --- |
| P1.13 | Link to Nanopix Bridge: `Clinic.sensor_number` and `sensor_pairing_code` (both or neither, number unique when set; migration `setup/0003_clinic_sensor_bridge`) on **Facilities → Clinics → X-ray sensor**, with a sensor column in the list that never shows the code; setup facade `sensor_bridges`; `GET /sensor-bridges/` (student: the clinic they are seated in now; supervisor: their clinics; others: none; `Cache-Control: no-store`); SRS 1.3, design 1.4, contracts, OpenAPI and Arabic strings updated. Recovered from commit `2906a64` (branch `claude/nanopix-bridge-mobile-integration-d4fef0`) and brought up to date with `main` by task T-BYZYVAW08R03S; pull request to open |

### Tooling

- Trello board synced from GitHub (`.github/workflows/trello-sync.yml`): a task's card closes
  when its commit reaches `main`.
- `tools/build_docs.py` and `tools/export_pdf.ps1` rebuild the Word and PDF documents.

### Figures

- About 1,480 backend test functions (pytest, against PostgreSQL and Redis).
- 23 pull requests merged into `main` (#1 to #25).
- Every Release 1 Must requirement, business rule and user story is traced to a test
  (`backend/tests/test_release1_traceability.py`).

---

## 5. What is still to do

### Phase 2 — Mobile app (not started)

| Prompt | What | Track |
| --- | --- | --- |
| P2.1 | Flutter foundation: packages, MVVM layout, dio client with auth / role / language headers and token refresh, error-code mapping, theme (Arabic font, RTL), ARB files, drift tables, shared widgets, mobile CI | Both |
| P2.2 | Login, forced password change, lockout, role routing and guards, bottom navigation shells, profile, FCM token registration | Both |
| P2.3 | Shared services: cached lookups, upload queue (compress ≤ 2 MB, idempotency key, retry), notifications list and push routing | Both |
| P2.4 | Student — Diagnosis clinic: home, my patients, 8-step diagnosis wizard with dental chart and indices, offline draft | A |
| P2.5 | Student — Endodontics work cards, case screen, step submit with photos, my schedule | A |
| P2.6 | Supervisor — approvals: queue, diagnosis review, step review with grade input (2-tap approval), confirm case complete | B |
| P2.7 | Supervisor — diagnosis queue, referrals (create, inbox, accept / reject / assign), transfer | B |
| P2.8 | Chairs — clinic today grid, attendance, move student, chairs now (seat / free), fault report | B |
| P2.9 | Maintenance — clinics list, round screen ("All OK", under 1 minute for 20 chairs), tickets, chair detail | B |
| P2.10 | Sensor image list: bring the client part of the Nanopix Bridge Flutter package (`BridgeClient`, `WaitList`, discovery) into `mobile/` behind a `SensorRepository`; find the clinic's bridge by number, pair with the code (kept in secure storage), list newest first with previews, "Attach as X-ray" through the upload queue; list and cache cleared when the chair is freed | B |

The API the app needs is built and documented in [openapi.yaml](openapi.yaml); the mobile track
generates or updates its models from it.

### Phase 3 — Integration (not started)

- **P3.1 Staging deployment:** `docker-compose.prod.yml` with nginx (HTTPS, Let's Encrypt),
  gunicorn, worker, beat, db, redis, Garage, nightly encrypted backups (30 days); multi-stage
  non-root image; `deploy-staging.yml` on merge to `main`; `/privacy/` page; Sentry; uptime check;
  staging loaded with `seed_demo`; runbook in `deploy/README.md`. Checks: tests pass in the
  production image, HTTPS redirect, unsigned photo URLs refused, one backup restored (NFR-04).
- **P3.2 Release 1 acceptance:** `docs/acceptance-r1.md` with steps per user story; Flutter
  integration tests (login per role, diagnosis submit, step approve, morning round); one issue
  per failure; Arabic RTL check on every screen; 2-tap approval and 1-minute round targets; live
  board shows a seated chair within 15 s.

### After Release 1

Labs and the F9 report; more departments (added as data, no code change expected); case finder,
student progress, logbook; PDF printouts and full statistics; round reminders, stale referral
alerts; production deployment and store release.

---

## 6. Notes and open points

**Known gaps**

- **App home screens (ST-02, SV-02)** have no endpoint of their own; the app builds them from
  endpoints already tested. They are listed in `KNOWN_GAPS` of the traceability test and are
  checked when P2.4 / P2.6 build the screens.
- **Diagnosis draft on transfer** — fixed on 6 December 2026: a patient transfer (SV-09) now
  moves the diagnosis in progress (draft, submitted or returned) to the new student; an
  approved one stays with its writer (decisions.md, same date).
- **Dashboard logout** — fixed on 6 December 2026: logging out works for every dashboard role,
  from every page and gate, from a tab opened before the last login (no CSRF error) and from a
  typed or bookmarked `/dashboard/logout/` (asks to confirm instead of "405"); it returns to the
  login page and is audited like the API logout (decisions.md, same date).
- **Sensor bridge security** (accepted for Release 1): the bridge has no user accounts and
  serves plain HTTP on the clinic network, so anyone who has a clinic's pairing code can read
  that clinic's image list. The code stays on the server and in the app's secure storage; if it
  may have leaked, the super admin renews it on the PC and enters the new one. Later: the bridge
  checks the user's DentERP token instead of a shared code (decisions.md, 7 Dec 2026).
- **PDF export** of reports and forms stays deferred (SYS-08); reports export to Excel only.
- **Push notifications** are skipped while `FIREBASE_CREDENTIALS_FILE` is empty (development);
  notifications are still stored and listed. Staging and production need the Firebase service
  account file mounted into the `worker` container (never committed).

**Seed data still to confirm with the clinic** (loaded as editable defaults): number of chairs
per clinic (12 used for now), session times from F7, Endodontics case types and the 7 step
templates, the 0–100 grading scheme. SPU colours and identity files for the app theme are also
awaited (placeholders until then). For the sensor bridge: which clinics have a sensor PC,
the bridge number and pairing code of each, and that Nanopix exports JPEG or PNG to
`C:\Nanopix_Exports`.

**Working notes**

- One prompt = one Claude Code session = one branch = one pull request; Track A and Track B
  prompts run in parallel and touch different modules.
- Every pull request updates the README Status table and "Running everything".
- A facade change updates its Protocol, service, fake and contracts.md together
  (`tests/test_contracts.py` checks it).
- After any API change run `make openapi`; a test fails while `docs/openapi.yaml` differs from
  the code.
- Migrations are committed and never edited after merge. In development the database is
  disposable: on a migration error after pulling, `make clean` then `make up`.
- `seed_demo` runs only where `DEMO_DATA_ALLOWED` is on (development, tests, staging), is dated
  today, and is safe to run again. Demo password for every demo user: `Spu-Demo-2026`
  (development only).
- Before merging: review the diff, run it on staging (once P3.1 exists), check it in Arabic.

---

## 7. Quick start

```bash
make up          # build and start everything; http://localhost:8000/health/
make seed-demo   # defaults, courses, demo users and a clinic full of data
make test        # backend tests against PostgreSQL and Redis
```

Dashboard: http://localhost:8000/dashboard/ · API: http://localhost:8000/api/v1/ ·
Swagger: http://localhost:8000/api/v1/docs/. Full instructions in [README.md](../README.md).
