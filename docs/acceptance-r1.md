# SPU Dental Clinic System — Release 1 Acceptance Script

Dec 10, 2026 · P3.2

This script runs every Release 1 user story end to end on staging, in the mobile app and the
web dashboard, with the demo users. Each story is accepted when every expected result below
passes. The expected results are the acceptance criteria of [SRS.md](SRS.md) section 7; the
requirement IDs they cover are listed with each story. Release 1 scope is in
[build-prompts.md](build-prompts.md) section 1.

Running the script and recording the results is P3.2c. Every failure becomes its own issue with
the steps to reproduce, and is fixed on its own branch.

## Stories in this script

| Story | Title (SRS section 7) | Covers |
| --- | --- | --- |
| US-01 | Set up a clinic with its chairs and sessions | DB-04 |
| US-02 | Define a course with its case requirements and steps | DB-04, DB-05 |
| US-03 | Import students from Excel | DB-03 |
| US-04 | Log in once and land in my own interface | ST-01, SYS-01, SYS-07, DB-21 |
| US-07 | Grade work from photos on my phone (clinical steps only) | SV-07, SYS-03 |
| US-08 | See my progress on each work card | ST-07, ST-08 |
| US-09 | Register a patient once | DB-08, DB-09, DB-20 |
| US-10 | Give a waiting patient to a student for diagnosis | SV-03 |
| US-11 | Fill the diagnosis on my phone | ST-05 |
| US-12 | See the patient's medical risks clearly | ST-03, ST-04 |
| US-13 | Approve or return a diagnosis | SV-04, SYS-05 |
| US-14 | Refer plan items to departments | SV-05 |
| US-15 | Accept a referral and assign the patient to a student | SV-06 |
| US-16 | Close the referral by closing the last step | SV-08 |
| US-17 | Move a patient to another student | SV-09 |
| US-18 | Do the morning round quickly | MT-03 |
| US-19 | Follow a fault ticket until it is repaired | MT-04, MT-05, MT-06 |
| US-20 | Distribute students to chairs | DB-12 |
| US-21 | Mark attendance on the chair grid | SV-11 |
| US-22 | Daily reports without paper (F6/F18 and F8 only) | DB-15 |
| US-24 | Be told when something needs me | SYS-03, ST-14, SV-14 |
| US-25 | See every clinic's chairs live | DB-22, DB-24 |
| US-26 | Give a free chair to a student when they start work | SV-15, BR-15 |
| US-27 | X-ray sensor images on the phones of the clinic | DB-25, ST-16, SV-16, BR-16 |

**Not in this script (deferred, build-prompts section 1):** US-05 and US-06 (labs), US-23 (case
finder, SV-10). US-07 is run on Endodontics clinical steps instead of lab work. US-22 is run for
the F6/F18 and F8 reports only: the F9 lab report and PDF export (SYS-08) are deferred, so the
reports are checked on screen and as Excel exports.

**US-27** is not yet in SRS section 7 on `main`: it was added with P1.13 (the X-ray sensor
bridge, project-status.md section 3, 7 Dec 2026), which brings SRS version 1.3. Its expected
result below is taken from the P1.13 and P2.10 descriptions; replace it with the SRS 1.3 text
when P1.13 is merged.

---

## 1. Preparing staging

| Item | Value |
| --- | --- |
| Staging dashboard URL | To be confirmed (P3.1). Written below as `<staging>`, for example `<staging>/dashboard/` |
| Staging Android build pointing to staging, and the iPhone web app at `<staging>/app/` | To be confirmed (P3.1, step 5; T-BWF811EGP9SXY) |
| Phones used for the test | To be confirmed: at least one Android phone (8.0 or later) and one iPhone (iOS 16.4 or later, with the web app added to the Home Screen from Safari), NFR-11 |
| Push notifications on staging (Firebase service account mounted into `worker`) | To be confirmed |
| A clinic PC running Nanopix Bridge, its number, pairing code and upload key (US-27 only) | To be confirmed |

1. Make sure the latest `main` is deployed to staging and `<staging>/health/` returns 200 over
   HTTPS.
2. Load the demo data on the staging server (the same command as `make seed-demo` in
   development; `DEMO_DATA_ALLOWED` is on in staging):

   ```bash
   python manage.py seed_demo
   ```

   The exact command on the staging server (container name, compose file) is in
   `deploy/README.md` once P3.1 is merged. To be confirmed.
3. `seed_demo` is dated today and safe to run again. Run it on the morning of the test day, so
   that the queue, rounds, tickets and chair distribution are for that day. It loads:
   - the default setup: the Oral Diagnosis and Endodontics departments, a diagnosis clinic
     (clinic 1) and an Endodontics clinic (clinic 2) with 12 chairs each, labelled A1 to C4 on a
     floor plan, 5 sessions a day, the current term, the Diagnosis course (clinic 1) and the
     Endodontics course (clinic 2, 1 student per chair, 7 steps in order, graded 0–100);
   - one user per role and 20 students (below);
   - 30 patients with Arabic names: registered only, waiting in the queue, assigned, and with
     diagnoses in draft, submitted, returned and approved;
   - referrals sent, accepted, rejected and assigned; Endodontics cases with steps pending,
     submitted, returned and approved (with photos and X-rays), and two completed cases;
   - the suggested chair distribution for the coming 7 days;
   - today's rounds with faults, tickets open, in progress and resolved, one chair out of
     service;
   - live chair board access granted by `demo_dean` to `demo_management`.
4. Sessions and "now" are Damascus time. Stories that seat a student (US-25, US-26, US-27) must
   be run during a session.
5. Some stories change the demo data (a new clinic, a course, a grant, a round). To start
   again from a clean state, reset the staging database and run `seed_demo` again. How to reset
   staging: to be confirmed (P3.1 runbook).

### Demo users

Every demo user's password is `Spu-Demo-2026`. These users and this password exist only in
development and staging; `seed_demo` refuses to run under the production settings.

| User | Role | Where they log in |
| --- | --- | --- |
| `demo_dean` | Dean (every right of the super admin, plus board access and the dean role) | Dashboard only |
| `demo_super_admin` | Super admin | Dashboard |
| `demo_management` | Management (read-only; has live board access from the seed) | Dashboard |
| `demo_reception` | Reception | Dashboard (Patients only) |
| `demo_supervisor` | Supervisor of the diagnosis clinic (clinic 1) | App and dashboard |
| `demo_supervisor_endo` | Supervisor of the Endodontics clinic (clinic 2) | App and dashboard |
| `demo_student`, `demo_student_01` to `demo_student_20` | Student (the 20 numbered students are enrolled in the Diagnosis and Endodontics courses) | App only |
| `demo_technician` | Technician | App only |

### Where things are

| What | Where |
| --- | --- |
| Dashboard | `<staging>/dashboard/` |
| Users | `<staging>/dashboard/accounts/user/` |
| Facilities → Clinics, Chairs, Sessions | `<staging>/dashboard/setup/clinic/`, `/setup/chair/`, `/setup/session/` |
| Academic setup → Courses | `<staging>/dashboard/academics/course/` |
| Import students and enrollments | `<staging>/dashboard/academics/enrollment/import/` |
| Patients, Diagnosis queue | `<staging>/dashboard/patients/patient/`, `/patients/diagnosisqueueentry/` |
| Diagnoses, Diagnoses to approve | `<staging>/dashboard/diagnosis/diagnosis/`, `/diagnosis/submitteddiagnosis/` |
| Referral board | `<staging>/dashboard/referrals/referral/` |
| Chair distribution, Attendance | `<staging>/dashboard/scheduling/chairassignment/planner/`, `/scheduling/chairassignment/attendance/` |
| Chair status board, Tickets, Rounds | `<staging>/dashboard/maintenance/ticket/board/`, `/maintenance/ticket/`, `/maintenance/round/` |
| Reports: F8, F6/F18 | `<staging>/dashboard/reports/daily-clinic/`, `/reports/chair-status/` |
| Live chair board | `<staging>/dashboard/live-chairs/` |
| Audit log | `<staging>/dashboard/core/auditlog/` (sidebar **Users → Audit log**, super admin and dean) |
| Mobile app | The staging build (to be confirmed), three interfaces: Student, Supervisor, Maintenance |

Each dashboard role's menus are listed in [dashboard-checklist.md](dashboard-checklist.md).

---

## 2. Measured targets

Measure each with a stopwatch on a real phone on the clinic Wi-Fi, and write the measured value
in the results table.

| Target | Requirement | How to measure | Pass |
| --- | --- | --- | --- |
| Normal step approval in 2 taps | SV-07, NFR-08, US-07 | Open a submitted step as a supervisor; count the taps to enter a grade and approve | 2 taps after the step is open |
| Round of 20 chairs "All OK" | MT-03, NFR-08, US-18 | Start the stopwatch when the round screen opens for a clinic of 20 chairs; stop when the round is saved | Under 1 minute |
| Seated chair on the live board | DB-22, US-25 | Start when the supervisor taps to seat a student in the app; stop when the chair turns busy on the dean's board | Within 15 seconds |
| Notification after a grade | SYS-03, US-07 | Start when the supervisor approves or returns; stop when the student sees the notification | Within 1 minute |
| Arabic, right to left, on every screen | SYS-07, NFR-09, US-04 | Open every app screen and every dashboard screen used in this script in Arabic; check text, alignment, icons, dates (day/month/year) and numbers. Then switch to English and back | Every screen in Arabic, right to left, by default; nothing left in English |

---

## 3. Results

Fill one row per story. Write the measured value for the stories with a target. Link the issue
for every failure.

| Story | Tester | Date | Pass / fail | Measured | Issue |
| --- | --- | --- | --- | --- | --- |
| US-01 | | | | | |
| US-02 | | | | | |
| US-03 | | | | | |
| US-04 | | | | | |
| US-07 | | | | | |
| US-08 | | | | | |
| US-09 | | | | | |
| US-10 | | | | | |
| US-11 | | | | | |
| US-12 | | | | | |
| US-13 | | | | | |
| US-14 | | | | | |
| US-15 | | | | | |
| US-16 | | | | | |
| US-17 | | | | | |
| US-18 | | | | | |
| US-19 | | | | | |
| US-20 | | | | | |
| US-21 | | | | | |
| US-22 | | | | | |
| US-24 | | | | | |
| US-25 | | | | | |
| US-26 | | | | | |
| US-27 | | | | | |
| Arabic RTL, app | | | | | |
| Arabic RTL, dashboard | | | | | |

---

## 4. Stories

### 4.1 Foundation

#### US-01 — Set up a clinic with its chairs and sessions

*As the super admin, I want to set up a clinic with its chairs and sessions, so that the system
matches the real faculty.* Covers DB-04.

- **Log in as:** `demo_super_admin` (dashboard); `demo_technician` (app) for the round check.
- **Where:** Dashboard → Facilities → Clinics, Chairs, Sessions; Scheduling → Chair
  distribution; app → Maintenance → Round.

Steps:

1. In **Facilities → Clinics**, add clinic 5: type treatment, the Endodontics department,
   building and floor, active.
2. In **Facilities → Chairs**, add 12 chairs to clinic 5, all in service.
3. In **Facilities → Sessions**, add 5 sessions for clinic 5 (or its clinic type) with start
   and end times and an order.
4. In **Academic setup → Courses**, add clinic 5 to the clinics of the Endodontics course, so
   it can be planned.
5. In **Scheduling → Chair distribution**, pick clinic 5, the Endodontics course and next week.
   Check that the 12 chairs and the 5 sessions appear.
6. In the app as `demo_technician`, open the round screen and pick clinic 5. Check that the 12
   chairs appear.
7. Back in the dashboard, deactivate one chair of clinic 5. Open the chair distribution again,
   and the round screen again.
8. Open the deactivated chair's record (or its history).

Expected result:

- Clinic 5 with 12 chairs and 5 sessions is saved.
- The chairs appear in distribution and in rounds.
- The deactivated chair is no longer offered in a new distribution, and its history is kept
  (the chair and its past records are still there, inactive, not deleted).

#### US-02 — Define a course with its case requirements and steps

*As the super admin, I want to define a course with its case requirements and steps, so that
work cards follow the course rules.* Covers DB-04, DB-05.

- **Log in as:** `demo_super_admin` (dashboard); `demo_student_20` (app).
- **Where:** Dashboard → Academic setup → Courses, Grading schemes, Enrollments; app → Student →
  Work cards.

Steps:

1. In **Academic setup → Grading schemes**, check there is a numeric 0–100 scheme (the seed
   loads one); otherwise add it.
2. In **Academic setup → Courses**, add a clinical course in the current term, run in clinic 2,
   with the 0–100 grading scheme.
3. Add 2 case requirements to the course, each with a case type and a required count (for
   example 3 and 2).
4. Add 4 step templates in order.
5. In **Academic setup → Enrollments**, enrol `demo_student_20` in the new course for the
   current term.
6. In the app as `demo_student_20`, open **Work cards**.

Expected result:

- The course is saved with its 2 case types, the required count of each, 4 steps and the 0–100
  grading type.
- `demo_student_20` has a work card for the new course showing 0 of the required count for each
  case type.

#### US-03 — Import students from Excel

*As the super admin, I want to import students from Excel, so that I don't type them by hand.*
Covers DB-03.

- **Log in as:** `demo_super_admin` (dashboard).
- **Where:** `<staging>/dashboard/academics/enrollment/import/`.

Before the test: download the students and enrollments templates from the import page and fill
a students file with 200 rows (university ID, full name AR, full name EN, mobile, study year)
and an enrollments file for them (university ID, course code, term). Add at least one row with
no university ID and one enrollment row with an unknown course code. Where the test files are
kept: to be confirmed.

Steps:

1. Import the students file. Time it from pressing import to the report.
2. Import the enrollments file.
3. Read the validation report.
4. Import the same two files again.
5. In **Users**, search for the imported students.

Expected result:

- The 200-row file imports in under 1 minute.
- The row with no university ID and the row with an unknown course are listed with the reason
  and not imported.
- Importing the same file again creates no duplicates.
- An imported student can log in to the app with their university ID and the temporary
  password shown once in the import report.

#### US-04 — Log in once and land in my own interface

*As any user, I want to log in once and land in my own interface.* Covers ST-01, SYS-01,
SYS-07, DB-21.

- **Log in as:** `demo_student_01`, `demo_supervisor`, `demo_technician` (app);
  `demo_reception`, `demo_supervisor`, `demo_student_01`, `demo_technician` (dashboard); a user
  with two app roles (below).
- **Where:** app login screen; `<staging>/dashboard/`.

Before the test: as `demo_super_admin`, in **Users**, create a user with both the supervisor
and the technician roles (or give a second role to a demo user and note it), with the demo
password.

Steps:

1. On a phone set to Arabic, open the app and log in as `demo_student_01`. Change the password
   if the app asks (first login), then log out.
2. Log in as `demo_supervisor`, then as `demo_technician`, logging out each time.
3. Log in as the two-role user.
4. Log in as `demo_reception` in the app.
5. In a browser, open `<staging>/dashboard/` and log in as `demo_reception`, then as
   `demo_supervisor`. Look at the sidebar of each.
6. Try to log in to the dashboard as `demo_student_01` and as `demo_technician`.
7. In the app, enter a wrong password 5 times for one test user, then the right one.
8. Close and reopen the app as a logged-in user.

Expected result:

- The student lands in the Student interface, the supervisor in the Supervisor interface, the
  technician in Maintenance.
- The user with two roles chooses one.
- Reception (and the other dashboard-only roles) are told to use the dashboard.
- Reception and supervisors log in to the dashboard and see only their own menus
  ([dashboard-checklist.md](dashboard-checklist.md)); students and technicians cannot log in
  to the dashboard.
- After 5 failed attempts the account is locked for 15 minutes, with the remaining time shown.
- The user stays logged in after reopening the app.
- Every screen is in Arabic, right to left, by default.

### 4.2 Grading clinical work

#### US-07 — Grade work from photos on my phone (clinical)

*As a supervisor, I want to grade work from photos on my phone.* Covers SV-07, SYS-03. Release 1
runs this on the Endodontics clinical steps; lab work is deferred.

- **Log in as:** `demo_supervisor_endo` (app); the student whose step is submitted (from the
  seed, see the step's case), on a second phone; `demo_supervisor` (app) for the scope check.
- **Where:** app → Supervisor → Approvals; app → Student → Notifications.

Steps:

1. As `demo_supervisor_endo`, open **Approvals**. Note the steps listed.
2. As `demo_supervisor`, open **Approvals**. Note the steps listed.
3. As `demo_supervisor_endo`, open a submitted step. Look at its photos and X-rays (full screen,
   zoom) and the student's note.
4. Enter a grade and approve. Count the taps from the open step to the approval.
5. Open another submitted step and try to return it without a comment. Then add a comment and
   return it.
6. On the student's phone, open **Notifications**. Time from the approval or return to the
   notification.

Expected result:

- The queue lists waiting steps for the supervisor's own courses only (`demo_supervisor` does
  not see the Endodontics steps).
- An approval with a grade takes 2 taps after opening.
- A return needs a comment.
- The student is notified within 1 minute.

#### US-08 — See my progress on each work card

*As a student, I want to see my progress on each work card.* Covers ST-07, ST-08.

- **Log in as:** a student with a completed Endodontics case from the seed, and one with a case
  still in progress (find them on the dashboard under Clinical → Work cards as
  `demo_super_admin`).
- **Where:** app → Student → Work cards → Work card → Case.

Steps:

1. Open **Work cards**. Note done / required for the Endodontics card.
2. Open the card. Look at each case type and the grades.
3. Open a case in progress. Look at its steps, status, grade and supervisor.
4. As `demo_supervisor_endo`, approve the next step of that case but not the last one. Reopen
   the card.
5. Approve the last step and confirm the case complete (as in US-16). Reopen the card.

Expected result:

- The card shows each case type as done / required, plus the grades.
- The case view shows the patient, tooth, case type and the steps with status, grade and
  supervisor.
- A case counts as done only when its last step is approved (the count does not change at
  step 4, and goes up by one at step 5).

### 4.3 Patients and diagnosis

#### US-09 — Register a patient once

*As reception, I want to register a patient once.* Covers DB-08, DB-09, DB-20.

- **Log in as:** `demo_reception` (dashboard).
- **Where:** `<staging>/dashboard/patients/patient/`, `/patients/diagnosisqueueentry/`.

Steps:

1. Register a new patient: full name, national ID, date of birth, sex, job, phone, address.
   Save, and note the file number.
2. Register another patient with the same national ID.
3. Register another patient with a new national ID but the same name and phone as step 1.
4. Search for the patient from step 1 by file number, national ID, name and phone.
5. Edit the patient's phone. Look at the change history.
6. From the patient's page, **Send to diagnosis clinic** (clinic 1).
7. Open **Diagnosis queue**.
8. Open a seeded patient who has a diagnosis, and try the clinical URLs (for example
   `<staging>/dashboard/diagnosis/diagnosis/`).

Expected result:

- The file number is generated (`YYYY-NNNNNN`) and unique.
- A matching national ID blocks saving; a matching name plus phone shows a warning and asks to
  confirm.
- Search finds the patient by each field; the edit is in the change history.
- The patient is in today's diagnosis queue with their status.
- Reception sees no clinical data: no diagnoses, steps, photos or grades, and clinical screens
  are refused.

#### US-10 — Give a waiting patient to a student for diagnosis

*As a supervisor, I want to give a waiting patient to a student for diagnosis.* Covers SV-03.

- **Log in as:** `demo_supervisor` (app); `demo_student_01` (app); `demo_supervisor_endo` (app)
  for the scope check.
- **Where:** app → Supervisor → Diagnosis queue; app → Student → My patients.

Steps:

1. As `demo_supervisor`, open the **Diagnosis queue**.
2. As `demo_supervisor_endo`, open the **Diagnosis queue**.
3. As `demo_supervisor`, assign the patient registered in US-09 (or a seeded waiting patient) to
   `demo_student_01`.
4. As `demo_student_01`, open **My patients**.

Expected result:

- The queue shows the patients waiting in the supervisor's diagnosis clinics only
  (`demo_supervisor_endo` does not see clinic 1's queue).
- After assignment, the patient appears in `demo_student_01`'s "My patients" list.

#### US-11 — Fill the diagnosis on my phone

*As a student, I want to fill the diagnosis on my phone.* Covers ST-05.

- **Log in as:** `demo_student_01` (app).
- **Where:** app → Student → My patients → patient → New diagnosis (the 8-step wizard).

Steps:

1. Start a diagnosis for the patient assigned in US-10.
2. Go through every step: complaint; medical history; dental chart; soft tissue sites;
   calculus and plaque indices; X-ray findings with images; diagnosis; treatment plan items
   (treatment type, teeth); review.
3. On the dental chart, tap a tooth and pick two codes for it.
4. In the indices, try a score outside the configured range (0–3).
5. Add an X-ray image (from the gallery, or from the sensor bridge if US-27 is ready).
6. Without submitting, close the app completely. Turn on airplane mode and reopen the app, then
   the draft. Turn the network back on.
7. Submit the diagnosis to `demo_supervisor`.

Expected result:

- All F1 sections are present.
- Tapping a tooth opens its codes, and several codes per tooth are allowed.
- Index scores accept only the configured range.
- The draft survives closing the app (offline too) and syncs when the network returns.
- The diagnosis is submitted and waits for the supervisor.

#### US-12 — See the patient's medical risks clearly

*As a student, I want the patient's medical risks shown clearly.* Covers ST-03, ST-04.

- **Log in as:** `demo_student_01` (app).
- **Where:** app → Student → My patients → patient (every screen of that patient).

Steps:

1. In the diagnosis of US-11 (or a new draft), answer "yes" to a medical history item flagged as
   an alert (for example anticoagulants or allergy). Save.
2. Open **My patients**.
3. Open the patient record, the diagnosis, and (for a patient with a case) the case and step
   screens.

Expected result:

- Patients with medical alerts are listed first in "My patients".
- The alert shows as a red banner on every screen of that patient.

#### US-13 — Approve or return a diagnosis

*As a supervisor, I want to approve or return a diagnosis.* Covers SV-04, SYS-05.

- **Log in as:** `demo_supervisor` (app and dashboard); `demo_student_01` (app);
  `demo_super_admin` (dashboard) for the audit log.
- **Where:** app → Supervisor → Approvals → diagnosis; dashboard → Approvals → Diagnoses to
  approve; Audit log.

Steps:

1. As `demo_supervisor`, open the diagnosis submitted in US-11. Read every section, the dental
   chart and the X-rays full screen.
2. Try to return it without a comment, then return it with a comment.
3. As `demo_student_01`, open the returned diagnosis. Read the comment, change something and
   resubmit.
4. As `demo_supervisor`, approve it (in the app, or in the dashboard under **Approvals →
   Diagnoses to approve**).
5. As `demo_student_01`, try to edit the approved diagnosis.
6. As `demo_super_admin`, open the **Audit log** filtered by the diagnosis.

Expected result:

- A return needs a comment and sends the diagnosis back to the student as editable.
- Approval locks it: the student can no longer change it (a change starts a new version, and
  the history is kept).
- Both actions are logged with the supervisor's name and the time.

#### US-14 — Refer plan items to departments

*As a supervisor, I want to refer plan items to departments.* Covers SV-05.

- **Log in as:** `demo_supervisor` (app); `demo_supervisor_endo` (app and dashboard).
- **Where:** app → Supervisor → approved diagnosis → Create referral; app → Referrals inbox;
  dashboard → Clinical → Referral board.

Steps:

1. As `demo_supervisor`, open a diagnosis that is not approved (a seeded draft or submitted
   one) and look for **Create referral**.
2. Open the diagnosis approved in US-13. Create a referral of one Endodontics plan item to
   clinic 2, with a procedure and a note.
3. Create another referral from the same diagnosis and try to pick the same plan item.
4. At once, as `demo_supervisor_endo`, open the **Referrals** inbox in the app and the
   **Referral board** in the dashboard.

Expected result:

- Only items of an approved diagnosis can be referred.
- Each item can be in only one open referral (the item already referred cannot be picked).
- The receiving clinic sees the referral at once, in the inbox and on the board, with its
  status and age.

### 4.4 Clinical cards and maintenance

#### US-15 — Accept a referral and assign the patient to a student

*As a supervisor in a department clinic, I want to accept a referral and assign the patient to a
student.* Covers SV-06.

- **Log in as:** `demo_supervisor_endo` (app); the chosen student, for example
  `demo_student_02` (app).
- **Where:** app → Supervisor → Referrals inbox; app → Student → Work cards.

Steps:

1. As `demo_supervisor_endo`, open the referral from US-14 and accept it.
2. Open another seeded new referral and reject it without a reason, then with a reason.
3. On the accepted referral, choose **Assign**. Look at the students offered and their
   progress.
4. Assign it to `demo_student_02`.
5. As `demo_student_02`, open **Work cards** → Endodontics.

Expected result:

- A rejection needs a reason.
- Only eligible students are offered (enrolled in a course run in this clinic this term), with
  their progress shown.
- The case appears on the student's clinical work card with the patient, tooth and case type
  filled in.

#### US-16 — Close the referral by closing the last step

*As a supervisor, I want closing the last step to close the referral.* Covers SV-08.

- **Log in as:** a student with a seeded Endodontics case whose last step is submitted (or
  `demo_student_02` after submitting every step of the US-15 case); `demo_supervisor_endo`
  (app); `demo_supervisor` (app) for the notification.
- **Where:** app → Supervisor → Approvals → step; Case → Confirm case complete; dashboard →
  Referral board.

Steps:

1. As `demo_supervisor_endo`, approve the last step of the case with a grade.
2. Choose **Confirm case complete**.
3. Open the Referral board and the patient's plan.
4. As `demo_supervisor` (the referring clinic), open **Notifications**.

Expected result:

- **Confirm case complete** shows only when every step is approved.
- Approving the last step and confirming completion marks the case done, the referral
  completed and the plan item done.
- The referring clinic is notified.

#### US-17 — Move a patient to another student

*As a supervisor, I want to move a patient to another student.* Covers SV-09.

- **Log in as:** `demo_supervisor_endo` (app); the old student, for example `demo_student_02`,
  and the new student, for example `demo_student_03` (app).
- **Where:** app → Supervisor → patient → Transfer; app → Student → Work cards.

Steps:

1. Make sure the old student has a case with at least one approved step and some steps not yet
   done (for example the US-15 case after one approved step).
2. As `demo_supervisor_endo`, transfer the patient to `demo_student_03`, first without a reason,
   then with a reason.
3. As `demo_student_03`, open **Work cards** and **My patients**.
4. As `demo_student_02`, open **Work cards** and **My patients**.
5. In the dashboard, open the patient's record and look at the transfer.

Expected result:

- A transfer needs a reason.
- The open cases move to the new student's card.
- The completed steps stay credited to the old student, and the old student no longer has
  access to the patient's open cases.
- The reason and the date are recorded.

#### US-18 — Do the morning round quickly

*As a technician, I want to do the morning round quickly.* Covers MT-03.

- **Log in as:** `demo_technician` (app).
- **Where:** app → Maintenance → Round.

Before the test: the seed clinics have 12 chairs. For the 1-minute target, use a clinic with
20 chairs in service: as `demo_super_admin`, add 8 chairs to clinic 5 from US-01 (or another
clinic with no round today). Today's rounds of clinics 1 and 2 are already made by the seed.

Steps:

1. Open the round screen, pick the 20-chair clinic and the morning round. Start the stopwatch.
2. Tap **All OK** and submit. Stop the stopwatch.
3. Open the morning round of the same clinic again and try to submit it.
4. Open the afternoon round of the same clinic, mark one check failed without a note, then
   with a note (and an optional photo), and submit.

Expected result:

- Marking 20 chairs "All OK" takes under 1 minute.
- Only one round per clinic, round type and day is allowed: the second morning round shows a
  clear "already submitted" message.
- A fault requires a note.

#### US-19 — Follow a fault ticket until it is repaired

*As a technician, I want a fault to become a ticket that I follow until it is repaired.* Covers
MT-04, MT-05, MT-06.

- **Log in as:** `demo_technician` (app); `demo_super_admin` or `demo_dean` (dashboard).
- **Where:** app → Maintenance → Tickets → ticket; dashboard → Maintenance → Chair status board,
  Tickets; Live chair board.

Steps:

1. Open the ticket created by the failed check in US-18 (step 4). Check it is linked to the
   chair and the round.
2. Report another fault on a chair with a category that blocks the chair (**Lists → Fault
   categories** shows which).
3. On the dashboard, open the **Chair status board** and the **Live chair board**. Look at that
   chair.
4. Back in the app, start the ticket, mark it external with a note, then resolve it with a
   repair note and photos.
5. Look at the chair on both boards again, and the ticket's history.
6. Set another chair out of service by hand without a reason, then with a reason; then back in
   service.

Expected result:

- The ticket is created from the failed check.
- A blocking category takes the chair out of service (on both boards, with the fault as the
  reason).
- Resolving it puts the chair back in service and records who fixed it and how (internal or
  external, repair notes and photos).
- A manual status change needs a reason.

#### US-20 — Distribute students to chairs

*As the super admin, I want to distribute students to chairs.* Covers DB-12.

- **Log in as:** `demo_super_admin` (dashboard); `demo_student_04` (app) to check the schedule.
- **Where:** `<staging>/dashboard/scheduling/chairassignment/planner/`; app → Student → My
  schedule.

Steps:

1. Make sure clinic 2 has one chair out of service (the seed has one; or set one by hand).
2. In **Chair distribution**, pick clinic 2, the Endodontics course and a date range of the next
   week. Press **Auto-suggest**.
3. Look at the suggested plan: students per chair and the out-of-service chair.
4. Change one student with the selects and **Save**.
5. Reopen the same clinic, course and dates.
6. As `demo_student_04`, open **My schedule**.

Expected result:

- The suggestion fills each chair with up to the course's students per chair (1 for
  Endodontics) and never uses out-of-service chairs. Students planned in clinic 1 at the same
  hours are left out, so some chairs can stay empty.
- Changes are saved per date and session, and are there when the plan is reopened.
- The student's schedule shows their chairs and sessions for the coming days.

#### US-21 — Mark attendance on the chair grid

*As a supervisor, I want to mark attendance on the chair grid.* Covers SV-11.

- **Log in as:** `demo_supervisor_endo` (app and dashboard); `demo_management` (dashboard) for
  the report.
- **Where:** app → Supervisor → Clinic today; dashboard → Scheduling → Attendance; Reports →
  Daily clinic (F8).

Steps:

1. As `demo_supervisor_endo`, open **Clinic today** for clinic 2 and today. Look at the chair ×
   session grid.
2. Mark each student of one session present or absent (bulk), and mark one student absent.
3. Move one student to another free chair for a session.
4. In the dashboard, open **Scheduling → Attendance** for clinic 2 and today. Mark another
   session there.
5. As `demo_management`, open the daily clinic report (F8) for clinic 2 and today.

Expected result:

- Each student in each session is marked present or absent; out-of-service chairs are shown and
  cannot be used.
- The daily clinic report (F8) shows the attendance.

### 4.5 Reports and notifications

#### US-22 — Daily reports without paper (F6/F18 and F8)

*As management, I want the daily reports without paper.* Covers DB-15. Release 1: F6/F18 and
F8; the F9 lab report and PDF export are deferred.

- **Log in as:** `demo_management` (dashboard); `demo_supervisor` (dashboard) for the scope
  check.
- **Where:** `<staging>/dashboard/reports/daily-clinic/`, `/reports/chair-status/`.

Steps:

1. As `demo_management`, open the **Daily clinic** report (F8). Pick clinic 2 and today, then
   clinic 1 and yesterday.
2. Press **Export to Excel** and open the file.
3. Open the **Chair status** report (F6/F18) for clinic 2 and today, then export it to Excel.
4. As `demo_supervisor`, open both reports. Try clinic 2 (not in their scope) by changing the
   URL.

Expected result:

- F6/F18 and F8 are available per clinic and date, as on-screen tables and as Excel exports
  with the same rows.
- A supervisor sees only the clinics they work in; another clinic by URL is refused.

#### US-24 — Be told when something needs me

*As any user, I want to be told when something needs me.* Covers SYS-03, ST-14, SV-14.

- **Log in as:** the students, supervisors and technician of the stories above, on phones.
- **Where:** app → Notifications (each interface); app home screen (unread count).

Check each event of SYS-03 during the run above, and write it down here:

| Event | Created in | Recipient checks |
| --- | --- | --- |
| Diagnosis submitted / approved / returned | US-11, US-13 | `demo_supervisor` / `demo_student_01` |
| Step submitted / approved / returned | US-07, US-16 | `demo_supervisor_endo` / the student |
| Referral received / accepted / rejected / completed | US-14, US-15, US-16 | `demo_supervisor_endo` / `demo_supervisor` |
| Patient assigned / transferred | US-10, US-15, US-17 | the students |
| Ticket opened / resolved | US-18, US-19 | `demo_technician` |

Steps:

1. Before each event, note the unread count on the recipient's home screen.
2. After the event, check the count went up and the notification is in **Notifications**, in
   the recipient's language.
3. Tap the notification.
4. Where push is set up on staging (to be confirmed), check the push arrives and tapping it opens
   the same item.

Expected result:

- Every event in SYS-03 creates an in-app notification.
- Tapping it opens the item.
- The unread count shows on the home screen, and goes down when the notification is read.

### 4.6 Live chairs

#### US-25 — See every clinic's chairs live

*As the dean, I want to see every clinic's chairs live, so that I know which are free, busy or
broken without walking through the clinics.* Covers DB-22, DB-24.

- **Log in as:** `demo_dean` (dashboard); `demo_super_admin` (dashboard, no grant at the start);
  `demo_supervisor_endo` (app) to seat a student.
- **Where:** `<staging>/dashboard/live-chairs/`; Live chairs → Board access; app → Supervisor →
  Chairs now.

Run during a session.

Steps:

1. As `demo_dean`, open the **Live chair board** (full screen on a second screen if possible).
   Look at each clinic: floor plan, chair labels, states, counts per state.
2. As `demo_supervisor_endo` in the app, seat a student at a free chair of clinic 2 (as in
   US-26). Start the stopwatch on the tap; stop it when the chair turns busy on the board.
3. Look at the busy chair: students and since when.
4. Look at the out-of-service chair (from the seed or US-19): its reason.
5. As `demo_super_admin`, open `<staging>/dashboard/live-chairs/`.
6. As `demo_dean`, in **Live chairs → Board access**, grant access to `demo_super_admin`.
7. As `demo_super_admin`, open the board again. Then, as `demo_dean`, remove the grant.

Expected result:

- Each clinic shows its floor plan with named chairs, coloured and labelled by state
  (available, busy, reserved, out of service; closed outside sessions), and the counts per
  state.
- A chair a supervisor gives to a student shows as busy within 15 seconds.
- A chair taken out of service shows as out of service with its reason.
- A user without a grant cannot open the board; after the dean grants them access, they can.

#### US-26 — Give a free chair to a student when they start work

*As a supervisor, I want to give a free chair to a student when they start work.* Covers SV-15,
BR-15.

- **Log in as:** `demo_supervisor_endo` (app); `demo_supervisor` (app) for the scope check.
- **Where:** app → Supervisor → Chairs now.

Run during a session, and once outside a session (step 6).

Steps:

1. As `demo_supervisor_endo`, open **Chairs now** for clinic 2. Look at each chair's label,
   state, students and since when.
2. **Seat students**: pick 1 to 3 students (planned students first), then a chair. Try a busy
   chair and the out-of-service chair, then a free one.
3. Try to seat a student who is already seated.
4. **Free chair** on the chair just used.
5. As `demo_supervisor`, try to open **Chairs now** for clinic 2.
6. Outside a session (before the first or after the last one, or between sessions), try to seat a
   student.
7. Leave a chair busy until its session ends; reopen **Chairs now** after the end time.

Expected result:

- The clinic's chair table shows each chair's state.
- Only a free, in-service chair can be picked, during a session, in the supervisor's own
  clinics; busy, out-of-service and "already seated" are refused with a clear message.
- Freeing the chair, or the end of the session, makes it available again.

#### US-27 — X-ray sensor images on the phones of the clinic

*X-ray sensor images from Nanopix Bridge reach the phones of the students seated in that clinic
and the clinic's supervisors.* Covers DB-25, ST-16, SV-16, BR-16. SRS section 7 text to come
with SRS 1.3 (P1.13); the expected result below is from the P1.13 and P2.10 task descriptions.

- **Log in as:** `demo_super_admin` (dashboard); `demo_supervisor_endo` (app); a student seated
  at a chair of clinic 2 (app); an unseated student, `demo_reception` and `demo_technician` for
  the scope check.
- **Where:** dashboard → Facilities → Clinics → X-ray sensor; app → the X-ray step of the
  diagnosis wizard and the step submit screen.
- **Needs:** a clinic PC running Nanopix Bridge with the clinic's upload key and internet, with an
  image exported by Nanopix (to be confirmed); or the `curl` command in README.md. The phones may
  use any network, also mobile data.

Run during a session.

Steps:

1. As `demo_super_admin`, open clinic 2 → **X-ray sensor**, enter the bridge's number and
   pairing code, tick **Make a new upload key**, and save. Put the key shown into Nanopix Bridge on
   the PC. Look at the clinics list.
2. As `demo_supervisor_endo`, seat a student at a chair of clinic 2 (US-26).
3. As the seated student, open a step submit screen (or the X-ray step of a diagnosis), open the
   sensor image list, and attach the newest image as an X-ray. Submit.
4. As `demo_supervisor_endo`, open the sensor image list.
5. As an unseated student, as `demo_technician` and as `demo_reception` (API, or the app if it
   offers it), try to reach the sensor list.
6. Free the chair, then as the student open the sensor list again.

Expected result:

- The clinics list shows the sensor number but never the pairing code.
- The seated student and the clinic's supervisor see the image list newest first with previews,
  within 5 seconds of the export.
- The attached image shows on the step or diagnosis as an X-ray, once, also when it is attached
  twice.
- Unseated students see an empty list; technicians and reception are refused.
- After the chair is freed, the student's list empties by itself.
