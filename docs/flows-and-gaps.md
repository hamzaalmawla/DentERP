# SPU Dental Clinic System: how each process works, and what to fix

Tested on 27 December 2026 · Release 1 (Diagnosis and Endodontics)

This document has two parts: how each role does its work today, step by step, and the gaps found
while testing it. Requirement IDs (DB-21, SV-05, BR-15 and so on) refer to [SRS.md](SRS.md).

## 1. Summary

**The main path works from start to finish.** A patient was registered, diagnosed, approved,
referred, accepted, treated through all 7 steps, graded, transferred to another student and
closed. The referral closed and the student's work card counted the case.

**It is not ready for real use yet.** The seven gaps that had to be solved first are solved (see the
start of section 4). What is left before real use is the staging server, Firebase and the acceptance
run with the clinic.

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

### 3.3 Reception: receive a patient

1. Search by file number, national ID, name or phone.
2. If the patient is new, fill the form. The system gives a file number.
3. Send the patient to a diagnosis clinic's queue.
4. If the patient leaves before being seen, press "Cancel" on their row in the queue and write why.
   They can be sent again later. The queue shows today and whoever still waits from before.

Refused correctly: a national ID that already exists, an empty form, a birth date in the future,
sending a patient who is already waiting, cancelling without a reason. The same name and phone asks for confirmation first.
Reception sees no diagnoses, photos or grades.

### 3.4 Supervisor (diagnosis clinic)

1. **Assign**: open the queue, pick the patient, search for the student, confirm.
2. **Review**: open the submitted diagnosis from "Waiting for approval". Medical alerts are at the top.
3. **Decide**: approve, or return with a comment.
4. **Refer**: the approved diagnosis stays open with "Refer plan items": choose the item and the
   clinic to send it to. What is not referred yet stays listed on the home.

Refused correctly: assigning to someone who is not a student or not enrolled, assigning twice,
returning without a comment, reviewing another supervisor's work, referring before approval,
referring the same item twice. When two supervisors assign the same patient at the same moment,
only one succeeds.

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

### 3.8 Supervisor: chairs during the session

1. **Seat**: open "Chairs now", pick a free chair and 1 to 3 students.
2. **Free**: free the chair when they finish. The end of the session also frees it.
3. **Attendance**: open "Clinic today" and mark each student on the grid.
4. **Report a fault**: choose the chair, write a note, add a photo if useful.

Refused correctly: a busy or out-of-service chair, another clinic's chair, the same student in two
chairs, attendance for a future day. When two people seat the same chair at the same moment, only
one succeeds.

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

### 3.10 Dean and management

1. **Home**: key figures for the faculty.
2. **Live chair board**: every clinic's chairs and their state. A student seated from the phone
   appeared on it.
3. **Board access**: the dean chooses which super admin or management users may see the board.
4. **Reports**: daily clinic report (F8), chair status (F6/F18) and referrals, as Excel files.
5. **Audit log**: who did what and when.

Refused correctly: the dean in the mobile app; the board for anyone without the dean's permission.
Management users who open the app are told to use the dashboard.

### 3.11 Login, for everyone

A new user must change the one-time password first. Five wrong passwords lock the account for 15
minutes. Someone with two roles chooses one after login and can switch from the profile. Logging
out ends the session. Students and technicians cannot open the dashboard. Arabic and English can
be switched at any time.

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

**G3. No clear way to refer after approving a diagnosis** (SV-05, US-14). Approving closed the screen,
and nothing led back to it but an old notification. The approved diagnosis now stays open with "Refer
plan items", and the supervisor's home lists the approved diagnoses with items still to refer
(T-CAGWW12G0Z48J).

**G4. A patient who left was stuck in the queue** (DB-20). There was no way to take them out, the next
day they were gone from reception's list, and sending them again was refused. Reception and the
clinic's supervisor can now cancel a waiting patient with a reason, and older waiting patients stay in
sight (T-FVJXHCW8Q0KBY). Who may cancel is to be confirmed.

**G5. The next user of a phone saw the previous user's profile** (NFR-06). After a logout and another
login, the profile page kept the first user's name and number. Each user now sees their own profile
(T-FMTV0P2335F24, PR #85).

**G6. The login limit blocked a shared network** (NFR-02). After 10 logins in a minute from one network
address, everyone on it was refused, so a class on the clinic Wi-Fi was blocked. The 10 a minute now
count one username from one address, and an address may make 300 (T-DRY55ZVYYDEXB).

**G9. The diagnosis form stopped without saying why** (ST-05, ST-06). "Next" did nothing at the bottom of
a long step, and on the last step the message named nothing. The form now names what is missing and
scrolls to it. In the final review a step left empty no longer has a tick (T-F7ACNAMJ8T5J0).

**G11. The old student was not told about a transfer** (SYS-03, SV-09). The patient just disappeared from
their list. They now get a notification with the file number and the reason (T-7B9R4TVXZEQJK).

**G12. The app listed clinics the supervisor does not manage** (SV-11, SV-15). Opening one said "record
not found". Clinic today and Chairs now show only the supervisor's clinics and open the first one
(T-7B9R4TVXZEQJK).

**G13. Grading took 3 taps instead of 2** (SV-07, NFR-08). A two-digit grade needed two keys. The common
grades are now buttons above the number pad, one tap each (T-9XYTTK7VYKMD6).

**G14. A finished case could be forgotten** (SV-08). If the supervisor left the last step without
confirming, the app never showed the case again. The home now counts the finished cases, and the list
opens each one at "Confirm case complete" (T-9XYTTK7VYKMD6).

**G17. The student's record and form.** The record offered to "start or continue" a diagnosis that was
already sent or approved. The button now says what it does: start, continue, view the one sent, or start a
new one (T-4ES6X48E8P8DT). In the form, a step left empty no longer has a tick (T-F7ACNAMJ8T5J0).

**G18. Codes and names in the wrong language.** The chair status board and the audit log now show names,
not codes. The live board's path is its own. English pages show the English names. The app writes dates and
times with one kind of digits, 0 to 9 (T-4ES6X48E8P8DT).

**G19. The dean's home had no "approvals waiting"** (DB-16). The dean, management and the system
administrator now see it for every clinic (T-4ES6X48E8P8DT).

**G16. A round after its hours looked like any other** (MT-03). A morning round was accepted at 14:10
without a word. It is still accepted, and it is now marked late on the dashboard, in the chair status report
and in the app, which also says so before sending (T-AKDW19MMXEVE5).

**G10. Nobody was told when their chair broke** (SYS-03, BR-12). The students who sit there or are planned on
it in the next 7 days, and the clinic's supervisors, now get a notification that names the chair. A student
who sits there stays seated until the supervisor moves them (T-1E3GRJH8SWJW4).

**G15. Seating did not check enrollment or chair size** (BR-15). The app now warns the supervisor when a
student is not enrolled in a course of the clinic, or when the course allows fewer students at a chair. The
student can still be seated, up to three at a chair (T-4XBGHK2C8BWG1).

**G8. The supervisor's dashboard was missing actions** (DB-21). A supervisor can now do these on the dashboard
too: give a waiting patient to a student and transfer a patient (T-D1V5PPTV1C4DN), create a referral
(T-DGEJ2P55Y7QMS), seat students and free a chair (T-055M8HKZ06P6E).

**G20. App tests did not run when only the server's API changed.** A change of `docs/openapi.yaml` now
starts them (T-7B9R4TVXZEQJK).

**Patient data on the phone was readable** (NFR-05, NFR-06). The local database, with the drafts and the
waiting images, is now encrypted (T-18Z2GJXY94CXM, PR #84).

**Photos of an unfinished form stayed on the phone.** They come back when the form is opened again, and the screen
"Not sent yet" in the Profile lists everything that is not sent, to finish or delete it (T-305SZFVHV3Q8S). To be
confirmed by the clinic: what happens to an unfinished form.

### Not finished yet, already planned

| Item | Where it stands |
| --- | --- |
| The photo of a chair fault is stored, but no screen shows it (SV-13, MT-03) | T-CTYZBKHQGSSHG |
| Smaller things found on the phone: two names for one chair, a wrong text in a notice, mixed words | T-E8SJVRTS162GW, T-6QSVAKNM6CGNP, T-7EB2Y2VYQPFRX |
| iPhone / web version | 8 tasks in `tasks/` (P2.11a to P2.11g and P3.1g); needs the client's agreement and a trial on a real iPhone |
| Staging server and the acceptance run | Tasks T-DEMJ96XJNZTEG, T-3RB5HRJYE89PR, T-4MWZMZN6ZQAMF |
| Sensor images from the clinic's PC | The setup guide is written ([nanopix-bridge-setup.md](nanopix-bridge-setup.md)). Nanopix Bridge 1.3.1 no longer loses images when the server is down or the address is wrong. Left: a try on a real clinic PC (T-FEVP4P6X7K9MA) |
| Server, domain, mail, error reporting, backup storage | To be confirmed |
| Firebase | The project exists (`sy-edu-spu-spu-dental`) and a push reached the Android emulator on 12 December. The web app and its web push key were made on 31 December, for T-56ZAJAV1SY9N4. Left: the server key on the staging server |
| Labs, case finder, logbook, student progress, PDF, merging patients, round reminders | Left out of Release 1 on purpose |

## 5. What was not tested

- X-ray sensor images with a real sensor.
- Push notifications, because Firebase is not set up.
- iPhone, and phones other than the one Android 13 device.
- Losing the phone's own Wi-Fi or mobile data, and a camera photo in normal light (steps in [phone-check.md](phone-check.md)).
- A real server: its speed, a real domain and certificate, and a backup storage outside it.

Two items left this list on 31 December 2026 (T-8GN4KZPCEGTA1). Both ran on the production stack with demo data,
on one developer's PC that carried the server and the load together. The numbers are a hint, not a promise, and the
load test must be repeated on staging ([how](../deploy/loadtest/README.md)).

- **300 users at once (NFR-02): it holds, but it is too slow in one place.** For five minutes 300 users made 12,258
  requests and none failed. 95% of the answers came within 1.65 s; the limit is 1 s (NFR-01). Patient search
  was within 1.07 s; its limit is 2 s. Another program used the PC for 80 seconds of that run, so the slowest times may be
  too high. The main cause is one list, the students who can be seated (T-31N0SAX3NRB50): without it
  95% came within 0.12 s. When 100 students log in within 10 seconds, a login takes 6 s (11.5 s at worst), and
  everyone else waited too. Since then logins have their own service, and in the same test on another PC the others were
  answered within 0.1 s (T-5VA6XGMK5PGDE).
- **Backup and restore (NFR-04): it works.** A backup restored into a second, empty stack had the same 84,910 rows and
  the same 878 photos, and the restored system ran. Without a key or a storage, the backup fails and says why. With a wrong key,
  bringing photos back says it worked when it did nothing (T-6G88E9JTHY1FS). The restore before go-live (NFR-04) must still
  be done once on the real server.

**Tested on 31 December 2026** on a Redmi Note 10S, in Arabic ([phone-check.md](phone-check.md)): photos from the camera and the
gallery for a treatment step, a chair fault and a round; the transfer and "Confirm case complete" screens; a diagnosis sent with no
connection, whose message was seen this time; photos of an unfinished form and "Not sent yet". All passed except one: the photo of a
chair fault cannot be seen on its ticket.

## 6. Questions for the clinic

1. May a student sit in a clinic whose course they are not enrolled in? Until you answer: yes, with a warning.
   (G15)
2. Should seating follow the course's number of students per chair? Until you answer: up to 3, with a warning
   above the course's number. (G15)
3. Should a late round be refused? Until you answer: it is accepted and marked late. (G16)
4. Who should be told when a chair breaks? Until you answer: the students of the next 7 days and the clinic's
   supervisors. (G10)
5. Who may cancel a waiting patient? Until you answer: reception and the clinic's supervisor. (G4)
6. Should supervisors do on the dashboard everything they do in the app? Until you answer: yes. (G8)
7. May a supervisor add a sensor image to a diagnosis or step they review, and should the student be told? Until
   you answer: they may, and the student is not told. (T-DR12B8G3DP4TA)
8. Which grades should have their own button? Until you answer: 100, 95, 90 down to 65. (G13)
9. Must a root canal in the treatment plan name a tooth? Today it is optional.

## 7. Suggested order

1. Ask the clinic section 6.
