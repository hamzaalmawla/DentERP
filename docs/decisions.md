# Decisions

Every decision that changes the [System Design](system-design.md) or the [SRS](SRS.md), newest
last. Each entry gives the date, the decision and the reason.

## 2026-11-20 — Release 1 scope

**Decision.** Release 1 is limited to the Diagnosis and Endodontics clinics, the chairs system
(distribution, attendance, maintenance) on mobile, login and roles, and the main dashboard
screens. Labs and other departments are deferred. Clinics stay configuration data.

**Reason.** The development window (21 Nov – 25 Dec 2026) is too short to build and test every
clinic and lab well. Building two clinics end to end on a complete base proves the whole flow;
the other departments are then added as data, not code. The full scope is in
[build-prompts.md](build-prompts.md), section 1.

## 2026-11-20 — Development environment details (P0.1)

**Decision.**

1. Python dependencies are managed with [uv](https://docs.astral.sh/uv/): exact pins in
   `backend/pyproject.toml` and a committed `backend/uv.lock`. The Docker image and CI install
   from the lock file.
2. Garage is pinned to v2.5.0. A one-off `storage-init` service creates the node layout, the
   access key and the bucket through Garage's admin API on every `docker compose up`; it is safe
   to run again.
3. A `test` settings module is added next to dev, staging and prod (fast password hashing,
   in-memory file storage, Celery tasks run in-process).
4. Production sets HSTS `includeSubDomains` (it covers only subdomains of the system's own host)
   and does not request HSTS preload, which would bind the university's whole domain. The Django
   check `security.W021` is silenced for that reason.
5. `django.contrib.admin`, Unfold, simple-history and import-export are installed as libraries
   but added to `INSTALLED_APPS` only by the prompts that use them (P0.2, P0.4 and later). No
   migration that refers to the user model exists yet, so P0.3 can still set `AUTH_USER_MODEL`.
6. `sentry-sdk` is not added yet; it is added with the staging deployment.

**Reason.** Reproducible installs on both developers' machines and in CI; a storage service that
works with one command; settings that fail fast when a secret is missing.

## 2026-11-20 — Core module details (P0.2)

**Decision.**

1. Domain messages are marked with `_` from `apps.core.domain.i18n`, a no-op marker that
   `makemessages` collects, so `domain/` stays plain Python. The API exception handler
   translates the message into the request's language. Placeholders use `%(name)s` and are filled
   from the error's `details`.
2. The HTTP status of a `DomainError` is chosen by its subclass: `NotFoundError` 404,
   `AccessDeniedError` 403, `ConflictError` 409, any other `DomainError` 400. Django's `Http404`
   returns the same `not_found` message as `NotFoundError` and never names the model.
3. `AuditLog` inherits `BaseModel` like every table, and its rows are append-only: `save()` on an
   existing row raises and `delete()` raises as for every model.
4. `created_by`, `updated_by`, the history user and the audit user come from one place:
   `CurrentRequestMiddleware` keeps the request (the user is read at save time, so JWT logins that
   DRF authenticates inside the view are seen), and `acting_as(user_id)` sets the user for Celery
   tasks, commands and imports. `updated_by` is empty when the system made the last change.
5. The client IP comes from `REMOTE_ADDR`, or from `X-Forwarded-For` behind `DJANGO_NUM_PROXIES`
   proxies (0 in development, 1 for nginx in staging and production), the same rule DRF's
   throttles use.
6. `core.0001` and the test app's migration refer to `settings.AUTH_USER_MODEL` as a swappable
   dependency, so P0.3 can still set `AUTH_USER_MODEL` to the custom user. A developer database
   migrated before P0.3 must be recreated with `make clean` then `make migrate` (nothing is
   deployed yet).
7. Until P0.3 adds JWT, the API authenticates with the Django session only; Basic auth is off.
   The API renders JSON only. Every endpoint requires a logged-in user unless it says otherwise;
   the schema and docs at `/api/v1/schema/` and `/api/v1/docs/` are public (SYS-09).
8. Tests of core use `tests/testapp`, an app installed only by `config.settings.test`, with its
   own committed migration.
9. Ruff's `RUF012` (mutable class attributes) is turned off: Django's `Meta`, serializer and admin
   options are lists by design.

**Reason.** Keep the domain free of Django while every message is still translatable; give the
mobile app one stable error format; record the acting user the same way in the API, the dashboard
and background jobs; and test core the way real modules will use it.

## 2026-11-21 — Accounts module details (P0.3)

**Decision.**

1. `AUTH_USER_MODEL` is `accounts.User`. `User` inherits `core.BaseModel` (abstract, so no
   migration dependency on core), `AbstractBaseUser` and `PermissionsMixin`. `accounts.0001`
   depends only on `auth`; `core.0001` runs after it. A developer database migrated before
   P0.3 must be recreated with `make clean` then `make migrate`.
2. Usernames are stored in lower case and matched without case or surrounding spaces, because
   phone keyboards capitalise the first letter. A username is never reused, even after the
   user is deactivated.
3. The API authenticates with JWT bearer tokens only; session authentication is removed from
   the API (the dashboard keeps Django sessions, P0.4). A request without credentials now gets
   401 `not_authenticated` instead of 403. The public schema and docs ignore any token sent.
4. The `X-Active-Role` check and the first-login gate run in the DRF authentication class
   (`apps/accounts/api/authentication.py`), not in a Django middleware: the JWT user is only
   known once DRF authenticates the request inside the view. A view stays open during the
   gate by setting `password_change_allowed = True` (only `/me/` and `/me/password/`). Login,
   refresh and logout take no authentication, so they work during the gate too.
5. The active role is the `X-Active-Role` header, or the user's only role. A user with several
   roles and no header has no active role, and endpoints that check a role answer
   `active_role_required` (403). The permission classes check the active role, not any role the
   user holds, so each interface reaches only its own endpoints.
6. The permission classes (`IsStudent`, …, `HasAnyRole`) and `request_actor` live in
   `apps.accounts.api`, not in core as section 5 lists, because they read the roles that
   accounts owns and core may not import accounts. Other modules' `api/` import them.
7. Status codes: `invalid_credentials` and `token_invalid` are 400, not 401, so the app's
   "access token expired → refresh" handling never fires on a wrong password; `account_locked`,
   `no_role`, `role_not_held`, `active_role_required` and `password_change_required` are 403.
8. Lockout (SYS-01): the 5th failure in a row locks the account for 15 minutes and already
   answers `account_locked`. While locked, the right password is refused and attempts are not
   counted. When a lock runs out the count starts again. Unknown and deactivated users get
   `invalid_credentials` after the same hashing time as a real user. A user with no role cannot
   log in (`no_role`).
9. Changing the password revokes every token issued before (simplejwt `CHECK_REVOKE_TOKEN` for
   access tokens, the blacklist for refresh tokens) and returns a new pair. Resetting a
   password gives a new temporary password, unlocks the account and revokes every token.
10. `JWT_SIGNING_KEY` is a new secret, required in staging and production; in development it
    falls back to `DJANGO_SECRET_KEY`.
11. The rate limits are DRF throttles kept in the Redis cache. A root `conftest.py` empties the
    cache before each test so limits never carry over between tests.
12. User administration services refuse unless the actor is acting as `super_admin` and still
    holds it. The administrator cannot remove their own `super_admin` role. `createsuperuser`
    also gives the `super_admin` role.
13. A push token registered by another user moves to the user who registers it now (the phone
    changed hands).
14. `create_demo_users` runs only where `DEMO_USERS_ALLOWED` is on (development settings). Demo
    users are `demo_<role>` with the password `Spu-Demo-2026` unless `--password` is given.
15. Assigning a department to a user (DB-02) waits for the `Department` table of the setup
    module (P1.x); it is added to `CreateUser` and the user screens once that table exists.

**Reason.** Follow the security design (section 8) on every endpoint while keeping JWT
authentication inside DRF; give the app stable codes for each login state; keep core free of
accounts so the dependency between them runs one way.

## 2026-11-21 — Dashboard shell and users (P0.4)

**Decision.**

1. **Where the shell lives.** The dashboard shell is `apps/accounts/dashboard/`, a driving
   adapter next to `api/`, because who sees what depends on the roles accounts owns (as with
   the API permission classes, P0.3 #6). The base of every screen,
   `apps.core.dashboard.DashboardModelAdmin`, is in core so core's own screen (the audit log)
   needs no import of accounts: it asks the site for the role check (`admin_site.allows`).
   The dashboard site is Django's default admin site through
   `config.apps.DashboardAdminConfig`, so modules register with `@admin.register`. Unfold is
   installed as `unfold.apps.BasicAppConfig`, because its default config replaces
   `admin.site` with its own site.
2. **One login check.** `VerifyCredentials` holds the lockout, the audit entries and the
   `no_role` refusal; `Login` (API, constructor unchanged) and `DashboardBackend` (the only
   entry in `AUTHENTICATION_BACKENDS`; `ModelBackend` is gone) both use it. With
   `for_dashboard` it also refuses users who hold no dashboard role (`dashboard_not_allowed`,
   audited as `login_failed`; it is not counted as a failed attempt, the password was right).
   `Login` now checks the credentials and issues the tokens in two transactions. Roles, not
   `is_staff` or `is_superuser`, open the dashboard (the user model has no `is_staff`).
3. **Active role on the dashboard.** Kept in the session. A user with one dashboard role acts
   in it; a user with several chooses one at `/dashboard/role/` and can switch from the account
   menu (US-04). A student or technician role does not count. Roles are read again on every
   request, so a removed role or a deactivated user takes effect at once.
4. **Gates.** Before any other page: first the temporary password (through the
   `ChangePassword` service, so it is audited and revokes the app's tokens), then the role
   choice. While a gate is closed the sidebar shows only the page that opens it.
5. **Role map.** `navigation.ROLE_GROUPS` is the single role → groups map of section 11
   (super admin: every group). Modules add screens with `register_screen(group, ...)`, which
   may narrow a screen to some roles of its group but never widen it. The same map decides the
   sidebar and the permission check of every admin view, so a hidden screen also answers 403
   by URL. A model on no screen opens for nobody. Empty groups are hidden. A role without the
   Home group (reception) lands on its first screen.
6. **Screens.** The site accepts only `DashboardModelAdmin` subclasses (a module screen that is
   not one is an error; library screens such as auth groups, Celery beat and the token
   blacklist are not mounted) and adds `ReadOnlyForManagement` to any screen that leaves it
   out. Read-only for management follows the role the user is acting in. Nothing has a delete
   permission. Django's own admin log (`LogEntry`) is not written and Unfold's history button
   is hidden: `AuditLog`, written by the services, is the one record (DB-17).
7. **User screens.** Every change calls a service: `CreateUser`, `UpdateUser` (new: names,
   phone and university ID, for "edit" in DB-02), `AssignRoles`, `ResetPassword`,
   `UnlockAccount` and `DeactivateUser` (new: revokes every token; the administrator cannot
   deactivate themselves). The forms call the services in `clean()` so each service error
   shows on its field; a change of details and roles runs in one unit of work. Deactivated
   users stay in the list (filter "active") and are read-only. The temporary password is shown
   once, in the response itself (never in a message cookie), on a page that is not cached.
   Reset, unlock and deactivate ask for confirmation first (Unfold's detail actions are GET
   links; the action runs only on POST). The Roles screen is read-only, with the number of
   users per role. Department on users still waits for the setup module (P0.3 #15).
8. **Sessions.** Idle timeout of 2 hours: `SESSION_COOKIE_AGE = 7200` with
   `SESSION_SAVE_EVERY_REQUEST`. Only the dashboard uses sessions. `LOGIN_REDIRECT_URL` is the
   dashboard home, because Unfold's login page sends no `next` when there is none.
9. **Language.** On `/dashboard/` the language is Arabic until the user picks another with
   the language switch (`DashboardLanguageMiddleware` ignores the browser's
   `Accept-Language`); the API still follows `Accept-Language`. The switch posts to
   `/i18n/setlang/`. Unfold ships no translations, so its texts that the dashboard shows are
   listed in `apps/accounts/dashboard/unfold_messages.py` and translated in `locale/ar`.
10. **Theme.** `SPU_BRAND` in `config/settings/base.py` is the one place for the name, the logo
    (`static/dashboard/spu-logo.svg`, also the favicon) and the primary colour scale. All are
    placeholders until the university's identity files arrive.
11. **Audit log viewer.** Filters by user (autocomplete), record type, action and a date range.
    Unfold's date range filter compares a date-time column with midnight and so leaves out the
    "to" day; the viewer uses its own `DayRangeFilter` (both days included, clinic time zone).

**Right-to-left check.** Checked in Chromium (Playwright) in Arabic and English at
1366×860, and in Arabic at 390×800: login page and its errors, sidebar (groups, active item,
account menu), header and breadcrumbs, search, the filters panel (users and audit log, with
dropdowns, autocomplete and date range), the list table and its status labels, the
bulk-actions bar, the add and change forms (text fields, role checkboxes, read-only fields,
field errors, the sticky save bar), the detail action buttons, the confirmation page, the
temporary password page, the password change page and the role choice page.

- Already right in Unfold 0.110.1: `dir="rtl"` from the active language, sidebar on the right,
  mirrored breadcrumb chevrons, filters panel opening from the left, right-aligned tables and
  forms, the actions bar.
- Fixed: Unfold texts shown in English (translated, item 9); the error summary read "no errors
  to correct" in Arabic because Unfold counts `errors.items`, which is 0 for the admin's error
  list (template `templates/unfold/helpers/messages/errornote.html`); the login button's arrow
  pointed right; left-to-right values (usernames, passwords) lined up on the left in Arabic
  pages; Arabic font fallback. The CSS fixes are in `static/dashboard/dashboard.css`.
- Left as is: the date picker's time-zone warning icon (Django shows it when the browser's
  time zone differs from the server's); wide tables scroll sideways on a phone.

**Reason.** Apply the API's login rules and the role checks of section 8 to the dashboard
without a second copy of them; let each later module add its screens in one line while the
server, not the menu, enforces the roles; keep every change behind a service so the app and
the dashboard can never apply different rules; and have the dashboard work in Arabic, right to
left, from the first screen.

## 2026-11-22 — Module skeletons and contracts (P0.5)

**Decision.**

1. **Facades.** Each module's public functions are a `typing.Protocol` (`<Module>Facade`) in
   `application/facade.py`, implemented by `<Module>FacadeService` (raising
   `NotImplementedError` until the module is built) and faked by `InMemory<Module>Facade` in
   `testing/fakes.py`. The three must have the same signatures (`tests/test_contracts.py`).
   The agreement between the tracks is [contracts.md](contracts.md).
2. **Cross-module imports.** Only another module's `application/facade.py` and
   `application/dtos.py`; another module's `container` only from `container.py` (to build the
   port); `apps.accounts.api` from `api/`; `apps.accounts.dashboard.navigation` from
   `admin.py`; `apps.core` from anywhere, and core imports no other module. A facade file
   imports only its own DTOs and core, so facades can depend on each other at run time without
   import cycles. `tests/test_import_rules.py` enforces this for the whole project (tests and
   migrations are not checked).
3. **Enums in DTOs.** Status and type enums (`ClinicType`, `ChairStatus`, `PlanItemStatus`, …)
   live in each module's `domain/values.py` and are re-exported by its `dtos.py`, the only
   place other modules read them from.
4. **`current_term` is on the setup facade**, not academics as the P0.5 prompt listed: setup
   owns the `Term` table (section 5). `patient_alerts` is not a patients function:
   `GET /patients/{id}/` reads `DiagnosisFacade.medical_alerts`, which owns the answers.
5. **Notifications.** Services keep sending through core's `Notifier` port (fake:
   `FakeNotifier`). `NotificationsFacade` extends `Notifier` with `unread_count`; P1.10 makes
   its container's facade the real adapter that other containers pass as `Notifier`.
6. **Facade additions beyond the prompt** (needed by later prompts): scope checks
   (`can_read_patient`, `can_read_diagnosis`, `can_read_case`, `can_read_ticket`) for media
   (P1.5); counts for the home figures (P1.11); `mark_in_treatment` and `complete_referral`
   for the case flow (P1.6, P1.7); `reports.home_figures` for the dashboard home.
7. **API outline.** The Release 1 endpoints of section 7 are routed now with
   `apps.core.api.placeholders.planned_view`: the role check is the real one (roles from
   section 7, permission classes from `apps.accounts.api.permissions`, which now also exports
   `AnyRole` and `RoleCode`), then 501 `not_implemented` with `details.planned_in`. Deferred
   endpoints (`POST /cases/`, `/logbook/`, `/case-finder/`) are not routed. Changes to
   section 7: `GET /diagnoses/{id}/` also allows supervisors (they review the diagnosis);
   `GET /clinics/` is served by setup for every role, including `?with=chair_status`, because
   chair status is setup data; `GET /chairs/{id}/history/` (P1.9) is added.
8. **No models, no migrations.** Every new module has an empty `models.py` and an empty
   `migrations/` package, so each track creates its own first migration. No dashboard screen
   is registered yet; contracts.md names the sidebar group of each module's screens.

**Reason.** Let Track A and Track B build their modules in parallel against fixed, tested
contracts, with fakes that behave like the real modules, and keep the module boundaries
checked by a test rather than by review alone.

## 2026-11-26 — Setup module (P1.1)

**Decision.**

1. **One pair of services for every configuration record.** The rules of each setup table
   (its values and how each is checked, unique values, references to other records) are
   written once in `apps/setup/domain/records.py`. `SaveRecord` (create or change) and
   `SetRecordActive` (deactivate or activate) apply them to every table, instead of a
   create, change and deactivate service per table (about 40 classes doing the same thing).
   Use cases with their own behaviour have their own service: `AddChairs`, `SetChairStatus`,
   `Reorder`, `UpdateSettings`, `SeedDefaults`. Every save is audited with its diff.
2. **Unique values span deactivated records**, so a deactivated record can always be activated
   again: clinic number, chair number per clinic, tooth code letter (design section 6), and,
   added here, an index definition per index, tooth and surface. The database also enforces
   one current term (partial unique index), a term ending after it starts, a session ending
   after it starts and belonging to a clinic or a clinic type (not both), and an index score
   range. Making a term current makes the previous one not current; the current term cannot
   be deactivated (`term_is_current`).
3. **Lists have an `order`.** `CaseType`, `TreatmentType` and `FaultCategory` get an `order`
   like the other lists, so every list in the Lists group is sorted by dragging its rows
   (design section 11). Case types are in the Lists group. Terms are in the Facilities group,
   as contracts.md and the P1.1 prompt say (design section 11 put them under Academic setup).
4. **Chairs.** Status changes are kept in `ChairStatusChange` (from, to, reason, by, time),
   written only by `SetChairStatus`, which needs a reason and does nothing when the status
   does not change. Setup does not check who may change a status: the dashboard allows the
   super admin, and maintenance (P1.9) the technician and the system. A chair never moves to
   another clinic. A deactivated chair is left out of `list_chairs` altogether (not only
   with `in_service_only`), and its history stays. `AddChairs` numbers new chairs after the
   clinic's highest chair, deactivated ones included; the clinic form has "Chairs to add".
5. **Lookups.** `GET /lookups/` returns, in the request language and active rows only:
   departments, case types, treatment types, tooth codes, medical history items, soft tissue
   sites, index definitions, checklist items, fault categories, sessions, and the settings the
   app needs (photo size limit, round times). The version is stored as the system setting
   `lookups_version` and goes up by one on any change to those lists or settings. The ETag is
   `"lookups-<version>-<language>"`; `If-None-Match` gets 304 without reading the lists;
   `Cache-Control: private, no-cache` and `Vary: Accept-Language`. `GET /clinics/` is not
   paginated (a handful of rows); `?with=chair_status` adds each clinic's active chairs with
   their status and the counts in and out of service.
6. **System settings** are key/value rows (design section 6) whose keys, types and checks are
   listed in `apps/setup/domain/settings.py`: university and faculty names (AR and EN), default
   language, largest photo (MB), push notifications on or off, and the morning and afternoon
   round times. The dashboard shows them as one page. The logo stays in `SPU_BRAND` (static
   files) in Release 1.
7. **Facade.** `get_department` and `list_departments` are added to `SetupFacade` (for the
   department of a user), and `DepartmentDTO` gets `head_id`. The fake now orders clinics by
   number the way the database does (2 before 10). `SetupFacadeService` takes its ports in
   its constructor; `tests/modules.py` builds each facade with its container and lists the
   built modules (`BUILT_MODULES`), whose facades no longer answer `NotImplementedError`.
8. **Dashboard.** A screen gets the acting user from `DashboardModelAdmin.actor(request)`,
   which asks the site (as `allows` does, P0.4 #1), so `admin.py` still imports only
   `navigation` from accounts. `apps.core.dashboard.DashboardTabularInline` is the base of
   every inline: it opens for the roles of its screen and never deletes. A setup form calls
   the service in `clean()`; when the page is shown again with any error (the form or an
   inline), the view's transaction is rolled back, so nothing a service saved stays. Django's
   admin log is not written (P0.4 #6).
9. **Department on users (DB-02, P0.3 #15).** `User.department` refers to `"setup.Department"`
   by name. `CreateUser` and `UpdateUser` check it with `SetupFacade.get_department`
   (`department_not_found`); a user keeps a department that was deactivated later, but a new
   choice must be active. The user screens offer the active departments (through the
   `ListDepartments` query) and filter the list by department.
10. **Default data.** `seed_defaults` reads `apps/setup/seed/defaults.json` (data, not code) and
    saves through the same rules as the dashboard. It recognises a record it would create by
    its key values (`SEED_KEYS`: name in English, number, letter, …), active or deactivated,
    so running it again creates nothing and a deactivated default stays deactivated; a record
    renamed in English in the dashboard would be created again. Settings already set keep
    their value; a term is made current only when none is. No migration loads data, so tests
    start empty.
11. **To confirm with the clinic** (placeholders in the seed file, editable in the
    dashboard): the meanings and colours of the tooth codes D M F N R E C I U P; the 19
    medical history items (15 conditions plus smoking, pregnancy, medications, past surgeries)
    and which are alerts; the 8 soft tissue sites; the 6 fault categories and which block the
    chair; clinic numbers 1 (diagnosis) and 2 (Endodontics) with 12 chairs each; the 5 session
    times (08:00 to 15:30, for each clinic type); the current term's name and dates.
12. `make makemessages` leaves out `*/tests/*`, so test texts are not collected for
    translation.

**Reason.** Keep the setup rules in one place that the dashboard, the seed and later callers
all go through; let the super admin change every list without a code change (NFR-13) and
never lose a record's history (SYS-10); give the app one cached call for every list; and add
the department of a user without breaking the module boundary.

## 2026-12-02 — Academics module (P1.2)

**Decision.**

1. **One pair of services for every academic record**, as in setup (P1.1 #1). The rules of
   each table (course, course clinic, case requirement, grading scheme, step template,
   enrollment, supervisor scope) are written once in `apps/academics/domain/records.py`;
   `SaveRecord` and `SetRecordActive` apply them for the dashboard, the Excel import and the
   seed. Unique values span deactivated rows (course code per term, clinic per course, case
   type per course, student per course and term, supervisor per course and clinic). A step
   number is used once per case type counting the course-wide steps, because a case gets
   both in one numbered list and workcards keeps one step per number. Values that never
   change after a record is created: a course's term, a row's course, an enrollment's
   student, course and term (an enrollment is ended by deactivating it), a scope's
   supervisor. A grading scheme gets an Arabic and English name, so the dashboard can offer
   it by name.
2. **Records of other modules are checked through their facades**: terms, departments,
   clinics and case types through `SetupFacade`; students and supervisors through the new
   `AccountsFacade`. The academic tables refer to setup and accounts tables by name
   (`"setup.Term"`, as `User.department` does, P1.1 #9); the repositories never join into
   those tables. `SetupFacade` gets `list_terms()` and `list_case_types(kind=None)` for the
   course forms, the enrollment import and the seed.
3. **AccountsFacade** (new, accounts was phase 0 and had none): `get_user`, `has_role`,
   `users_with_role`, `find_by_university_id` and `import_students`. accounts is added to the
   contract tests (`FACADE_MODULES` in `tests/modules.py`) and to contracts.md.
4. **Student import (US-03).** Accounts owns users, so academics reads the sheet and hands the
   rows to `AccountsFacade.import_students` (service `ImportStudents` in accounts). The
   student's **username is their university ID**, which is what they log in with. A new
   student gets a temporary password, shown once on the import report (never stored in clear,
   the page is never cached) and must change it at the first login. A university ID already
   there updates that student (a value left empty in the file keeps the stored one); one that
   belongs to a user who is not a student, or to a deactivated user, is refused. `User` gets a
   `study_year` (1 to 6, from the import). Password hashing is the slow part (PBKDF2, about
   0.5 s each): `PasswordHasher.hash_many` hashes the new students' passwords in threads
   (OpenSSL releases the GIL), so 200 new students take about 20 s instead of about 110 s.
5. **Excel import without django-import-export.** Its resources save models directly, which
   would bypass the services. An openpyxl adapter (`infrastructure/excel.py`) reads the first
   sheet by its header (Arabic, English or the column name) and writes the templates; the
   services check each row in its own transaction and report rejected rows with the reason.
   An empty term in the enrollment sheet means the current term; a student already enrolled is
   left as is, so the same file imports twice without duplicates.
6. **Lazy dependencies between containers.** `apps.core.container.lazy(factory)` returns a
   proxy that builds the port on first use. The academics container passes
   `lazy(workcards.facade)` and `lazy(setup.facade)`; later prompts use it for referrals ↔
   workcards and patients ↔ diagnosis.
7. **No work card on enrollment yet.** workcards is built in P1.6, which adds the
   `create_work_card` call on enrollment and creates the cards of students enrolled before
   it. Until then `eligible_students` needs the workcards facade for progress, so it answers
   only once P1.6 is merged (its callers, referrals P1.7, come after).
8. **Default data.** Setup cannot import academics, so `seed_defaults` is unchanged and a
   second command, `seed_academics`, loads `apps/academics/seed/defaults.json`; `make seed`
   runs both in order. The file names setup records by their keys (department and case type by
   English name, clinic by number) and the course goes in the current term; they are found
   through `SetupFacade`. It recognises its records by `SEED_KEYS` (active or deactivated), so
   it is safe to run twice. It loads the 0–100 grading scheme, the Endodontics course (clinical,
   clinic 2, 1 student per chair, steps in order) with its 4 case requirements and 7 step
   templates, and a Diagnosis course (clinical, clinic 1, no requirements, no steps) so
   diagnosis assignment (BR-05) and chair distribution work there.
9. **Dashboard.** Academic setup group, super admin only: Courses (inlines: clinics, case
   requirements, step templates, supervisors; shown once the course is saved), Grading
   schemes, Enrollments (added one by one or imported; never changed, only deactivated),
   Supervisors (scopes by course, clinic or both), Import students (both sheets and their
   templates). Every form calls the services in `clean()`; an inline row has an "active"
   switch that calls `SetRecordActive`. Terms stay in the Facilities group (P1.1 #3).
10. **To confirm with the clinic** (placeholders in the seed file, editable in the
    dashboard): the course codes `DIAG` and `ENDO` and the course names; the required counts
    of the Endodontics case types (2 anterior, 2 premolar, 1 molar, 1 retreatment); the
    Arabic names of the 7 steps; the range of study years (1 to 6).

**Reason.** Keep the academic rules in one place for the dashboard, the import and the seed;
reach users and setup data only through facades so the module boundary holds; let the import
of a whole year of students run in under a minute; and let modules that need each other be
built without import or construction loops.

## 2026-12-02 — Patients module (P1.3)

**Decision.**

1. **File numbers** are `YYYY-NNNNNN` (2026-000123), the year of the registration day in the
   clinic's time zone. A counter row per year (`FileNumberCounter`) is locked with
   `select_for_update` inside the registering transaction, so numbers have no gaps and no
   duplicates, also when two people register at once (tested with two threads against
   PostgreSQL). A registration refused by a rule takes no number.
2. **Duplicates (DB-08).** A national ID is unique when set (partial unique index, deactivated
   patients included); a match blocks saving with `duplicate_national_id` (409) and names the
   file. The same name and phone gives `possible_duplicate` (409) with the matching file
   numbers; the user confirms (`confirm_duplicate`) to save anyway. Matching uses a normalized
   copy of the name (أ إ آ ٱ → ا, ى → ي, ة → ه, no diacritics or tatweel, lower case, single
   spaces) and of the phone (digits only, Arabic-Indic digits converted), kept in the table. An
   edit warns only when it changes the name or the phone.
3. **Search (DB-10)** matches part of a file number, name or phone (trigram GIN indexes, the
   `pg_trgm` extension added by `patients.0001`) or the whole national ID. Measured on 20,000
   patients: well under 2 seconds (tested).
4. **Who does what.** Reception and the super admin register patients, edit details and send
   them to a diagnosis queue. Only a supervisor assigns from the queue and transfers (the
   app's endpoints are supervisor-only; the super admin has no override). A supervisor
   "works in" a clinic that is in their scope or where a course of their scope runs. Assigning
   needs the student enrolled this term in a course run in that clinic (`courses_in_clinic` +
   `enrollments_of_student`; `eligible_students` needs workcards and waits for P1.6). An entry
   outside the supervisor's clinics is 404, as for any row outside scope.
5. **Patient scope** (design section 8): reception, management and the super admin see every
   patient; a student the patients with an active assignment to them; a supervisor the patients
   sent to their clinics' queues and the patients assigned to students enrolled this term in
   their courses or in courses run in their clinics. The scope is resolved once per call into a
   `PatientScope` value that the ORM and the fakes filter by in the same way.
6. **The queue.** Only clinics of type `diagnosis` take patients (`not_a_diagnosis_clinic`).
   One waiting entry per patient (`already_waiting`, and a partial unique index); a patient
   already assigned can be sent again. Assigning sets the entry to `assigned` and gives the
   student a diagnosis assignment. The entry becomes `done` with the diagnosis (P1.4).
7. **Transfer (SV-09, service and endpoint).** The patient must be in the supervisor's scope,
   the new student a student in the supervisor's scope this term and not the old one, and a
   reason is required. `from_student_id` is needed only when several students have the patient.
   Each of the old student's active assignments ends and the new student gets the same one
   (purpose and case); `WorkcardsFacade.transfer_open_cases` moves the open cases; the transfer
   row keeps the reason, who and when, and the moved case ids.
8. **Not built yet → 501.** Core's exception handler turns `NotImplementedError` into 501
   `not_implemented` in the standard format (never 500) and rolls the transaction back. Until
   P1.4 and P1.6, `GET /patients/{id}/` (medical alerts) and `POST /patients/{id}/transfer/`
   (open cases) answer 501; their tests run against the fakes. The patient list carries no
   alerts yet; P1.4 can add them for "alerts first" (ST-03).
9. **Dashboard.** Patients group: Patients (register, search, details with their change history
   from simple-history, "Send to diagnosis clinic" as a button on the patient's page) and
   Diagnosis queue (today's entries by default, with status and student; read-only). The forms
   call the services in `clean()`. The design gives supervisors no Patients group (section 11),
   so their read-only Patients and Diagnosis queue screens are registered under **Clinical**,
   narrowed to the supervisor role; the role map is unchanged. Clinic and student names come
   through the setup and accounts facades.
10. **History (DB-11)** is kept for `Patient` only (the normalized copies are left out of it);
    assignments, queue entries and transfers are audited instead.

**Reason.** Give reception one registration that cannot create duplicate file numbers or
silently duplicate a person, let supervisors and students reach exactly the patients the design
gives them, and ship the patients endpoints now while their calls into modules built later
answer a clear 501 instead of an error.

## 2026-12-03 — Diagnosis module (P1.4)

**Decision.**

1. **Versions (SYS-05, BR-02).** `version` counts a patient's diagnoses (1, 2, …; unique per
   patient) and `previous` links each to the one before it. An approved diagnosis is never
   changed (`diagnosis_locked`, 409). `POST /diagnoses/` starts the next one: by default only
   the medical history of the last approved diagnosis is copied forward (to be checked), for
   active questions; with `"revise": true` it is a change of the approved diagnosis and every
   section is copied. The old version stays approved. Approving a new version cancels the
   planned items of the one before it (its copied plan replaces them); a copied item whose
   original was referred or done meanwhile is cancelled too, so no treatment is referred twice.
   Only planned items are copied; referred and done ones stay with their version.
2. **One in progress per patient** (draft, submitted or returned): checked by the service
   (`diagnosis_in_progress`, 409) and by a partial unique index.
3. **The clinic** of a diagnosis is the clinic of the patient's assigned queue entry
   (`PatientsFacade.diagnosis_queue_entry`); with no entry (a later diagnosis or a revision), the
   clinic of the patient's last diagnosis; else `not_in_diagnosis_queue`. Approval marks the
   patient's assigned queue entries done (`PatientsFacade.complete_queue_entries`, P1.3 #6).
4. **Who.** Creating and submitting need an active diagnosis assignment of the student
   (creating: 404 otherwise; submitting: `patient_not_assigned`). The supervisor a diagnosis is
   submitted to, and the one who approves or returns it, works in its clinic: one rule,
   `AcademicsFacade.supervisor_clinic_ids` (the scope's clinics and the clinics where the scope's
   courses run), which patients now uses too (P1.3 #4). Any supervisor of the clinic may review
   it, not only the chosen one; `supervisor` then holds the one who approved. Never on their own
   work (`own_work`, BR-07), also for returning. Outside the clinic is 404.
5. **Required to submit** (`sections_missing`, with the section names): the chief complaint, an
   answer to every active medical history question, every active soft tissue site examined, the
   diagnosis and at least one plan item. The dental chart, the indices and the X-ray findings may
   be empty. Plan items are `planned` from the draft on; referrals read only approved ones
   (BR-04), so approval needs no change to them.
6. **Values.** FDI permanent (11–48) and primary (51–85) teeth, also a database check on tooth
   findings; several codes per tooth, each pair once; an index score within its definition's
   range; yes / no answers (details kept for "yes/no + details"), free text for text questions.
   The lists are read through four new `SetupFacade` functions (`list_tooth_codes`,
   `list_medical_history_items`, `list_soft_tissue_sites`, `list_index_definitions`).
7. **PATCH semantics.** Every key of the nested body is optional; a section sent replaces the
   saved one. Section rows are never deleted: rows left out are deactivated and activated again
   when they come back. A plan item sent with its `id` is kept and changed; without one it is
   new.
8. **Medical alerts (US-12).** A positive answer ("yes", or any text for a text question) to an
   alert question in the patient's newest diagnosis (in progress or approved). `medical_alerts_of`
   reads them for many patients in two queries; the patient list now carries each row's alerts
   (ST-03) and `GET /patients/{id}/` no longer answers 501. Reception never gets them.
9. **X-rays** are linked by media id: newly added ids are attached through
   `MediaFacade.attach`, and the ids are kept on the diagnosis so reading it never calls media.
   Until P1.5 a draft that adds images answers 501; a draft without images works. A revision
   copies the ids without attaching them again (P1.5 decides how a file is shared by versions).
10. **Notifications.** Submit notifies the chosen supervisor, approve and return the student,
    after the commit, through core's `Notifier` (the notifications facade). Until P1.10,
    `NotificationsFacadeService.notify` only logs; `unread_count` still raises
    `NotImplementedError` (`tests/modules.py`: `BUILT_FUNCTIONS`).
11. **Dashboard.** Clinical → Diagnoses (supervisors in their clinics, management and the super
    admin, read-only, every section) and Approvals → Diagnoses to approve (supervisors; a proxy
    model of the submitted ones) with Approve and Return (comment required), calling the same
    services as the API.
12. **History.** simple-history on every diagnosis table; submit, approve and return are also in
    the audit log, and a draft save audits the names of the sections it changed.
13. **Known gap.** A transfer (SV-09) moves the patient's assignment but not a draft in
    progress: its owner stays the old student, and the new one is blocked by BR-02 until it is
    handled. To settle with the transfer of open cases in P1.6.

**Reason.** Keep approved diagnoses unchanged and their history whole (SYS-05, BR-13), keep the
"supervisor of this clinic" rule in one place for patients and diagnosis, and ship the diagnosis
flow now while its calls into media and notifications stay safe until those modules are built.

## 2026-12-03 — Media module (P1.5)

**Decision.**

1. **Owner as kind + id.** `MediaFile` keeps the record it belongs to as `owner_kind`
   (diagnosis, case, step, ticket) and `owner_id`, not one foreign key per table (design
   section 6 lists four): those tables belong to other modules, two not built yet, and media
   never reads into them. A check constraint keeps the two together; `patient` is a foreign key.
2. **Upload, then attach.** `POST /media/` stores a file attached to nothing; the owner's module
   attaches it (diagnosis on save, workcards on step submit, maintenance on tickets). Until then
   only the uploader reads it. `MediaFacade.attach` gained `by_user_id`: a file not attached yet
   must be that user's upload (else 404), so a student cannot link someone else's photo to their
   record and read it that way. Files and record must have the same patient
   (`media_wrong_patient`).
3. **Versions share files (P1.4 #9).** A file is attached once, to the first diagnosis that uses
   it; later versions keep its id in `xray_media_ids`. Attaching it to another diagnosis changes
   nothing (no `media_already_attached` between diagnoses); any other second owner is 409.
4. **Idempotency-Key** is unique per uploader (`uploaded_by`, `idempotency_key`), not globally as
   the design table says, so one user's key can never return another user's file. A retry
   returns the same file (200) and stores nothing; the row is inserted before the file is
   written, so two retries at once store one file. A reused key with another kind or patient is
   `idempotency_key_reused` (409). Without the header the server makes a random key.
5. **Checks.** JPEG or PNG recognised by Pillow from the content (name and declared type are
   ignored), at most `photo_max_mb` (SystemSetting, 2 MB by default), at most 60 megapixels.
   The image is turned upright (EXIF orientation) and re-encoded with no EXIF, XMP, comments or
   PNG text (location, device); only the colour profile is kept. JPEG is saved at quality 95.
6. **Storage.** Random names (`media/<32 hex>.jpg`, `media/thumbnails/<32 hex>.jpg`): no patient
   name, file number or id in the key. Private bucket; links signed for 10 minutes. Core's
   `FileStorage` has an S3 adapter (`S3FileStorage`, django-storages + boto3) that writes through
   `S3_ENDPOINT_URL` and signs for the new `S3_PUBLIC_ENDPOINT_URL` (the P0.1 open point: a
   phone or browser cannot reach `http://storage:3900`). Signing needs no network call.
7. **Read scope.** The patient (`can_read_patient`) and the owner (`can_read_diagnosis`,
   `can_read_case`, `can_read_step`, `can_read_ticket`); technicians see ticket photos only;
   other roles none; outside scope is 404. `WorkcardsFacade.can_read_step` was added (raises
   until P1.6) because a step photo's owner id is a step, not a case. Case, step and ticket
   files answer 501 until P1.6 / P1.9.
8. **Thumbnails** (longest side 320 px, JPEG) are made by the Celery task `media.make_thumbnail`
   after the commit; storage errors retry with back-off; running it twice makes one. 16-bit
   X-rays get an 8-bit thumbnail.
9. **Tests.** The S3 adapter is tested in CI with moto's in-process S3 (`moto[s3]` added as a
   dev dependency); `test_against_garage` runs against the Compose Garage container only with
   `GARAGE_INTEGRATION=1`. `make test` now sets `config.settings.test` (deploy/.env sets the dev
   settings, which pytest-django would otherwise use).

**Reason.** Keep patient photos private and free of location data (design section 8), let the
app retry uploads on a weak network without duplicates (ST-11), let each owning module decide
who reads its photos, and make signed links work outside Docker.

## 2026-12-03 — Live chair board and the dean role (P1.5b)

**Decision.** The dean asked to see, in real time, which chairs of each clinic are free, busy
or broken, on a visual floor plan with named chairs. This adds:

1. **Dean role.** A seventh role, `dean`, on the dashboard only. The dean is above the super
   admin: every right of the super admin, plus the live chair board and the right to give
   other admins access to it. Code checks "super admin rights" through one set,
   `ADMIN_ROLES = {super_admin, dean}`, never by comparing with `super_admin` alone. The super
   admin can neither give nor remove the dean role (`dean_role_reserved`); a dean can. The first
   dean is made on the server with `python manage.py grant_dean <username>`.
2. **Who sees the board.** The dean always. Other users only when a dean grants them access
   (`ChairBoardAccess`: user, granted by, when; revoked by deactivating the row). Only users who
   hold the super admin or management role can be granted (`not_an_admin`). Grants and revokes
   are audited. The access belongs to the user, in any of those roles. Supervisors do not see
   the board; they have the chair table in the app (item 5).
3. **Chair states**, worked out on the server, in this order (the first match wins):
   **out of service** (chair status, with the reason and since when) → **busy** (an open
   occupancy) → **reserved** (planned in the distribution for the current session, P1.8) →
   **available**. With no session running now, the clinic shows as **closed**, and its
   out-of-service chairs still show. Each state has a colour, an icon and a word.
4. **Busy comes from the supervisor.** When a student starts work, the supervisor approves it on
   the phone and picks the chair from the clinic's chair table (`SeatStudent`). That opens a
   `ChairOccupancy` (chair, date, session, students, seated by, seated at). It closes when the
   supervisor frees the chair (`FreeChair`), or by itself at the end of the session (a Celery
   beat job every minute, reason `session_end`). One open occupancy per chair; a student is at
   one chair at a time; 1 to 3 students on a chair (SRS students per chair). An out-of-service
   chair cannot be given (BR-12, `chair_out_of_service`); a busy one neither (`chair_busy`).
   Seating needs a session running now (`no_session_now`). The supervisor must have the chair's
   clinic in scope (otherwise 404).
5. **Supervisor's chair table (app).** The same states for one clinic, used to pick a free chair
   when seating a student and to free a chair. Not the floor plan: a simple list or grid.
6. **Names and floor plan.** A chair gets an optional `label` ("A3", "Endo 1"; unique in its
   clinic when set) and a place on the clinic's floor plan (`layout_row`, `layout_col`; one chair
   per cell). The clinic gets the plan size (`layout_rows`, `layout_cols`). The super admin and
   the dean edit them in a floor-plan editor in the dashboard (drag a chair to a cell, rename it).
   A chair with no place is shown in the first free cells, in number order. Where no label is
   set, the chair number is shown.
7. **Real time by polling.** The board page asks the server for fresh data every 10 seconds,
   with an ETag so an unchanged board costs a 304. No WebSockets: 5–15 viewers do not justify
   Django Channels and an ASGI server. The page shows "updated N s ago" and a warning when the
   last refresh failed.
8. **Where it lives.** Occupancy, access grants and the board query belong to `scheduling`
   (built first by P1.5b, extended by P1.8 with distribution and attendance). Labels and the
   floor plan belong to `setup`. The dean role and `ADMIN_ROLES` belong to `accounts`. Seating a
   student who is in the distribution for that session marks them present (P1.8).
9. **Board detail.** Clicking a chair shows its name, state, the students and since when, who
   seated them, and for an out-of-service chair the reason and since when (from the chair status
   history; from the open blocking ticket once maintenance is built, P1.9). The board shows no
   patient data.

**Reason.** The dean wants one honest picture of the clinics without walking through them.
Deriving "busy" from the supervisor's approval adds no step for students and matches how the
clinic already works (the supervisor gives the chair). Broken chairs already come from
maintenance, so the board only shows them. Polling is enough at this scale and keeps the
deployment unchanged. Labels and the floor plan are data, so a new clinic needs no code.

## 2026-12-03 — Live chair board as built (P1.5b)

**Decision.** How P1.5b built the decision above, where the prompt left a choice or did not
match the code:

1. **The dean and the app.** The prompt said app login refuses the dean "like management", but
   management can log in to the app. Accounts now has `APP_ROLES` (every role except `dean`):
   app login refuses a user who holds no app role (`app_not_allowed`, 403). A dean who also
   holds another role (for example supervisor) still logs in to the app with that role.
2. **`ADMIN_ROLES` everywhere.** Every built module (setup, academics, accounts, patients,
   diagnosis, workcards; media has no admin check) reads `ADMIN_ROLES` instead of comparing with
   `super_admin`. Other modules import it from `apps.accounts.application.dtos`, which re-exports
   it with `RoleCode`, so the import boundary is kept. `IsSuperAdmin` on the API allows both.
   `tests/test_dean_walkthrough.py` checks that the dean gets the super admin's answer on every
   API view and opens every dashboard screen the super admin opens.
3. **Two accounts facade functions.** `get_users(user_ids)` (one query for the board's names)
   and `search_users(query, *, role, limit)` (name or university ID, for the seatable-students
   search). Contract, fake and contracts.md updated together.
4. **Occupancy rows.** `ChairOccupancy` keeps `ends_at`, the end of its session in Damascus time
   when it was seated, so the beat job finds finished rows with one indexed query and a session
   changed later does not move it. Seating takes PostgreSQL advisory transaction locks on the
   chair and on each student (sorted), and a partial unique index (one open occupancy per chair)
   is the backstop, turned into `chair_busy`. The beat job skips rows locked by a running seat
   or free (`SKIP LOCKED`) and is safe to run twice.
5. **Board URL.** The board is a dashboard page at `/dashboard/live-chairs/` and its JSON at
   `/dashboard/live-chairs/data/` (session login, `ETag` / 304, `Cache-Control: private,
   no-cache`). Both answer 404 to anyone who may not see the board. The ETag changes after a
   seat, a free, a chair status or layout change, and when a session starts or ends.
6. **Reserved.** The query has a hook for the reserved state that returns no chairs until P1.8
   fills it from the distribution.
7. **Scheduling facade.** Only `occupancies_on` and `can_view_board` are built; the other two
   raise `NotImplementedError` until P1.8 (`tests/modules.py` lists the built ones).

**Reason.** Keep the dean's rights in one place, keep the app for people who work in the
clinics, and make two supervisors seating at once safe without a queue.

## 2026-12-03 — Work cards module (P1.6)

**Decision.** How P1.6 builds the workcards module where the design leaves room.

1. **Steps keep a copy of their template.** `StepRecord` stores the template's name (Arabic and
   English), grading scheme and whether a photo or an X-ray is required, besides the template
   id and order of the design table. A course changed in the middle of a term then never changes
   the steps of cases already open, and a deactivated template does not hide a step.
2. **Referral kept as an id.** `Case.referral_id` is a plain number (unique when set, a partial
   unique index) until P1.7 adds the referrals table; P1.7 may turn it into a foreign key. Cases
   also store their `clinic` (the receiving clinic), which the design table leaves out: the
   supervisor scope and the approvals queue read it.
3. **Card numbers.** `card_no` is 1, 2, … in each term, in the order the cards are made, unique
   per term (a retry takes the next number if two cards are made at once). Academics' record
   writer calls `create_work_card` in the same transaction when it creates an enrollment
   (dashboard, Excel import, seed); migration `workcards.0002` gives cards to the enrollments
   made before P1.6.
4. **Order rule (BR-06).** A step is submitted only when every step numbered before it is
   approved (`step_out_of_order`, with the waiting numbers), unless the course has
   `any_step_order`. A returned step keeps its files; the check for a required photo or X-ray
   counts the files already attached and the ones sent now.
5. **Scope of steps and cases (BR-07).** A supervisor reviews a case whose clinic or course their
   scope covers (`SupervisorScopeDTO.covers`), so a course supervisor sees only their course's
   cases in a shared clinic. Never their own work: the case's student or the step's student
   (`own_work`, 403). Work cards are read by the supervisors of their course or of a clinic it
   runs in.
6. **Grades.** `grade_value` for a numeric scheme, `grade_code` for codes and pass / fail,
   checked by `AcademicsFacade.validate_grade`; the error carries `field: "grade"`. The
   dashboard form takes one text field and sends it as a number when it reads as one.
7. **Completing a case (BR-08)** is a separate supervisor action after the last approval
   (SV-08). It completes the referral, marks its plan items done, and also ends the case's
   treatment assignment (`PatientsFacade.end_assignments` with the case id), so the patient
   leaves the student's list. The student and the supervisors of the referring clinic are told.
   The first step submitted puts the referral in treatment.
8. **Transfer (BR-09).** Open cases move to the new student's card for the same course
   (`no_work_card` if they are not enrolled). Each step keeps the student who submitted it; a
   step the old student submitted can still be read by them.
9. **`GET /approvals/`** merges `DiagnosisFacade.submitted_for` with the submitted steps of the
   supervisor's scope, oldest first, without their own work; `?clinic=` and `?type=` filter it.
   Its OpenAPI request bodies are named `StepSubmit`, `StepApprove`, `StepReturn` so they do not
   clash with diagnosis' `Submit` and `Return`.

**Reason.** Keep each graded step as it was when the student did it, let the case and its scope
work before referrals exist, and follow BR-06 to BR-09 exactly.

## 2026-12-04 — Referrals module (P1.7)

**Decision.** How P1.7 builds the referrals module where the design leaves room.

1. **Who refers.** A supervisor of the clinic where the diagnosis was made
   (`AcademicsFacade.supervisor_clinic_ids`, the P1.4 rule for "a supervisor of this clinic");
   anyone else gets 404. `from_clinic` is the diagnosis' clinic. One referral holds plan items of
   one diagnosis; every item must belong to it (`plan_item_not_in_diagnosis`) and be planned.
2. **Target clinic.** A clinic of type treatment (`clinic_not_treatment`) whose department is
   the department of every item (`clinic_department_mismatch`), so items of two departments are
   two referrals.
3. **BR-04 in the database.** `ReferralItem.is_open` copies whether its referral is open, with a
   partial unique index on the plan item where it is open; rejecting or completing a referral
   clears it. The service checks first (`plan_item_in_open_referral`, 409) and the index stops a
   race.
4. **States.** sent → accepted or rejected; accepted → assigned; assigned → in treatment (the
   first step submitted) → completed (`CompleteCase`); assigned → completed also works. Reject
   only from sent. A move the state does not allow is `referral_status` (409); completing from
   another state keeps the P0.5 code `referral_not_in_treatment`. The design table's columns are
   kept, plus `diagnosis`, `assigned_at` and `rejected_at` (the age in days stops when a referral
   is rejected or completed).
5. **Scope (BR-07).** Accept, reject, assign and the eligible-students list belong to a
   supervisor of the receiving clinic; the referring supervisor and other clinics get 404. The
   inbox (`direction=in`) and sent list (`out`) read the supervisor's clinics; without a
   direction both. Management and the super admin read all on the referral board.
6. **Assign (BR-05).** The student must be in `AcademicsFacade.eligible_students` for the
   receiving clinic (`student_not_eligible`). The same transaction opens the case through
   `WorkcardsFacade.create_case_from_referral` and gives the student a treatment assignment with
   the case id (`PatientsFacade.ensure_assignment`). Eligible students are listed fewest
   completed cases first.
7. **Notifications.** `referral_received` to the receiving clinic's supervisors,
   `referral_accepted` / `referral_rejected` to the referrer, `referral_assigned` to the
   student; completion is told by `CompleteCase` (`case_completed`), so `complete_referral`
   sends nothing.
8. **`Case.referral_id` stays a plain id** (P1.6 #2), so workcards' migrations are not changed.

**Reason.** Follow SV-05, SV-06 and BR-04, BR-05, BR-07 exactly, keep the one-open-referral rule
safe under concurrent requests, and keep each module's tables its own.

## 2026-12-03 — Trello board synced from GitHub

**Decision.** Work is tracked on a Trello board with one card per build prompt, named
`<key> · <title>` (`P1.5 · Media …`). A GitHub Action (`trello-sync`) runs on every push to
`main`: a commit whose title, or whose pull request title for a merge commit, starts with a card
key moves that card to Done, marks it complete and comments the commit and pull request links.
Only the start of the title is matched, never the body, so a commit that mentions a later task
does not close it. The Trello key and token are repository secrets and the board id a repository
variable; without them the step is skipped. The script uses the Python standard library only.

**Reason.** The team asked for every finished task to close its card with a link to the code,
without relying on someone remembering to do it. Commit titles already start with the prompt ID
(section 13 process rules), so no new habit is needed.

## 2026-12-04 — Chair distribution and attendance (P1.8)

**Decision.** How P1.8 builds the distribution and attendance in `scheduling` where the design
leaves room:

1. **Tables.** `ChairAssignment` (clinic, chair, date, session, course, student) and
   `Attendance` (one per assignment: present, marked by, marked at), migration
   `scheduling.0002`. `clinic` is stored with the chair so a clinic's day is one indexed read.
   The design's unique key (date, session, chair, student) is replaced by a stricter partial
   unique index on (date, session, student) among active rows: a student is planned once per
   session in any clinic. Removing a student from the plan deactivates the row.
2. **Rules.** One course per chair in a session (`chair_taken`), at most the course's
   `students_per_chair` on a chair (`chair_full`), enrolled students of the course's term only
   (`not_enrolled`), sessions and chairs of the clinic only, never an out-of-service chair
   (`chair_out_of_service`, BR-12), today or later only (`day_in_past`; "today" is Damascus,
   `Clock.today()`). The checks that depend on other rows run under a PostgreSQL advisory lock
   on the clinic; the unique index is the backstop (`student_twice`).
3. **Suggest and save.** `SuggestDistribution(clinic, course, start, end)` (at most 31 days,
   `date_range_invalid`) only returns a plan. For each session of each day from today, it
   takes the in-service chairs no other course holds then, and fills them in chair-number
   order, each with up to `students_per_chair` students. Students are picked by fewest
   sessions so far, then longest wait, so over the range everyone gets the same number of
   sessions give or take one; students planned elsewhere in that session are skipped.
   `SaveDistribution` replaces the course's assignments for every date and session it names
   (and every one its entries use); a student who stays keeps their row and attendance.
4. **Who.** The super admin and the dean (`ADMIN_ROLES`) for every clinic, supervisors for
   their clinics (`supervisor_clinic_ids`, otherwise 404), management reads only
   (`permission_denied` on a change). Attendance follows the same rule, on the day of the
   session or later (`attendance_in_future`); a mark can be changed and every change is
   audited.
5. **Moving a student.** `POST /assignments/{id}/move/` (`MoveStudent`) moves one assignment to
   another chair of the clinic for that session, with the same chair rules. `GET /schedule/`
   gives a student their own chairs for 14 days from `?date=`, and a supervisor their clinics'
   assignments of that one day. `GET /clinics/{id}/today/` takes an optional `?date=`.
6. **Live chair board.** A chair is reserved when it is planned for the session running now
   (a seated chair shows busy first). The board's ETag includes the distribution's version.
   Seating a student marks them present when they are planned in that clinic for that session,
   on any chair, since a supervisor may seat a planned student at another free chair.
   `/seatable-students/` lists the students planned for the session now first, with
   `planned_chair_id`.
7. **Out-of-service chairs.** `affected_assignments(chair_id, from_day)` lists the assignments
   to move. The planner lists the clinic's affected assignments from today at the top; their
   selects can only be cleared. Nothing is moved or notified automatically (notifications only
   log until P1.10).
8. **Dashboard.** Scheduling → Chair distribution and Attendance are custom Unfold pages on
   `ChairAssignmentAdmin` (`/dashboard/scheduling/chairassignment/planner/`, `…/attendance/`),
   registered by URL name; the model has no list of its own. The planner grid is drawn by a
   plain JavaScript file from the page's JSON and saved as JSON in a form field; attendance is
   a plain form. Clinic days that are not working days are not configured anywhere yet, so the
   planner shows every day of the range and the user picks the range.

**Reason.** Follow DB-12, SV-11, ST-12 and BR-12 with the fewest new rules, keep attendance
when a plan is changed, and make the live board's reserved state come from the same data.

## 2026-12-05 — Maintenance: rounds, tickets, chair status (P1.9)

**Decision.** How P1.9 builds `maintenance` where the design leaves room:

1. **Tables.** `Round` (clinic, day, kind, by, submitted at; one per clinic, kind and day by a
   unique constraint, BR-11), `ChairCheck` (round, chair, checklist item or none when the
   checklist is empty, ok, note), `Ticket` (adds `clinic` and `blocks_chair` to the design's
   fields: the clinic and whether the category blocked the chair when it was opened, so lists
   and BR-12 need no other module's table) and `TicketEvent`.
2. **A round in one call.** `POST /rounds/` sends only the failed checks; every other active
   chair × checklist item is stored as OK, so "all OK" is an empty list (US-18). A failed check
   needs a note and a fault category, because a ticket needs one; it may carry photo ids.
3. **Changing a round.** Only `ADMIN_ROLES` change a check after submission
   (`AmendRoundCheck`, dashboard **Change a check**). A check that becomes failed opens its
   ticket; a failed check marked OK keeps its ticket, which is resolved the usual way.
4. **Who works tickets.** Technicians, and `ADMIN_ROLES` (on the dashboard; technicians cannot
   log in there). Supervisors report faults in their clinics (`supervisor_clinic_ids`, else
   404) and read their clinics' tickets and those they reported. Management reads.
5. **Chair status.** Only through `SetupFacade.set_chair_status`. A blocking ticket takes the
   chair out with reason `#<ticket> <category>: <note>`; resolving the last open blocking ticket
   puts it back. A chair with an open blocking ticket cannot be put back in service by hand
   (`chair_has_blocking_ticket`, 409).
6. **Live chair board.** `blocking_tickets_of(chair_ids)` gives each out-of-service chair's
   oldest open blocking ticket; the board shows its fault category and number as the reason and
   its time as "since" (`ticket_id`, `fault_name_ar`, `fault_name_en` on the chair). The ETag
   includes the blocking tickets of out-of-service chairs, so opening or resolving one changes
   it.
7. **Setup facade.** `list_fault_categories()` added for the dashboard's "Report a fault"
   form.
8. **Notifications.** Through core's `Notifier` (P1.10 builds the real one): `ticket_opened` to
   every technician but the reporter, `ticket_resolved` to the reporter when someone else
   resolves it. Target `ticket:<id>`.
9. **Dashboard.** Maintenance → Chair status board (custom page on `TicketAdmin`), Tickets and
   Rounds. The board and rounds are for `ADMIN_ROLES` and management; supervisors see only
   Tickets, where they can only report a fault.

**Reason.** Follow MT-02 to MT-08, SV-13, DB-14, BR-11 and BR-12 with the fewest new rules,
keep chair status owned by setup, and keep tickets readable without patient data.

## 2026-12-05 — Notifications module (P1.10)

**Decision.**

1. **The recipient's language.** Users have no language setting, so a notification is written
   in the language of the user's most recently seen phone: `POST /me/devices/` stores the
   request's `Accept-Language` (`ar` or `en`, otherwise `ar`) on the `DeviceToken`
   (`language`, new field). A user without a phone (for example dashboard-only roles) gets
   Arabic, the system's first language. The text is fixed when the row is made.
2. **Texts.** Services keep calling `notify(…, "notifications.<type>.title",
   "notifications.<type>.body", params)` (the `Notifier` port is unchanged). The texts of each
   type live in `notifications/domain/events.py`, marked for translation; the service
   translates them per recipient and fills `%(name)s` from `params` (missing ones are left
   empty). An unknown type is stored with its type as the title and logged.
3. **Push.** The rows are committed first; `transaction.on_commit` then queues one Celery task
   per row (`notifications.send_push`), which sends one multicast to every active token of the
   recipient through firebase-admin. A failure is logged and not retried: the row stays and
   the app shows it. Tokens Firebase reports as unregistered or of another project are
   deactivated (never deleted) through accounts' `ForgetDeviceTokens`. Without
   `FIREBASE_CREDENTIALS_FILE` push is skipped.
4. **Failures never reach the caller.** Callers notify after their own commit, so the facade
   logs any error while storing a notification instead of raising it.
5. **Events.** SYS-03's "referral completed" is sent as `case_completed` (completing the
   referred case closes the referral), and "patient assigned" both as `patient_assigned`
   (diagnosis queue; wired into patients now, with `patient_transferred` to the new student)
   and `referral_assigned` (treatment). `tests/test_events.py` lists every SYS-03 event and
   checks a service sends it and its texts are in Arabic, "ticket opened" and "ticket resolved"
   (P1.9) included.
6. **API.** `GET /notifications/` returns `count`, `next`, `previous`, `unread_count` and
   `results` (20 a page, at most 100). `POST /notifications/read/` takes `{"ids": […]}` or
   `{"all": true}` and returns `marked` and `unread_count`; ids of other users' notifications
   change nothing.

**Reason.** SYS-03 and US-24 with no new user setting, the `Notifier` port as the services
already call it, and push kept off the request path so a Firebase outage never blocks work.

## 2026-12-05 — Dashboard home and reports (P1.11)

**Decision.**

1. **Reports reads only.** `reports` has no tables and no services that change anything. Its
   query services read the other modules through their facades with the actor's scope: the
   super admin, the dean and management read every clinic; a supervisor the clinics they work
   in (`supervisor_clinic_ids`); a clinic outside the scope is 404; reception and app roles are
   refused. Three facade reads were added for the reports: `WorkcardsFacade.steps_done_on`,
   `MaintenanceFacade.tickets_opened_on` and `ReferralsFacade.referrals_sent_between`, and
   `MaintenanceFacade.rounds_on` now returns each round with its checks (it was documented for
   F6/F18 but returned none).
2. **Home figures per role.** Reception: patients registered today and this term, and the
   diagnosis queue. Super admin, dean and management: the same plus open referrals and chairs
   out of service, for every clinic. Supervisor: the diagnosis queue, open referrals, approvals
   waiting for them (diagnoses and steps) and chairs out of service, of their clinics.
   "Approvals waiting" is a supervisor's queue (the facades count it per supervisor), so the
   other roles have no such card. Reception has no Home group, so it lands on Patients and the
   figures are not shown to it (the facade still answers them for reception).
3. **Report pages.** Reports has no models, so its pages are served by `report_urls()` under
   `/dashboard/reports/` (like the live chair board), behind the dashboard's login and gates,
   and registered in the Reports group for the super admin, the dean, management and
   supervisors. Each page builds one table that the screen shows and the Excel export
   (`?export=xlsx`, openpyxl, already a dependency) writes, so both always have the same rows.
   PDF export stays deferred.
4. **F8 rows.** One row per student, chair and session of the day's distribution with the
   attendance; the steps approved for a student in the clinic that day are counted on their
   first row; a student who did steps without a place in the distribution gets a row with no
   session or chair. **F6/F18 rows:** one per chair, with what the morning and afternoon rounds
   found (not checked / OK / fault and the notes), the faults reported that day and the
   chair's status now. **Referral statistics:** per diagnosis and treatment clinic (by clinic
   type, never by name), the referrals received by status, those sent, and the average days to
   accept, over the current term by default (the last 30 days without a current term).

**Reason.** DB-15, DB-16, DB-21 and US-22 with the module rules unchanged (facades only, no
business logic in views), one source for the screen and the export, and no new tables.

## 2026-12-05 — Demo data and the end-to-end test (P1.12)

1. **Where `seed_demo` lives.** A small project-level Django app `backend/demo/` (in
   `PROJECT_APPS`, next to `config`), not a module of section 5: it owns no model, port or
   facade, and only puts the modules together, like a `container.py` does. It calls each
   module's application services through that module's `container` (CreateUser,
   RegisterPatient, CreateDiagnosis, CreateReferral, SubmitStep, SubmitRound, …), never a
   model, so the rules, audit log, history and notifications apply as they do in the clinic.
   The import rule (`tests/test_import_rules.py`) covers `apps/` only, so the modules still
   cannot import it or each other.
2. **Where it may run.** A new setting `DEMO_DATA_ALLOWED`: on in development (and tests) and
   staging, off in the base settings and, explicitly, in production (prod imports staging).
   The command refuses before touching the database when it is off.
3. **Safe to run again.** It first runs the idempotent `seed_defaults`, `seed_academics` and
   `create_demo_users`; then, if `demo_student_01` exists, it makes nothing more. The rest
   runs in one transaction, so a failure leaves no half demo. Running it on a later day does
   not add a new day of data; `make clean` starts over.
4. **Demo users.** New users are made by `demo_super_admin` through `CreateUser` (temporary
   password) and then change it through `ChangePassword` to the demo password, as a new user
   does at the first login; no accounts service was added. Students get university IDs
   `202600001`…`202600020`.
5. **Dated today.** The services read the real clock, so the demo shows on today's screens
   (queue, rounds, chair distribution of the next 7 days). Its tests freeze the clock.
6. **End-to-end test.** `tests/test_release1_flow.py` drives the Release 1 flow over HTTP:
   app roles log in (`POST /auth/login/`) and send `X-Active-Role`; reception and the dean
   use the dashboard through its login form (both are dashboard roles). Only the starting
   configuration (default seeds, users, enrollments and supervisor scopes) is loaded
   directly. The clock is frozen at 09:00 Damascus on 1 December 2026 so it passes at any
   hour; each call runs its commit callbacks so notifications are checked after every step.

7. **Traceability (step 3).** `tests/test_release1_traceability.py` reads docs/SRS.md: every
   functional requirement marked Must, every business rule and every user story, less what
   build-prompts section 1 defers (labs, case finder, logbook, progress screen, PDF, merge,
   round reminders, US-23) and what only the phone does (ST-11, ST-15, NFR-10). Each must be
   named by a test, or mapped in `COVERED_BY` to an existing test that checks it under another
   name, or listed in `KNOWN_GAPS` with the reason. The known gaps are ST-02 and SV-02: the app
   home screens have no endpoint of their own; the app builds them from endpoints tested
   under their own IDs. Where docs/ is not mounted (the dev container) the check is skipped;
   CI runs it.
8. **OpenAPI export (step 4).** `docs/openapi.yaml` is the schema `/api/v1/schema/` serves
   (`make openapi`). A test fails while it differs from the code, and checks every endpoint
   documents its response and, unless it is an action without a body (approve, accept,
   complete, free, start), its request.
9. **Coverage (step 5).** Measured once with coverage.py over the full suite, not added as a
   dependency; the figures are in the P1.12 pull request.

**Reason.** Demo data that obeys every rule (a record a service would refuse never appears),
one command for development and staging, and no new pattern inside the modules.

## 2026-12-06 — The diagnosis in progress moves with a patient transfer

Settles the known gap of the diagnosis module (P1.4, point 13).

1. **What moves.** When a supervisor transfers a patient (SV-09), the patient's diagnosis in
   progress (draft, submitted or returned; BR-02 allows one) moves to the new student when the
   old student wrote it, with all its sections, plan items and X-rays. An approved diagnosis
   stays with the student who wrote it: it is their graded work and it is locked (SYS-05).
2. **A submitted diagnosis** moves too and keeps its supervisor: the review goes on as before,
   and if it is returned, the new student fixes it.
3. **How.** A new diagnosis facade function, `transfer_in_progress(patient_id,
   from_student_id, to_student_id, *, by_user_id)`, called by `TransferPatient` inside its
   transaction, next to `WorkcardsFacade.transfer_open_cases`. It changes only the owner of
   the diagnosis, writes a `transfer` audit entry on it (history keeps the old owner), and
   returns the moved summary or `None`. The patient transfer's audit entry also names
   `moved_diagnosis_id`. No migration.

**Reason.** Without it the new student was blocked by BR-02 (the patient already has a
diagnosis in progress) and the old one kept a draft for a patient they no longer have.

## 2026-12-06 — Dashboard logout works from every page, tab and URL

Logging out is a basic requirement for every dashboard role (DB-01, US-04). Django's admin
logout only accepts a POST with a valid CSRF token, so it failed in two common cases: a tab
opened before the last login (the token changes at each login → "403 CSRF verification
failed") and opening `/dashboard/logout/` directly (bookmark, back button, typed URL →
"405 Method Not Allowed"). It also left the user on Django's generic "logged out" page and
wrote no audit entry, unlike the API logout.

1. **POST `/dashboard/logout/`** ends the session for any logged-in user (any role, at the
   password or role gate, or a user with no dashboard role), writes a `logout` audit entry with
   `{"channel": "dashboard"}` (new `DashboardLogout` service in `accounts`), and redirects to the
   login page with "You have logged out." The language cookie is kept.
2. **It is CSRF-exempt.** The worst a forged request can do is log the user out, which is far
   less harmful than a logout button that does not work. Every other dashboard form keeps its
   CSRF check.
3. **GET never logs out** (link prefetchers and crawlers cannot end a session); a logged-in
   user sees a confirmation page with a Log out button. Nobody logged in → the login page.
4. The app's tokens are not touched: the app logs out with `POST /auth/logout/`.

**Reason.** A logout that always works, for every role, without weakening the CSRF protection of
anything that changes data.

## 2026-12-07 — X-ray sensor images through the sensor bridge

**Decision.**

1. The X-ray imaging software comes into scope at its edge only. Each clinic with a sensor has
   a PC running Nanopix Bridge (a separate program, kept outside this repository), set up with
   the clinic's number. It watches the folder the imaging software exports to and keeps that
   clinic's image waiting list on the clinic Wi-Fi. The flow: the student takes the image, clicks
   Export, and the image appears on the clinic's list on the phones within seconds (SRS 1.3:
   DB-25, ST-16, SV-16, BR-16, US-27; SRS section 9; design 1.4).
2. **Who sees a clinic's list (BR-16):** the students seated in that clinic now (an open chair
   occupancy whose session has not ended, BR-15) and the supervisors of the clinic
   (`supervisor_clinic_ids`). The distribution (`ChairAssignment`) is not used: being seated
   follows the student when they move and ends when the chair is freed. Other roles see none.
3. The backend never talks to the bridge. Setup stores the bridge's number and pairing code on
   the clinic (`Clinic.sensor_number`, `sensor_pairing_code`; both or neither; the number unique
   when set), entered by the super admin under Facilities → Clinics. Scheduling applies the rule
   in `GET /sensor-bridges/`, the only place the pairing code leaves the server
   (`Cache-Control: no-store`). The app pairs with the bridge itself; nobody types the code.
4. The image the user attaches is uploaded to `POST /media/` as an X-ray through the upload
   queue, so media, diagnosis and workcards are unchanged. The bridge's own patient actions
   (call in, done) are not used; DentERP's queue and assignments stay the only patient lists.
5. Known limit, accepted for Release 1: the bridge has no user accounts and serves plain HTTP on
   the clinic network, so anyone who has a clinic's pairing code can read that clinic's list.
   The code stays on the server and in the app's secure storage; when it may have leaked, the
   super admin renews it on the PC and enters the new one. Later: the bridge checks the user's
   DentERP token instead of a shared code.

**Reason.** Students now photograph the sensor screen or copy files by hand. The bridge already
delivers the exports to phones offline over the clinic Wi-Fi; only DentERP knows who works in
which clinic, so the backend decides who receives the pairing code and the bridge needs no
change. Uploading through the existing media path keeps one place for X-rays and their rules.

## 2026-12-10 — Phase 2 and 3 run as a tri task register

The build prompts were run one at a time: one prompt, one Claude Code session, one pull request.
Phase 2 alone is ten large prompts and the mobile app was not started with about two weeks left
before user acceptance testing (26 Dec).

1. **The remaining work is a tri task register** (`tasks/`, `tri.config.json`, `AGENTS.md`;
   tri 3.3.0, the method used on the ODRC project). P1.13, the two open pull requests, P2.1–P2.10,
   P3.1 and P3.2 are split into 45 tasks, each with its dependencies, acceptance criteria, checks
   and exact Expected files. The build prompts stay the specification; each task names its prompt.
2. **Parallel by default.** `/tri:run` builds up to four tasks whose files do not overlap at once,
   each in its own Git worktree, and checks scope, evidence, tests and `validate` before adding a
   task's commit to one batch branch. Claims are Git refs `refs/heads/tri/claims/<ID>`, so two
   developers never take the same task.
3. **Shared mobile files are front-loaded** so features do not collide: strings live in per-feature
   ARB fragments merged by `mobile/tool/merge_arb.dart` into generated `app_ar.arb` / `app_en.arb`;
   the router, the shells and one route file per area are created by P2.2b. README, this log and
   the project status are written at integration, not by parallel workers.
4. **Lanes follow the two tracks**: A (Hamza) the app core and Student interface, B (Zainab) the
   Supervisor and Maintenance interfaces ([tasks/TEAM.md](../tasks/TEAM.md)).
5. **Trello stays the shared board.** A new workflow (`trello-mirror.yml`) gives every task a card
   and moves it between Backlog, To Do, In Progress, In Review and Done from the task's status on
   `main`, its claim ref and its open pull request; build-prompt cards follow their tasks.
6. **Profile `standard`**: a task is done only with successful structured evidence of its checks.

**Reason.** Most Phase 2 tasks are independent once the app foundation exists; running them in
parallel with checked scopes is the only way to finish the app before acceptance, and keeping the
register in Git keeps both developers, the board and the history in one place.

## 2026-12-10 — First tri batch: app skeleton details, line endings, PRs #16 and #19

1. **Material widgets come from `material_ui`.** Flutter 3.50 moves the Material widgets and
   their translations into the `material_ui` package, which `flutter create` adds; it is pinned
   (1.13.0) with every other package. `flutter_localizations` stays pinned but is not imported.
2. **App name "SPU Dental"** (package `spu_dental`, org `sy.edu.spu`) until the faculty gives the
   real name: to be confirmed.
3. **Line endings.** `.gitattributes` checks out `tasks/`, `tri/`, `tri.config.json` and
   `AGENTS.md` with LF on every machine (tri cannot parse CRLF), and `*.cmd` with CRLF.
4. **PRs #16 and #19 are brought into main by task T-AJZAJ3Z3387GF** (the Damascus-day test fix
   and the one-command Windows start `.\run` on port 8018) and are closed after this batch merges.

**Reason.** Keep the record of what the first parallel batch decided in the project's own log.

## 2026-12-10 — App foundation (P2.1b, P2.1c, P2.1d, P2.1f)

1. **A refresh that cannot reach the server does not log the user out.** Only a refresh the
   server refuses ends the session; on a network failure the tokens are kept and that request
   fails with `network_error`, so a weak clinic network never logs students out (NFR-10).
2. **One place maps error codes to messages** (`mobile/lib/core/api/api_error_messages.dart`,
   122 codes in Arabic and English). 36 codes the backend sends are not yet named in
   `docs/openapi.yaml` (for example `active_role_required`, `role_not_held`,
   `password_change_required`, `app_not_allowed`); listing them there is a follow-up.
3. **Only the API client calls dio**; a test fails if any other file imports it.
4. **API models** are freezed classes in `mobile/lib/shared/models/`, checked against
   `docs/openapi.yaml` by a test. Renamed to avoid clashes: `Step` → `CaseStep`, `Notification`
   → `AppNotification`, the error body → `ApiErrorBody` (the API client's exception is
   `ApiError`). Each model file ignores `invalid_annotation_target`, the documented freezed way
   to set snake_case keys.
5. **Fonts and colours** are tokens in `mobile/lib/core/theme/app_tokens.dart`; the phone's
   Arabic system font is used until the SPU identity files arrive (to be confirmed).
6. **Packages added before the batch**: `shared_preferences` (saved language), `drift_flutter`
   and `path_provider` (local database), pinned exactly. Android builds against SDK 37 with core
   library desugaring (needed by `flutter_local_notifications`).

**Reason.** Record what the parallel foundation tasks decided, in one place.

## 2026-12-12 — Student screens and clinical widgets (P2.3c, P2.4b, P2.4c, P2.5a, P2.5c)

1. **The dental chart is never mirrored in Arabic.** Teeth 18→11 stay on the viewer's left, as
   on the paper F1 chart, whatever the reading direction; only the labels around it follow RTL.
2. **The live periodontal index** is the average of the sites scored so far for each kind
   (calculus, plaque), shown with two decimals.
3. **Narrow screens:** on phones each quadrant gets its own row of 8 teeth; from 704 px wide the
   two quadrants of a jaw sit side by side.
4. **The notifications badge** sits on each interface's Notifications tab, the tab the design
   gives every role (the task said the home tab); the Student home can also show the count.
5. **Screens show a load error at once** with Try again and pull to refresh: the new ViewModels
   turn off Riverpod's automatic retry, so an out-of-scope `not_found` does not spin.
6. **Known gaps, as follow-ups:** the patient record (ST-04) has no API for a patient's
   diagnoses, referrals and media for a student, so those sections say "Not available from the
   server yet"; work cards show the card number because `WorkCard` carries no course or term
   name; the new screens are wired into the router, shells and `app.dart` by a separate task.

**Reason.** Record what the parallel student batch decided, in one place.

## 2026-12-22 — The student reads the supervisors a diagnosis can be sent to (P1.19)

1. **New endpoint `GET /diagnoses/{id}/supervisors/`** (student): id and both names of exactly
   the supervisors `POST /diagnoses/{id}/submit/` accepts. Only the student who wrote the
   diagnosis reads it; for another student it is 404.
2. **It hangs on the diagnosis, not on the clinic**, so a student cannot list the staff of any
   clinic, and the student is left out of their own list (BR-07).
3. **One rule for the list and the check**: `apps/diagnosis/application/reviewers.py`.

**Reason.** Submit needs a `supervisor_id` (ST-06), but the design had no endpoint a student could
read the supervisors from, so the app could not submit a diagnosis.

## 2026-12-22 — The diagnosis draft on the phone (P2.4e)

1. **When the server draft is newer.** `Diagnosis` carries no time of its last change, so the
   app calls the server's draft newer when it is neither what the phone last saw nor what it last
   sent. Phone clocks play no part. The app reads the server's draft before every save.
2. **The newer server draft wins as a whole; nothing is merged** (to be confirmed by the clinic).
   Answers on the phone that were not sent are replaced, and the wizard says so until the
   student has read it. A diagnosis submitted or approved meanwhile counts as newer.
3. **A lost reply is not a second try.** Answers are marked as sent before the request, so plan
   items that arrived are recognised and get their ids, and a submission that arrived counts as
   submitted.
4. **Starting a diagnosis needs a connection.** The server copies the medical history forward and
   sets the clinic (BR-02), so there is nothing right to start from offline. One already changed
   on the phone opens and saves without a network.
5. **A draft belongs to its student.** The student id is in the stored payload and is matched to
   the user of the access token, also offline. Logout does not delete drafts; cleaning up, and
   an owner for the upload queue, is T-EF23M1VRJ69ZS (P2.2f).

**Reason.** Closing the wizard or losing the network must not lose answers (US-11, NFR-10), on
phones that students may share.

## 2026-12-22 — Local data on a shared phone (P2.2f)

1. **Unsent work is kept for the user who made it** (decided by the user). Logout does not delete
   it: the app warns, says it stays on this phone for them, and lets them cancel. It is sent when
   the same person logs in again. A forced logout keeps it too. This replaces point 5 of "The
   diagnosis draft on the phone (P2.4e)".
2. **The owner is the `user_id` of the access token**, known offline too. It is a column of
   `upload_queue` and of `diagnosis_drafts` (local schema version 2). Only the logged-in user's
   images and drafts are shown and sent.
3. **An upload is bound to its user.** The API client does not send it with another user's token.
   A request is never replayed as another user after a 401, and a token refresh that ends after a
   logout leaves the tokens of the next user alone.
4. **An uploaded image is unsent until its record is submitted**, because only the phone knows its
   media id. The feature then releases it. A draft is needed while the server lacks its answers,
   while the student has not read that they were replaced, or while a supervisor is chosen but the
   diagnosis is not submitted. Every logout deletes released images and drafts nobody needs.
5. **Images queued before this version have no owner.** None is guessed: they are never sent or
   shown, and they are not deleted. Drafts take their student from their content.
6. **To be confirmed:** whether work whose user never logs in again on that phone is ever removed.
   Until then it stays, and nothing is deleted on a timer.
7. **Known gaps, as follow-ups:** what is kept is not encrypted (T-18Z2GJXY94CXM, P2.2g); photos of
   a round, repair or fault report left unfinished stay in the queue and keep the warning coming
   (T-305SZFVHV3Q8S, P2.2h).

**Reason.** An image left waiting by one user was sent as the next user who logged in on the phone,
and logout must not lose work done without a network (ST-15, NFR-10).

## 2026-12-22 — The student reads a patient's diagnoses, referrals and media (P1.14)

1. **Three new endpoints for students**: `GET /patients/{id}/diagnoses/`, `/referrals/` and
   `/media/`. Each lives in the module that owns the rows, so patients depends on nothing new. The
   answers are plain lists, newest first, of bodies the API already had.
2. **The scope of section 8 does not change.** The patient must be assigned to the student now
   (BR-03), else 404. Diagnoses: the approved ones and the student's own; another student's
   diagnosis in progress is left out. Media: exactly the files `GET /media/{id}/` opens, so the
   step photos of another student's case, and uploads not attached to a record, are left out.
3. **Referrals are new for students** (ST-04 lists them): all of the patient's, with the body
   supervisors get, including the note and the reason of a rejection.
4. **Students only for now**: the supervisor's patient record is not built.
5. **Work cards carry `course_name_ar`, `course_name_en` and `term_name`** (ST-07); a term has
   one name.

**Reason.** The patient record (ST-04) and the work cards (ST-07) had no API for this data, so the
app showed "Not available from the server yet" and card numbers.

## 2026-12-22 — The staging and production stack (P3.1b)

1. **One compose file, one folder and one `.env` per stack.** `STACK_NAME` separates the containers,
   networks and volumes. The stack does not start with an empty secret or one of `.env.example`.
2. **Three services more than section 12 lists:** `certbot` (renews the certificate) and two one-off
   ones, `release` (checks the settings, publishes the static files of the image that starts) and
   `storage-init`. `migrate` runs only when asked, before the new version starts.
3. **Two stacks on one server need two IPv4 addresses**, because both need ports 80 and 443. To be
   confirmed with the server. Staging alone needs one.
4. **Photo links use the site's own address**, `https://<domain>/<bucket>/...`: no second host name
   or certificate. nginx passes the signed link on unchanged and the storage checks it.
5. **nginx accepts 21 MB**: the largest `photo_max_mb` the dashboard allows (20) and the rest of the
   form. Django applies the real limit.
6. **Backups are made with rclone**, which encrypts each file and its name on the server. The photos
   are one copy that grows, plus those removed in the last 30 days, not 30 full copies. The target
   is a setting; where it is, is to be confirmed. The key must be kept away from the server.
7. **A restore never overwrites**: a database is restored under a new name, and going live with it is
   a change of `POSTGRES_DB`.
8. **nginx's access log has no query strings**: they hold searched patient names and photo signatures.

**Reason.** NFR-04 and NFR-05, on one server that a small team can run from a runbook.

## 2026-12-23 — Privacy page and uptime check (P3.1d)

1. **The uptime check is a scheduled GitHub workflow** (`uptime-check.yml`), not an outside service:
   it needs no new account and is free for a public repository. It asks `/health/` over HTTPS every
   15 minutes; a failed run emails the person who last changed its schedule. It is off until the
   repository variable `HEALTH_URL` is set. GitHub may start a run some minutes late.
2. **`/privacy/` is a draft and says so** until the faculty confirms the text, how long patient
   records are kept and the contact for questions.

**Reason.** Section 12 asks for a free uptime check and a privacy page (NFR-14).

## 2026-12-23 — Sentry packages (P3.1f)

**Decision.** `sentry-sdk` 3.1.0 (backend) and `sentry_flutter` 10.9.0 (app) are added, pinned
exactly. This closes point 6 of the P0.1 entry. Nothing starts them yet: P3.1d does, only when
`SENTRY_DSN` is set and with the limits in
[ADR-B1MV69Z2CRVTJ](../tri/adr/ADR-B1MV69Z2CRVTJ-sentry-packages-for-error-reports.md).

**Reason.** Section 3 names Sentry for error tracking. As a change of its own, the packages are
shown to break no test and no Android build before any code uses them.

## 2026-12-25 — iPhone as a PWA (proposed)

**Status: accepted on 2026-12-29** (see "The faculty agrees to the iPhone web app"). Before, it waited for the client's
agreement and for a trial on a real iPhone in Syria (T-3EAZ668WHB202).

**Decision.**

1. **Android:** the native Flutter app, as an APK from our server. Google Play later, if possible.
2. **iPhone:** a PWA built from the same Flutter code in `mobile/`. No separate web app.
3. `mobile/ios/` stays, so the App Store is possible later.
4. The work is T-6ET3TQT13SQ77, T-45R33J6D30Y0T, T-D71A9AC81HQ76, T-BWF811EGP9SXY, T-BKT4MY9M0X4J0 and T-56ZAJAV1SY9N4. None of it starts before the client agrees and the
   trial passes. T-EKPN8XCCD7GJ4 then changes the SRS, the design and the other documents.

**Questions for the client.** Is a PWA instead of a native iPhone app acceptable? Is it acceptable
that the iPhone has no direct Nanopix sensor images? Is iOS 16.4 acceptable as the minimum (the SRS
says iOS 15)?

**Reason.** Access to the App Store in Syria is unreliable, and Syria is reportedly not a storefront
we can select.

## 2026-12-25 — Error reports are connected (P3.1d)

1. **The server sends error reports only under the staging and production settings, and only with
   `SENTRY_DSN`.** Without it Sentry is not even imported. Errors that are only logged are reported
   too, without their text.
2. **The app sends errors nothing in it catches**, in builds made with `--dart-define=SENTRY_DSN=...`.
3. **The app sends its reports itself, over HTTP.** `sentry_flutter` hands them to the Android SDK,
   which the ADR keeps off and which then drops them. The price: a report made without a network
   is lost, because nothing keeps it for later.
4. `/privacy/` says that such reports may be sent.

**Reason.** Point 7 of [ADR-B1MV69Z2CRVTJ](../tri/adr/ADR-B1MV69Z2CRVTJ-sentry-packages-for-error-reports.md)
asked to try this. In an Android emulator, with a local server in place of Sentry, both a failed
future and a failed timer were reported, without the personal data in their messages.

## 2026-12-25 — The sensor image list in the app (P2.10)

1. **It is in `features/sensor/`**, not `features/shared/sensor/` as design section 10 says: that is
   the folder the task names.
2. **The list and the previews stay in memory.** They hold patients' names and X-rays, so nothing of
   them is written to the phone. Only the pairing code and the bridge session are kept, in secure
   storage. After a restart the list comes from the PC again.
3. **The app asks the server again every minute** while it is open and keeps something of a bridge,
   and when it is opened again. A student whose chair was freed loses the list within about a minute.
4. **Without the server, its last answer counts for two hours**, so the list works on the clinic's
   Wi-Fi alone. The price: a student whose chair is freed meanwhile keeps the list for that long at
   most. The two hours are to be confirmed by the clinic.
5. **A supervisor sees the images and can remove a wrong row, but cannot attach one yet.** The API
   lets only the student change a diagnosis or submit a step. SV-16 asks for it: T-DR12B8G3DP4TA.
6. The list opens from the diagnosis X-ray step, the step submit screen and Clinic today. The design
   also shows it on the student's home; that entry is not built.

## 2026-12-25 — What the app keeps on a phone is encrypted (P2.2g)

[ADR-0XENQ4JJ1SRD7](../tri/adr/ADR-0XENQ4JJ1SRD7-encrypted-local-database-on-the-phone.md) says how.

1. The local database is encrypted with a key in the phone's secure storage. One key serves the
   phone, so this protects against somebody who reads the phone's storage, not against another user.
2. The waiting images are in that database, no longer in files. Plain data of an earlier version is
   moved at the first start and then deleted.
3. When the key is lost, the unsent work cannot be recovered. The app says so and starts empty.
4. The app's data is not in Android backups and is not moved to a new phone.

**Reason.** Unsent work stays on a shared phone after a logout (2026-12-22), so it must not be
readable there (NFR-05, NFR-06).

## 2026-12-27 — Sensor images go through the server

This replaces points 3 and 4 of "X-ray sensor images through the sensor bridge" (2026-12-07), in
which the backend never talked to the bridge.

**Decision.**

1. **The clinic's PC sends each exported image to the server** over the internet
   (`POST /sensor-bridges/images/`), and the app and the iPhone PWA read the list from the server
   (`GET /sensor-images/`). The PC and the phones need no common Wi-Fi. Nanopix Bridge already has
   the upload (its cloud provider `rest`), with a queue for when it is offline.
2. **Each clinic has its own upload key**, made by the super admin on the clinic's page, shown once
   and stored as a hash. It is not the pairing code, which is on the students' phones. The key
   decides the clinic; what the PC says about its clinic is not used.
3. **BR-16 does not change**: the students seated in the clinic now and its supervisors. It is now
   checked by the server at every request.
4. **An image waits 24 hours** (to be confirmed by the clinic), then an hourly job deletes its files
   and its name. The row stays, inactive (SYS-10). `FileStorage` gets `delete` for this.
5. **A student takes an image** (`POST /sensor-images/{id}/attach/`): the server copies it to an X-ray
   of their patient, as if they had uploaded it, so diagnosis and workcards do not change. A
   supervisor of the clinic removes a wrong one (SV-16).
6. **The clinic Wi-Fi way stays until the app changes** (T-FKR55E3HHGGKE). The SRS (ST-16, section 9)
   and the design's section 10 are changed with it.

**What it costs.** Without internet at the clinic, new images wait on the PC. Images and the names
they were exported under are on the server before a student takes them: the faculty is to agree.

**Reason.** The phones are not on the clinic PC's Wi-Fi, and a browser cannot find a device on the
local network or call it over plain HTTP from an HTTPS page, so the PWA could never use the bridge.
A VPN on every phone or a public tunnel to the PC would be harder to run and less safe.

## 2026-12-27 — The app reads sensor images from the server only (T-FKR55E3HHGGKE)

This finishes point 6 of "Sensor images go through the server" (2026-12-27).

**Decision.**

1. **The clinic Wi-Fi way is removed from the app**, with the package
   `mobile/packages/nanopix_bridge_client` (ADR-C5SVB6GZV3TAM is superseded), its CI step, and the
   pairing code and session in the phone's secure storage. It is not kept as a backup for a clinic
   without internet.
2. **The list is asked again 3 seconds after each answer**, only while it is open and the app is in
   the foreground. No push for new images.
3. **What the server does not list is gone from the phone.** When the server cannot be reached, the
   last images stay for one minute, then the list empties; a refusal empties it at once. Before, a
   phone without internet could show the list for two hours.
4. **A taken image does not go through the upload queue**: the server has the file. A diagnosis keeps
   its media id in its draft. A step has no draft on the phone, so its id is remembered while the app
   runs; after a restart the student takes the image again and gets the same X-ray.
5. **A supervisor removes one image**, not all images of a patient name as with the bridge.
6. **`GET /sensor-bridges/`, the sensor number and the pairing code stay on the server** for now.
   Nothing in the app uses them; removing them is possible later work.

**Reason.** One way for Android and the iPhone PWA. The Wi-Fi way never worked on phones outside the
clinic's Wi-Fi, a browser cannot use it, and it kept a secret on every student's phone.

## 2026-12-27 — Students are imported by the worker, and their passwords can be shown again (T-8XKWN0JWPFYQX)

This changes item 4 of the P1.2 decisions ("Student import"), where the import ran in the web
request and its report was the only place the passwords ever were.

**Decision.**

1. **The upload only saves the rows** (`StudentImport`, in academics) and answers at once. A Celery
   task imports 20 rows, saves the accounts and the progress in one transaction, and asks for the next
   20. A worker that dies leaves no account that is missing from the report.
2. **New passwords are derived, not random**: HMAC-SHA256 of the university ID with a random key of the
   import and the server's `SECRET_KEY`. So they are still never stored in clear, and the page can show
   them again. The database alone does not give them away. Changing `SECRET_KEY` while an import is
   open makes its page show wrong passwords; reset those students' passwords then.
3. **The key is removed** when the administrator presses "I have saved the passwords", or after 24
   hours by an hourly job. The passwords can never be shown after that.
4. **One student import at a time**, enforced by the database.
5. **An import without progress for 2 minutes** can be continued from its page. An unexpected error ends
   it as failed, with the rows done so far and their passwords; the same file can be imported again.
6. **Enrollments stay in the request**: they hash no passwords.
7. `AccountsFacade.import_students` takes `password_key` and no longer returns passwords;
   `temporary_passwords` is new.

**Reason.** On the production server (Gunicorn, 30 seconds a request), 200 new students ended in an
error after 32 seconds. 144 accounts existed and their passwords were lost, because importing again
reports them as already there. A longer time limit would only move the problem: a closed browser or a
restart would still lose the passwords.

## 2026-12-27 — A student is planned in one place at a time, by hours (T-0P577Y5C9CHT6)

This changes items 1 to 3 of the P1.8 decisions ("Chair distribution and attendance"), which said "a
student is planned once per session in any clinic" and compared the session's id.

**Decision.**

1. **Hours are compared, not session ids**, on the same day and in every clinic and course. Two
   sessions clash when they share any time; one that starts when the other ends does not.
2. **Suggesting** leaves such students out, and never gives a student two overlapping sessions of the
   same clinic. **Saving** refuses them with the same code, `student_twice`; the message now names the
   student, the clinic, the day and the hours.
3. **One lock for every save** of a distribution, whatever the clinic, taken before the clinic's own.
   With the clinic's lock alone, two clinics saved at the same moment could both plan one student.
4. **The planner** marks a student who is busy at that hour and does not offer them.
5. A plan in a session its clinic no longer has blocks nothing: no screen shows it to clear it.
6. **The clinic planned first has the first pick.** When two courses share students, the second
   clinic's suggestion has fewer of them for the same hours, and may leave chairs empty.

Not covered: a clash made later by changing a session's hours, and plans saved before this change. They
show as busy in the planner and must be corrected before that session can be saved again.

**Reason.** Sessions belong to a clinic or a clinic type, so the same hours have different ids in
different clinics and the old check never matched: the demo data had 420 clashes.

## 2026-12-27 — Sessions of one clinic never overlap (T-DH7R7HNA4HNFV)

This adds a rule across records to the setup module (P1.1).

**Decision.**

1. **Two active sessions of the same clinic, or of the same clinic type, may not share any time**
   (`session_overlap`). One may start when the other ends. The rule is checked when a session is
   created, changed or activated; deactivated sessions do not count.
2. **A clinic's own session may overlap one of its clinic type**: a clinic's own sessions replace those
   of its type, so no clinic ever has both.
3. **One lock for every change to the sessions**, so two people saving at the same moment cannot both
   succeed.
4. **`seed_defaults` leaves out a default session whose hours are already taken**, for example after the
   administrator renumbered one. Before, it added the same hours a second time; refusing would have
   stopped the whole command.

Not covered: overlapping sessions saved before this change stay as they are. Saving or activating one of
them is refused until its hours are free. Chair plans already saved are not checked again when a
session's hours change.

**Reason.** The dashboard accepted 08:30 to 09:15 beside 08:00 to 09:30 in one clinic. The planner no
longer books a student in both (T-0P577Y5C9CHT6), but such hours are a typing mistake: two groups would
share the same chairs at the same time.

## 2026-12-27 — A supervisor sees what is approved and not yet referred (T-CAGWW12G0Z48J)

This adds one endpoint to the API of design section 7.

**Decision.**

1. **`GET /diagnoses/to-refer/`** gives a supervisor the approved diagnoses of their clinics that still
   have planned items, oldest approval first. The app shows their number on the home.
2. **An item counts only when a treatment clinic of its department exists.** Release 1 has one
   treatment department; items of the others could never be referred and would fill the list for ever.
3. **After approving in the app the review stays open** with "Refer plan items". Returning a diagnosis
   still closes it.

**Reason.** An approved diagnosis leaves the approvals queue, and nothing else led back to it: the
patient's treatment stopped there (gap G3).

## 2026-12-27 — A patient who leaves is taken out of the diagnosis queue (T-FVJXHCW8Q0KBY)

This adds a status to the diagnosis queue of design section 6 and one endpoint to section 7.

**Decision.**

1. **A new status, `cancelled`**, with the reason, who and when. Only a waiting entry can be cancelled;
   a patient already given to a student is transferred instead. The patient can be sent again at once.
2. **Who may cancel: reception and the system administrator in every diagnosis clinic, a supervisor in
   their own clinics. To be confirmed by the clinic.** The rule is one line, `CANCEL_WAITING` in
   `apps/patients/domain/roles.py`.
3. **Where:** "Cancel" on the row of the dashboard's queue, and in the supervisor's app
   (`POST /diagnosis-queue/{id}/cancel/`).
4. **The dashboard's queue shows today's entries and everyone still waiting** from an earlier day.
   "Today" and "All days" stay as filters.

**Reason.** A patient who left stayed "waiting" for ever: the next day they were gone from reception's
list, and sending them again was refused (gap G4).

## 2026-12-27 — Logins are limited by username and address together (T-DRY55ZVYYDEXB)

This changes the login limit of design section 8.

**Decision.** A minute allows 10 logins of one username from one address, and 300 logins from one address
in all. The lock after five wrong passwords stays as it is. The rates are `login` and `login_address`
in `config/settings/base.py`.

**Reason.** The limit was 10 a minute for an address. The phones on the clinic's Wi-Fi share one
address, so a class logging in together was refused after the tenth student (gap G6). 300 is the number
of users the system must serve at once (NFR-02). Someone trying many usernames from one address is
still stopped at 300 a minute, and at five tries for each account.

## 2026-12-27 — A supervisor's own clinics, and a word to the old student (T-7B9R4TVXZEQJK)

This adds one endpoint to the API of design section 7 and one type to the notifications.

**Decision.**

1. **`GET /clinics/mine/`** gives a supervisor the active clinics of their scope, by number. Clinic today
   and Chairs now use it and open the first clinic at once.
2. **`patient_transferred_away`** tells the student who had the patient, with the file number and the
   reason. It opens nothing: they may not read the patient any more (BR-03).
3. **`docs/openapi.yaml` starts `mobile-ci`**, because the app's models are checked against it.

**Reason.** The app offered every clinic, and most of them answered "record not found" (gap G12). A
transferred patient disappeared from the first student's list without a word (gap G11). A pull request
that changed only the API broke an app test unseen (gap G20).

## 2026-12-27 — Finished cases are listed, and common grades take one tap (T-9XYTTK7VYKMD6)

This adds one endpoint to the API of design section 7.

**Decision.**

1. **`GET /cases/to-complete/`** gives a supervisor the open cases of their clinics and courses whose steps
   are all approved, the one waiting longest first, never their own work. The app shows their number on
   the home. The dashboard had this list already.
2. **Up to eight common grades are buttons above the number pad**, from the highest down: 100, 95, 90 … for
   a range up to 100; whole grades for a range up to 20. Any other grade is still typed. Which grades are
   common is **to be confirmed by the clinic**; the rule is `quickGrades` in
   `mobile/lib/shared/grading/grading_scheme.dart`.

**Reason.** A case left without the last confirmation disappeared from the app (gap G14). A two-digit
grade took three taps, and NFR-08 asks for two (gap G13).

## 2026-12-27 — Names instead of codes, one kind of digits, and the dean's approvals figure (T-4ES6X48E8P8DT)

**Decision.**

1. **The app writes dates and times with the digits 0 to 9 in Arabic too.** File numbers, chair numbers,
   grades and the server's times are written so already, and one screen showed both ١٤:١٥ and 14:00.
   **To be confirmed by the clinic**; it is one function, `useOneKindOfDigits`.
2. **A record's name follows the language of the dashboard page**, with the Arabic name when it has no
   English one.
3. **The audit log keeps its codes and shows names.** `core/audit_labels.py` has a name for every action; a
   test fails when a service writes an action without one.
4. **The dean, management and the system administrator see the approvals waiting in every clinic** (DB-16).
   Two facade methods give it: diagnosis `submitted_count` and workcards `submitted_steps_count`.

**Reason.** Gaps G17, G18 and G19 of [flows-and-gaps.md](flows-and-gaps.md).

## 2026-12-27 — A late round is accepted and marked late (T-AKDW19MMXEVE5)

**Decision.** A round sent after the last minute of its hours (`round_morning_end`, `round_afternoon_end` in
the system settings, clinic time) is accepted and gets `late` = true. The mark is stored on the round, so a
later change of the hours does not change old rounds. A round sent before its hours has no mark, and without
hours in the settings no round is late. Rounds sent before this change are not marked. **To be confirmed by
the clinic**: it may prefer to refuse a late round; the rule is `round_is_late` in the maintenance domain.

**Reason.** Gap G16: a morning round was accepted at 14:10 and nobody could see it. Refusing it would lose the
faults the technician found.

## 2026-12-28 — People hear at once that a chair went out of service (T-1E3GRJH8SWJW4)

**Decision.**

1. **Who is told.** The students who sit at the chair now, the students planned on it from now until 7 days
   later, and the supervisors of its clinic. Not the person who did it. The supervisor's message says how many
   students must move.
2. **When.** Once, when the chair goes out, for any reason: a blocking ticket, a technician by hand, or the
   dashboard. A second fault on the same chair sends nothing, and there is no message when it is back.
3. **Nobody is moved automatically**, and a student who sits there stays seated until the supervisor moves or
   frees them: the seating is also the record of where the student worked.
4. **How.** Setup's `SetChairStatus` is the one place where a chair changes its status, so it calls the new
   facade method `tell_chair_out` of scheduling after its commit. Setup now uses scheduling, passed lazily as
   it already uses academics.

**To be confirmed by the clinic**: the two groups, and the 7 days (`CHAIR_OUT_NOTICE_DAYS`).

**Reason.** Gap G10: only the planner page listed the students of a broken chair, and nobody was told to open
it. SYS-03 does not name this event, so it is not in the list of Release 1 events that the tests check.

## 2026-12-28 — Seating outside the course is allowed, with a warning (T-4XBGHK2C8BWG1)

**Decision.** The app warns the supervisor before seating when a chosen student is not enrolled in a course of
the clinic, and when more students are chosen than their course allows at one chair. Nothing is refused: the
limit stays one to three students (BR-15), and the server does not change what it accepts. For the warning,
`GET /clinics/{id}/seatable-students/` gives `students_per_chair`: the number of the student's course in the
clinic, the largest one for a student of several courses, null without a course there. When the chosen
students have different numbers, the smallest counts. **To be confirmed by the clinic**: it may prefer to
refuse one or both.

**Reason.** Gap G15: a student not enrolled in the clinic's course was seated, and two students sat at a chair
whose course allows one, without a word. The chair distribution refuses both, but on the day a supervisor may
have a reason, for example a student who makes up for a missed session.

## 2026-12-28 — Supervisors assign and transfer patients on the dashboard too (T-D1V5PPTV1C4DN)

**Decision.** The diagnosis queue on the dashboard has "Assign" on each waiting patient, and a patient's page
has "Transfer to another student". Only supervisors see them, for the patients of their own scope, and both
call the services the app calls, so the rules and the notifications are the same. The lists offer only the
students the services accept; when assigning, with their progress if the clinic's courses have required
cases. **To be confirmed**: the other way to close the gap is to say in DB-21 that these actions stay in the app.

## 2026-12-28 — Supervisors seat students and free a chair on the dashboard too (T-055M8HKZ06P6E)

**Decision.** Scheduling on the dashboard has "Chairs now" for supervisors: the chairs of one of their
clinics, "Seat students" on a chair that can be given, and "Free the chair" where students sit, also when that
chair is out of service. It calls the services the app calls. The warnings of the app (no course in the clinic,
more students than the course allows) are shown once, and the supervisor can go on. The page is not in "Live
chairs", because that group is for the dean and those the dean allows. **To be confirmed**: the other way to
close the gap is to say in DB-21 that these actions stay in the app.

**Reason.** Gap G8: DB-21 (Must) gives a supervisor the same actions on the dashboard as in the app, and these
were missing.

## 2026-12-28 — Supervisors create a referral on the dashboard too (T-DGEJ2P55Y7QMS)

**Decision.** An approved diagnosis on the dashboard has "Refer to a clinic" for the supervisors of its
clinic. The page offers the plan items that are still planned and the treatment clinics of their departments,
and calls the service the app calls, so the rules and the notifications are the same. **To be confirmed**: the
other way to close the gap is to say in DB-21 that these actions stay in the app.

**Reason.** Gap G8: DB-21 (Must) gives a supervisor the same actions on the dashboard as in the app, and this
one was missing.

## 2026-12-28 — A supervisor attaches a sensor image to what they review (T-DR12B8G3DP4TA)

**Decision.** While a diagnosis or a step waits for approval, a supervisor of its clinic can add an X-ray from
the sensor list to it (`POST /diagnoses/{id}/xrays/`, `POST /steps/{id}/xrays/`). The student's files stay, and
the audit log names the supervisor. A supervisor cannot take a file away, and an approved or returned item takes
no image. The student is not notified. **To be confirmed** by the clinic: whether supervisors should do this at
all, and whether the student should be told.

**Reason.** SV-16 (Must) asks for it. Until now a supervisor only saw the images and removed wrong ones (decision
of 2026-12-25, point 5).

## 2026-12-28 — The app's look: "Open book" (T-76WGM4A2GXPNN)

**Decision.** The phone app takes its look from the seal of the Faculty of Dentistry.

1. **Colours.** The seal's blue (`#1A77B2`) for headers and main buttons, its navy for text, a pale blue ground under
   white cards. Crimson is kept for what needs the user (returned work, medical alerts, faults), with one exception:
   the thin page edge under the header. A state is never shown by colour alone.
2. **Header.** Every header ends in the open pages of the seal's book.
3. **Font.** Readex Pro (SIL Open Font License), bundled in the app, in place of the phone's own font.
4. **Who is logged in.** The student and supervisor home screens show the user's name and role in place of the title
   "Home".

The dashboard takes the same colours in a later task. **To be confirmed** by the faculty: a larger or vector file of the
seal; the one in the app was cut from a 280 pixel picture.

**Reason.** The design (section 10, "Visual identity") asks for the faculty's logo and colours. The app looked generic
and was hard to scan and read, and phones are shared in the clinic, so the user must see whose account is open. The
style was chosen from three directions.

## 2026-12-28 — The layout of the student home, case and step screens (T-869HSYS0FMBTM)

**Decision.** In the "Open book" design:

1. Today's session is in the header of the student home, above the returned items. Returned items are still the first
   thing in the list; until now they were above the session too.
2. The case screen has one button for the step to do now: the first returned step, or else the next step whose earlier
   steps are all approved. Any step still opens with a tap.
3. A returned step is crimson, not amber: it needs the student.
4. The medical alert banner is a rounded card on every patient screen. It still stays in place while the screen scrolls.

**Reason.** The chair and the time are what a student looks up on arrival, and the SRS (ST-02) lists them first. The
layout was agreed on the mockups before it was built.

## 2026-12-28 — The layout of the supervisor's home, approvals and review screens (T-05FYKQ6DX7X79)

**Decision.** In the "Open book" design:

1. The steps and the diagnoses that wait for approval are two large buttons at the top of the supervisor's home, the
   steps first. A button is blue while something waits and white when nothing does.
2. The step review shows the photos large, then the student's note and the number pad. The common grades of one tap stay
   in the bottom bar with approve and return, so a normal approval is still two taps without scrolling, also on a small
   phone. Grades that are letters or pass and fail are in the bottom bar as well.
3. The header of a review says what is reviewed and whose it is. A step name too long for one line takes two.
4. The number of absent students is crimson once there is one, as in the mockup, although it is only for information.

**Reason.** The approvals are what a supervisor opens the app for. Until now the pad and the buttons took more than half
of the screen and left little room for the photos the grade is about. The layout was agreed on the mockups before it was
built; the common grades are not on the mockup, but the two taps of US-07 and NFR-08 need them.

## 2026-12-29 — The clinic's PC is told which sensor images were taken (T-D3E3EY4WEWXG2)

This adds one endpoint to the API of design section 7.

**Decision.**

1. **The server keeps when an image was first attached** in the app, by a student or a supervisor. The time stays on
   the row after the image's files and name are deleted, so a PC that was offline for days can catch up. Images attached
   before this change have no time and are not reported.
2. **The PC asks; the server never calls it** (SRS section 9). `GET /sensor-bridges/taken/?since=` with the clinic's
   upload key gives the export ids and times of that clinic's images, oldest first, 500 at most, and `next_since`, the
   moment to ask from the next time. No name, user, patient or link is in the answer.
3. **`next_since` is one minute before now.** An attach takes its time before it is saved, so one that is still being saved
   would be missed otherwise. The PC therefore hears of some images twice and must accept that.

The change in Nanopix Bridge itself is T-41ZADYAC3D030.

**Reason.** At the clinic on 29 December, an X-ray attached in the app still waited in Nanopix Bridge on the PC, and nobody
marks it there by hand, so the waiting list only grew.

## 2026-12-29 — A clinic is deleted and restored with its own buttons (T-CC2RQ67VNYVE8)

**Decision.**

1. **"Delete" switches the clinic off.** Nothing is erased (SYS-10, BR-13), and "Restore" brings it back with its chairs
   and history. Both are on the clinic's page and in its row, for whoever may change clinics.
2. **Delete is refused while patients wait in the clinic's diagnosis queue or students sit in it now**, also from the
   list's "Deactivate" action. The message says how many and what to do first. Patients already given to a student, open
   cases and future chair plans do not stop it.
3. **Deleting frees the sensor bridge**: the number, the pairing code and the upload key are emptied, so another clinic can
   use the bridge. After a restore they are entered again.
4. **The list of clinics shows the ones in use.** The deleted ones are under the filter "Status".

Setup now also uses patients, passed lazily like academics and scheduling.

**Reason.** At the clinic on 29 December nobody found how to delete a clinic added by mistake. When it was switched off, a
patient stayed in its queue where nobody could see them, and its bridge number could not be used again.

## 2026-12-29 — The web build and its photo uploads start before the trial (T-6ET3TQT13SQ77, T-45R33J6D30Y0T)

This changes point 4 of "iPhone as a PWA (proposed)" (2026-12-25) for these two tasks only. The PWA itself is still proposed:
the client has not agreed. The trial on an iPhone passed later the same day: [go](pwa-trial.md).

**Decision.**

1. **The two tasks are built now**, decided by Hamza. If the answer is no, the web parts are removed; Android does not depend
   on them. The other tasks of point 4 still wait.
2. **The web build is not given to users.** The browser's database is not encrypted, and what may stay in a browser is the
   ADR of T-D71A9AC81HQ76. No server serves it before T-BWF811EGP9SXY.
3. **A picked image that the device cannot keep is refused with a message**, on a phone too, and nothing is queued. In a browser
   the app asks for the free space first. Before, the error of a full phone reached no message.
4. **A browser compresses photos on a canvas**, with the same steps as a phone. No package is added.
5. **In a browser the camera or the gallery opens before the app reads who is logged in**, because Safari opens it only inside the
   tap itself and says nothing otherwise. The trial found it. Without a login the picture is not queued. A phone still opens nothing then.

**Reason.** The trial on a computer passed, and the time until the client's answer would be lost.

## 2026-12-29 — Login and patient data in the browser (T-D71A9AC81HQ76)

[ADR-7ZADWZVWJH4CF](../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md) says how: the login and the unsent work are
encrypted with a key that no script can read out, and nothing else about patients is kept. On an iPhone, login is only in the app
opened from the Home Screen. Accepted. Built on the same day, except the login only from the Home Screen (T-56ZAJAV1SY9N4).

## 2026-12-29 — The faculty agrees to the iPhone web app (T-EKPN8XCCD7GJ4)

The answers of the faculty, passed on by Hamza:

1. **A web app instead of a native iPhone app: yes.** "iPhone as a PWA" (2026-12-25) is accepted.
2. **iOS 16.4 as the minimum instead of iOS 15: yes.** That is the iPhone 8 and later.
3. **The question about sensor images fell away.** Since 2026-12-27 they come from the server, the same way on Android and on the
   iPhone.

The SRS (1.6), the design (1.6) and the other documents say so now. `mobile/ios/` stays.

**To be confirmed by the faculty:** that a sensor image, with the patient name it was exported under, waits on our server for up to
24 hours before a student takes it (2026-12-27).

## 2026-12-29 — The iPhone web app is inside the backend image (T-BWF811EGP9SXY)

The build of the web app goes into the production image of the backend, and nginx serves it at `/app/` on the address of the API.

**Reason.** The API and the app that calls it are always one version, also after a roll back, and a stack needs no second image or
setting. The price: a change of the app alone also makes a new backend image.

**Every API answer now says `Cache-Control: no-store`** (T-BKT4MY9M0X4J0), unless its endpoint sets something else, so no browser keeps
patient data.

## 2026-12-29 — The app opens on the saved role without waiting for the server (T-73F1HZE8765CJ)

A logged-in user sees their home at once, with the roles saved on the phone. The app asks the server about the account in the
background and corrects the session when the answer comes: other roles, a temporary password, or the login screen when the account
or the token is refused. Before, the saved roles were used only without a network.

**Reason.** On a slow network the app stayed on its loading screen. The saved roles only pick the screens; the server checks every
request. The price: when a role was taken away, its screens can show for a moment before the answer.

## 2026-12-31 — Photos of an unfinished form, and "Not sent yet" (P2.2h)

This closes the second gap of point 7 of "Local data on a shared phone (P2.2f)" (2026-12-22) and completes its point 5.

**To be confirmed by the clinic:** what happens to an unfinished form. Until then the default is points 1 and 2.

1. **An unfinished round, repair or fault report brings its photos back** when the same user opens it again, also after the app was
   closed. Closing it asks nothing and deletes nothing. The photo belongs to the chair and checklist item, to the ticket, or to the
   next fault report, no longer to the time the form was opened. The marks, categories and notes are not kept, as before.
2. **"Not sent yet"** is a new screen in the Profile and in the logout warning. It lists everything the warning counts, says how to
   finish each, and deletes one after asking. It is the way out for what nobody can open any more: a patient transferred, a case
   approved or a ticket resolved elsewhere, and photos of forms closed before this version.
3. **An image that names no user (schema version 1)** is on that screen for whoever is logged in, without its picture. A user can
   say it is theirs, and it is then sent as theirs, or delete it. The app still guesses nobody.
4. **The picker's full-size copy is deleted** once the app is done with it, also when the image was refused. Only a file in the
   app's own temporary folders is deleted, never the gallery's original.
5. Still nothing is deleted on a timer or without asking.

**Reason.** The logout warned for ever about photos their user could neither finish nor delete, and a readable full-size copy of
each picked image stayed in the app's cache (NFR-06, NFR-10).

## 2026-12-31 — The image packs the web app with Brotli (T-5N8P9S5EEV9PP)

The build of the production image makes a Brotli copy of each large file of the iPhone web app, and nginx sends it to the browsers
that take it. The official nginx image has no Brotli module, and a module of someone else would run inside the server that sees
everything. The same step sets the time of each file from its content, so nginx gives an unchanged file the same `ETag` in the next
release and the phone does not load it again. The names of the files and "ask each time" stay, so a new release still arrives at the
next opening.

**Reason.** On a slow network the first opening goes from 11.6 to 9.1 seconds, and the first one after a release from 11.6 to 4.2
([the numbers, and what was left out](pwa-trial.md)). Nothing is added to the app itself.

## 2026-12-31 — The load test uses k6 from its Docker image (T-8GN4KZPCEGTA1)

The load test of NFR-02 is a [k6](https://grafana.com/docs/k6/) script, `deploy/loadtest/load.js`, run with the image
`grafana/k6:1.8.0`. k6 is not a dependency of the backend or the app and is in none of our images. The 300 accounts are made by
`deploy/loadtest/make_users.py` through the application services, on staging and test stacks only. The login limits are not
changed for the test.

**Reason.** One small process can play 300 users without taking much of the CPU that is being measured, and nothing is added to what
we ship.

## 2026-12-31 — The browser login task closes without the week on an iPhone (T-D71A9AC81HQ76)

[ADR-7ZADWZVWJH4CF](../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md) asked to try on a real iPhone, before the
task is closed, that the key survives closing the app, restarting the phone and a week without use. Hamza ran the app on an iPhone
and reports that it worked. The week was not tested, and a restart is not in the report. Both are checked on staging
(T-4MWZMZN6ZQAMF), before users get the app.

**Reason.** The week needs a server that keeps one address, because the iPhone keeps its data per address, and there is no staging
server yet. If the key is lost, the user logs in again and enters unsent work again; what was sent is on the server.

## 2026-12-31 — Logins have their own service (T-5VA6XGMK5PGDE)

Production and staging get one more container, `web-login`: the same image as `web`, only for the four addresses that check or
change a password. nginx sends them there. It has a low CPU share, so the other services go first. The numbers of processes are
the settings `WEB_WORKERS` (3) and `LOGIN_WORKERS` (4, the number of CPUs). The hashing and the login limits stay as they were.

**Reason.** Checking a password costs a good part of a second of a CPU, on purpose. 100 students who logged in within 10 seconds
took every process of `web`, and everybody else waited with them. Measured on one PC with the stack held to 2 CPUs, because a
password takes 0.2 s there and took 0.6 s on the PC of the first load test; milliseconds, no failures in any run:

| | The other requests, 95% within | Slowest login |
| --- | --- | --- |
| As before: 3 workers | 3,881 | 4,342 |
| 12 workers | 4,888 | 6,129 |
| Argon2 instead of PBKDF2, 3 workers, two runs | 5,036 and 4,847 | 5,627 and 5,380 |
| **A service for logins** | **86** | 7,866 |

On 4 CPUs of the same PC: 62 ms, and 0.9 s for the slowest login (before: 1,101 ms and 1.4 s). To be repeated on the real server.

**The price.** A login in such a rush takes longer, because the others go first, and the service needs about 400 MB of memory.

**Left out.** Argon2 takes less CPU for one password, but 100 MB of memory and 8 threads each, and was no faster in a rush. It would also need
a new package, and our login does not renew old hashes. More workers for everyone only share the same wait.

## 2026-12-31 — Two checks move to the staging run (T-5N8P9S5EEV9PP, T-41ZADYAC3D030)

Both tasks are built and tested, and each waited for one check that cannot be done now. The checks were **not done**;
they are now part of the acceptance run on staging (T-4MWZMZN6ZQAMF), and the tasks can be closed without them:

- the faster iPhone web app: its opening measured on a real iPhone, before and after
- Nanopix Bridge 1.4.0: an image marked Done on the clinic's own PC. It worked on a laptop with a real phone

**Reason.** The first needs the staging server, the second the clinic's PC. Until then the finished work looked unfinished.

## 2026-12-31 — A quieter look for every screen (T-1TQFG1A368JNX)

This replaces the "Open book" look of 2026-12-28 for all roles. The colours of the faculty's seal and the font stay.

- Pages are white. A soft blue fill marks what can be tapped or belongs together, in place of white boxes on a blue page.
- The faculty blue fills the header of the main pages only: a home, a patient, a case, the diagnosis and the login. Every other page has a
  white header. The edge of book pages under the header is gone.
- Rows of a list stand straight on the page. Main buttons are 56 pixels high.
- A patient's medical alerts are one red line on every patient page. A tap shows them in full.
- The diagnosis opens on a checklist of its seven parts, with one button for the next one (T-B6QBFGDVGWDF2). It replaces the menu of steps
  and the review page. The supervisor is chosen there once every part is done.
- The medical history asks one question at a time, and the mouth and gums go area by area and tooth by tooth. What must be answered did not
  change.
- Notifications and the account are two icons in the header of the first page, for every role, and no longer tabs. The bar at the bottom
  shows only on the tabs' own pages (T-EE6XX5MTFHJY7).
- The student's home shows what needs the student: the chair, returned work, and what waits for the supervisor. The latest notifications are
  only behind their icon. A student with one work card sees it at once, and the grades are in the case.
- The supervisor's review of a diagnosis shows first what needs attention: the answers that are not "no", the marked teeth and the areas
  that are not normal. One tap shows every answer and every area, and the teeth open in 3D, to look at only (T-0S8WNC457QJKD).
- Clinic today shows one session at a time, chair by chair, in place of the table of chairs and sessions.
- Maintenance starts its round from the main button of the first page, and a ticket on a chair's page opens with its history
  (T-16J7XK4FFPDXZ).

**Reason.** Hamza found the app crowded for people who are not technical, and approved a clickable prototype of the student's screens on
31 December. The same look for every role was his request.

## 2026-12-31 — The tooth letters E, U and P mean what the paper F1 says (T-BK0VYWWDRZJW7)

The first default list, still marked "to confirm with the clinic", gave three letters another meaning than the paper form
M-09-Den-F1. The form decides:

| Letter | First default | Paper F1, and from now on |
| --- | --- | --- |
| E | Extraction indicated (قلع مستطب) | Root canal treated (معالج لبياً) |
| U | Unerupted (غير بازغ) | Impacted (منطمر) |
| P | Pontic (دعامة جسر) | Primary tooth (لبني) |

A new database gets them from the seed. In a database that already has the list, migration `setup.0005` corrects a letter only if its
first default was never changed in the dashboard, and phones load the list again. The other seven letters already agree.

**Reason.** Students learn the letters from the paper form, so they would have recorded "extraction indicated" for a tooth with a
root canal treatment.

**Records already saved.** A tooth finding points to its letter, so an old finding with E, U or P now shows the new meaning. Before
an update of a server with real diagnoses, look for findings with these letters and check them with the student or supervisor. There
were none in the development database we looked at.

## 2027-01-02 — The mouth and the gums are examined in 3D (T-EGQRQ88WBV4W4)

- **Mouth:** the soft tissue part of the diagnosis shows an open mouth that turns to each area. The area on the page is blue and an area with a
  finding is red; a tap on another area opens it. The tongue lifts for the floor of the mouth and is pressed down for the throat.
- **Gums:** the calculus and plaque part shows the tooth in its gum, from the surface that is scored, covered as far as its scores say.
- **API:** each soft tissue site has an `area`, its place on the model (`SoftTissueSite` in `docs/openapi.yaml`). The sites stay a list of the
  dashboard: a new or renamed site is "not on the model" until its place is chosen there. Migration `setup.0006` fills it for the default sites.
- **Loading:** the web app fetches the 3D engine when a diagnosis or its review is opened, not before the login.
- Where a phone cannot draw 3D, and for a screen reader on the teeth, the pages work as before without the model.

**Reason.** Hamza asked for the three examinations of F1 in 3D. The engine made the first opening of the web app slower for everyone.

**To be confirmed by the clinic.** The inside of the lips is counted with the lips, and the fold beside the gums with the cheeks.
