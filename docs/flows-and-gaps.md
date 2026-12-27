# SPU Dental Clinic System: how each process works, and what to fix

Tested on 27 December 2026 · Release 1 (Diagnosis and Endodontics)

This document has two parts: how each role does its work today, step by step, and the gaps found
while testing it. Requirement IDs (DB-21, SV-05, BR-15 and so on) refer to [SRS.md](SRS.md).

## 1. Summary

**The main path works from start to finish.** A patient was registered, diagnosed, approved,
referred, accepted, treated through all 7 steps, graded, transferred to another student and
closed. The referral closed and the student's work card counted the case.

**It is not ready for real use yet.** G1 (student import), G2 (double booking) and G7 (overlapping
sessions) were solved on the day of the test. These come first now:

| | Gap | Why it matters |
| --- | --- | --- |
| G3 | After approving a diagnosis, the supervisor has no clear way to refer the patient | The patient's treatment stops there |
| G4 | A patient who leaves without being seen stays stuck in the queue | Reception can neither see them nor send them again |
| G5 | On a shared phone, the next user sees the previous user's name and number | Privacy. The fix is waiting in PR #85 |
| G6 | About 10 logins a minute are allowed per network address | A class logging in together on the clinic Wi-Fi would be blocked |

### How it was tested

| What | Result |
| --- | --- |
| Backend automated tests | 2,535 passed, 0 failed |
| Mobile automated tests | 1,580 passed, 1 failed. The failure is fixed on `main` by PR #87, where CI passes |
| Sensor bridge client tests | 43 passed |
| Live API and dashboard, every role, allowed and refused cases | Done on a separate copy with demo data |
| 26 dashboard pages opened with 5 different roles | Each role saw only what it should |
| Android phone in Arabic | Student, supervisor, technician, two-role user, management |
| API speed | Typical answer 29–59 ms, slowest 63 ms, with one user at a time |

The code tested was commit `d05ccc2`. `main` has since gained only PR #87 (sensor images in the
app). Section 5 lists what was **not** tested.

## 2. The whole journey

```mermaid
flowchart TD
    A[Super admin: clinics, courses, students, chairs] --> B[Reception: register the patient, send to the queue]
    B --> C[Diagnosis supervisor: assign to a student]
    C --> D[Student: fill the 8-step diagnosis, submit]
    D --> E{Supervisor reviews}
    E -- return with a comment --> D
    E -- approve --> F[Supervisor: refer the plan item]
    F --> G{Endodontics supervisor}
    G -- reject with a reason --> F
    G -- accept --> H[Assign to an eligible student]
    H --> I[Student: do each step, submit with photos]
    I --> J{Supervisor grades}
    J -- return --> I
    J -- approve, more steps left --> I
    J -- last step approved --> K[Supervisor: confirm the case is complete]
    K --> L[Referral closed, work card counts the case]
```

| Role | Works in | Main job |
| --- | --- | --- |
| Super admin | Dashboard | Setup, users, student import, chair distribution |
| Dean | Dashboard | Overview, live chair board, who may see the board, dean role |
| Management | Dashboard (read only) | Overview and reports |
| Reception | Dashboard | Register patients, send them to the queue |
| Supervisor | App, and part of the dashboard | Assign, review, grade, refer, seat students, attendance |
| Student | App | Diagnose, treat, submit work |
| Technician (chair maintenance) | App | Rounds and fault tickets |

"Chair manager" is not a single role. Chair work is split in three: the super admin plans who
sits where, the supervisor gives chairs during the session, and the technician keeps them working.

## 3. How each process is done

### 3.1 Super admin: setup

1. **Clinic**: add the clinic, its chairs and its session times. Tested with a 12-chair clinic.
2. **Course**: add the course, its required cases, the steps of each case and the grading type.
3. **Students**: upload the Excel file. Bad rows are listed with the reason. Each new student gets
   a one-time password, shown on the import's page until the administrator confirms they are saved,
   for 24 hours at most.
4. **Users**: create staff, give one or more roles, reset passwords.

Refused correctly: giving the dean role (only the dean can), and a session whose hours overlap another
one of the same clinic (G7, solved). Importing the same file twice creates no duplicates.

### 3.2 Super admin: distribute students to chairs

1. Open the planner, choose the clinic and the dates.
2. Press suggest. The system fills the chairs and skips those out of service.
3. Adjust if needed and save. Students see the result in "My schedule".

Gaps: G10.

### 3.3 Reception: receive a patient

1. Search by file number, national ID, name or phone.
2. If the patient is new, fill the form. The system gives a file number.
3. Send the patient to a diagnosis clinic's queue.

Refused correctly: a national ID that already exists, an empty form, a birth date in the future,
sending a patient who is already waiting. The same name and phone asks for confirmation first.
Reception sees no diagnoses, photos or grades.

Gaps: G4.

### 3.4 Supervisor (diagnosis clinic)

1. **Assign**: open the queue, pick the patient, search for the student, confirm.
2. **Review**: open the submitted diagnosis from "Waiting for approval". Medical alerts are at the top.
3. **Decide**: approve, or return with a comment.
4. **Refer**: from the approved diagnosis, choose the plan item and the clinic to send it to.

Refused correctly: assigning to someone who is not a student or not enrolled, assigning twice,
returning without a comment, reviewing another supervisor's work, referring before approval,
referring the same item twice. When two supervisors assign the same patient at the same moment,
only one succeeds.

Gaps: G3, G8, G12.

### 3.5 Student: diagnosis

1. Open the patient from "Patients", then "Start or continue the diagnosis".
2. Fill 8 steps: complaint, medical history, dental chart, soft tissue, gum indices, X-rays,
   diagnosis and plan, review.
3. Choose the supervisor and send.
4. If it is returned, read the comment, fix it and send again.

Works well: the draft saves by itself and was still there after the app was force-closed. A "yes"
to an alert question shows a red banner on every step at once. The diagnosis is locked while it
waits for review and after approval; a later change makes a new version.

Refused correctly: an empty complaint, unanswered history questions, no diagnosis text, no
treatment, no supervisor chosen, tooth numbers that do not exist.

Gaps: G9, G17.

### 3.6 Supervisor (endodontics): receive and assign

1. Open the referral inbox. Accept, or reject with a reason.
2. After accepting, choose a student. Only students enrolled in a course of this clinic are
   offered, with their progress.
3. The case appears on the student's work card with the patient, tooth and case type.

Refused correctly: assigning before accepting, rejecting without a reason. A rejected item can be
referred again.

### 3.7 Student and supervisor: treatment steps

1. The student opens the case and submits the next step with a note and photos.
2. The supervisor checks the photos, gives a grade and approves, or returns it with a comment.
3. After the last step, the supervisor confirms the case is complete. The referral closes.

**Transfer**: the supervisor picks another eligible student and writes a reason. The old student
loses access at once and keeps the credit for steps already approved.

Refused correctly: skipping a step, missing a required photo, a file that is not a real image, a
grade out of range, completing before every step is approved, a student completing their own case.

Gaps: G11, G13, G14.

### 3.8 Supervisor: chairs during the session

1. **Seat**: open "Chairs now", pick a free chair and 1 to 3 students.
2. **Free**: free the chair when they finish. The end of the session also frees it.
3. **Attendance**: open "Clinic today" and mark each student on the grid.
4. **Report a fault**: choose the chair, write a note, add a photo if useful.

Refused correctly: a busy or out-of-service chair, another clinic's chair, the same student in two
chairs, attendance for a future day. When two people seat the same chair at the same moment, only
one succeeds.

Gaps: G10, G12, G15.

### 3.9 Technician: chair maintenance

1. **Round**: choose the clinic and the morning or afternoon round. Press "All OK" when every
   chair is fine.
2. **Fault**: press the faulty item, choose the fault type, write what is wrong, send. A ticket
   opens by itself.
3. **Ticket**: Start work, then (if needed) External repair, then write what was fixed and close it.

A serious fault takes the chair out of service. It returns only when its last serious ticket is
closed.

Refused correctly: a second round of the same kind on the same day, a fault without a note,
closing a ticket without a note, changing a chair's status by hand without a reason.

Gaps: G10, G16.

### 3.10 Dean and management

1. **Home**: key figures for the faculty.
2. **Live chair board**: every clinic's chairs and their state. A student seated from the phone
   appeared on it.
3. **Board access**: the dean chooses which super admin or management users may see the board.
4. **Reports**: daily clinic report (F8), chair status (F6/F18) and referrals, as Excel files.
5. **Audit log**: who did what and when.

Refused correctly: the dean in the mobile app; the board for anyone without the dean's permission.
Management users who open the app are told to use the dashboard.

Gaps: G18, G19.

### 3.11 Login, for everyone

A new user must change the one-time password first. Five wrong passwords lock the account for 15
minutes. Someone with two roles chooses one after login and can switch from the profile. Logging
out ends the session. Students and technicians cannot open the dashboard. Arabic and English can
be switched at any time.

Gaps: G5, G6.

## 4. Gaps to solve

"Seen" means it happened during testing. "In code" means it was read in the code and not triggered.

### Solved

**G1. Student import failed on the production server setup** (US-03, DB-03). 200 students ended in an
error after 32 seconds, with 144 accounts created and their passwords never shown. The import now runs
in the background, and the passwords stay on its page until they are confirmed, for 24 hours at most
(T-8XKWN0JWPFYQX, PR #88).

**G2. One student was planned in two clinics at the same hour** (DB-12). The demo plan had 420 clashes.
The planner now compares hours in every clinic, and refuses a clash when saving (T-0P577Y5C9CHT6,
PR #89).

**G7. Sessions that overlap could be saved** (DB-04). A clinic accepted 08:30–09:15 beside 08:00–09:30.
The setup now refuses to save or activate a session whose hours overlap another one of the same clinic
or clinic type, and names it (T-DH7R7HNA4HNFV). Sessions saved before stay until someone edits them.

### Fix before anyone uses it

**G3. No clear way to refer after approving a diagnosis** (SV-05, US-14) · Seen

- What happens: approving closes the screen, and the approvals list shows only waiting items. The
  "Refer plan items" button exists only on the approved diagnosis. The one way back found was an old
  notification.
- Fix: after approval, stay on the page and offer "Refer now". Add a list of approved diagnoses
  that still have items to refer.

**G4. A patient who leaves is stuck in the queue** (DB-20) · Seen

- What happens: there is no "cancel" or "did not come". The next day the patient disappears from
  reception's list, which shows only today, and sending them again is refused as "already waiting".
- Fix: add a cancel action with a reason, and show older waiting patients to reception.

**G5. The next user of a phone sees the previous user's profile** (NFR-06) · Seen

- What happens: after a student logged out and another user logged in, the profile page still
  showed the student's name, username and university number.
- Fix: already written in PR #85. Its checks pass; it needs review and merging.

**G6. The login limit blocks a shared network** (NFR-02) · Seen

- What happens: about 10 logins a minute are allowed per network address, then everyone on that
  address is refused for a while. Phones on the clinic Wi-Fi may well share one address.
- Fix: limit by username and address together, with a much higher limit per address. The lock after
  5 wrong passwords already protects each account.

### Fix soon

**G8. The supervisor's dashboard is missing actions** (DB-21) · Seen. The requirement says the
same actions as the app. Missing: create a referral, assign a waiting patient, transfer, seat a
student. Add them, or agree that they stay in the app only and change the requirement.

**G9. The diagnosis form stops without saying why** (ST-05) · Seen. If a history question was
missed, "Next" does nothing at the bottom of the page, because the message is at the top, out of
view. On the last step, with no supervisor chosen, it says "complete the marked steps" while every
visible step has a tick. Scroll to the first problem and name it.

**G10. Nobody is told when their chair breaks** (SYS-03) · Seen. Planned students and supervisors
get no notification; only the planner page lists them. A student already sitting there stays listed
on the broken chair. The planner list was a recorded design choice, so confirm it with the clinic.

**G11. The old student is not told about a transfer** (SYS-03, SV-09) · Seen. Only the new
student is notified. The patient simply disappears from the first student's list.

**G12. The app lists clinics the supervisor does not manage** (SV-11, SV-15) · Seen. Opening one
says "record not found". Show only their clinics and open the first one by default.

**G13. Grading takes 3 taps instead of 2** (SV-07, NFR-08) · Seen, with a two-digit grade.

**G14. A finished case can be forgotten** (SV-08) · In code. If the supervisor leaves the last
step without confirming, the app has no list of cases ready to complete. The dashboard has one.

**G15. Seating does not check enrollment or chair size** (BR-15) · Seen. A student not enrolled in
the clinic's course was seated, and two students sat on a chair whose course allows one. The rule
allows 1 to 3 students, so this may be intended: see section 6.

**G16. Rounds are accepted outside their hours** (MT-03) · Seen. A morning round was accepted at
14:10. Decide whether to refuse it or mark it late.

**G20. App tests do not run when only the server's API changes** · Seen. PR #86 changed the API
and passed, but broke an app test that nobody saw until later. Add `docs/openapi.yaml` to the
triggers in `.github/workflows/mobile-ci.yml`.

### Small things

- **G17. Student record and form.** "Start or continue the diagnosis" is still offered after the
  diagnosis is submitted or approved. In the final review, steps left empty have a tick.
- **G18. Arabic text.** The chair status board shows `open` and `in_progress` in English. The audit
  log shows internal codes such as `mark_attendance`. The live board's path reads "Board access".
  Some English forms show Arabic names. The app mixes ١٤:١٥ and 14:00 on one screen.
- **G19. Dean's home page** has no "approvals waiting" figure (DB-16).

### Not finished yet, already planned

| Item | Where it stands |
| --- | --- |
| Encrypt patient data stored on the phone | PR #84 open, checks pass |
| Clean up leftover photos on the phone | Task T-305SZFVHV3Q8S |
| iPhone / web version | 8 tasks in `tasks/` (P2.11a to P2.11g and P3.1g); needs the client's agreement and a trial on a real iPhone |
| Staging server and the acceptance run | Tasks T-DEMJ96XJNZTEG, T-3RB5HRJYE89PR, T-4MWZMZN6ZQAMF |
| Sensor images: PC uploads, and attaching by a supervisor | Tasks T-FEVP4P6X7K9MA, T-DR12B8G3DP4TA |
| Server, domain, Firebase, mail, error reporting, backup storage | To be confirmed. Without Firebase there are no push notifications |
| Labs, case finder, logbook, student progress, PDF, merging patients, round reminders | Left out of Release 1 on purpose |

## 5. What was not tested

- Taking or uploading a photo on the phone. Uploads were tested through the API only.
- The transfer and "confirm complete" screens on the phone. Both work through the API.
- X-ray sensor images with a real sensor.
- Push notifications, because Firebase is not set up.
- iPhone, and phones other than the one Android 13 device.
- Sending a diagnosis with no connection: it was not sent, and sending again after reconnecting
  worked. The code shows an error message, but it was not caught on screen.
- 300 users at once (NFR-02), backups and restore (NFR-04), and a real server with HTTPS.

## 6. Questions for the clinic

1. May a student sit in a clinic whose course they are not enrolled in? (G15)
2. Should seating follow the course's number of students per chair, or always allow up to 3? (G15)
3. Should a late round be refused, or accepted and marked late? (G16)
4. Who should be told when a chair breaks: the student, the supervisor, or both? (G10)
5. Who may cancel a waiting patient: reception, the supervisor, or both? (G4)
6. Must a root canal in the treatment plan name a tooth? Today it is optional.

## 7. Suggested order

1. Review and merge PR #85 (G5), then PR #84.
2. G3 and G4, so that no patient gets stuck. G1, G2 and G7 are solved.
3. G6, before the first full clinic day.
4. G9, G11, G12 and G20: small changes with a clear answer.
5. Ask the clinic section 6, then do G8, G10, G15 and G16.
6. G13, G14 and the small things.
