# Phone check: the app screens nobody had tried

31 December 2026 · T-EBPRBGETRPCVJ · for section 5 of [flows-and-gaps.md](flows-and-gaps.md)

**15 of 16 cases passed.** The failed one: a photo of a chair fault is sent and stored, but nobody can see it.

## How it was tested

| What | Value |
| --- | --- |
| Phone | Redmi Note 10S (M2101K7BI), Android 13, MIUI 14. A real phone, not an emulator |
| App | Debug build of `main` at `9ef1e8f`, in Arabic, right to left, installed under its own package name |
| Server | A local copy on the PC with the demo data (`seed_demo`), reached over the USB cable |
| Photos | Made up. The camera photos are black, because the phone lay on a table |
| No connection | The link to the server was cut. The phone's Wi-Fi and mobile data stayed on |
| Taps | Sent from the PC (adb), not by hand |

## Results

| # | Case | Result | What was seen |
| --- | --- | --- | --- |
| 1 | Treatment step: photo from the camera | Passed | Uploaded, sent, and opened by the supervisor |
| 2 | Treatment step: photo from the gallery | Passed | Same; opened full size, then the step was graded and approved |
| 3 | Fault report: photo from the camera | Passed | Ticket 5 opened with its photo stored |
| 4 | Fault report: photo from the gallery | Passed | Ticket 6 opened with its photo stored |
| 5 | Round: photo from the camera | Passed | Ticket 8 opened with its photo stored |
| 6 | Round: photo from the gallery | Passed | Ticket 7 opened with its photo stored |
| 7 | The photo of a fault is seen by the person who gets the ticket | **Failed** | Not on the technician's ticket, not in the API answer, not on the dashboard (T-CTYZBKHQGSSHG) |
| 8 | Transfer a patient | Passed | The old student no longer has the patient, the new one has them with the open case, and both were told |
| 9 | Confirm case complete | Passed | The case is counted, its referral closed, and it left the waiting list |
| 10 | Diagnosis, no connection: answers | Passed | "Saved on this phone, will be sent when there is a connection". They were still there after the app was closed, and reached the server when the form was opened again |
| 11 | Diagnosis, no connection: sending | Passed | "No connection to the server. Check the network and try again." Nothing was lost |
| 12 | Diagnosis: sent after reconnecting | Passed | One tap; it waits for the supervisor |
| 13 | Unfinished fault report | Passed | The photo came back after leaving the form and after the app was closed, with a note that says so |
| 14 | Unfinished round | Passed | The photo came back on its chair and checklist item after the app was closed |
| 15 | "Not sent yet" lists what is left | Passed | A photo and the answers of a diagnosis, each with how to finish it |
| 16 | "Not sent yet" deletes a photo | Passed | It asks first. The gallery's original stayed, and no copy was left in the app's folders |

### Size of the photos

| Photo | Before | On the server |
| --- | --- | --- |
| Gallery, 4000 × 3000 | 5.9 MB | 2.4 MB, 3413 × 2560 |
| Camera, almost black | Not measured | 0.35 to 0.39 MB, 2560 × 3413 |

The app sends at most 2 MB. The server saves the image again after that check, which made these grainy test images larger than what
was sent. It refused none.

## Found, each with its own task

| Task | What |
| --- | --- |
| T-CTYZBKHQGSSHG | The photo of a fault or a round cannot be seen by anybody. The photo of a repair has the same gap in the code; it was not tried |
| T-E8SJVRTS162GW | The same chair is "B2" for students and "chair 6" for the technician and on the fault form |
| T-6QSVAKNM6CGNP | When a case is complete, its student reads "a patient you referred", the text of the referring clinic |
| T-7EB2Y2VYQPFRX | Two words for "step" and for "ticket", praise shown in red, and a different time format in the notices |

Not a bug, but good to know: after the app is started without a connection the patient list does not open, so the student cannot reach
the diagnosis until the connection is back. The answers are safe, and "Not sent yet" shows them.

## What a person should still try on a phone

1. Take a photo of an object in normal light, holding the phone upright and then sideways. Check that it is sharp and the right way up
   for the supervisor.
2. Turn on flight mode while filling a diagnosis, then turn it off. "Draft saved" should come back by itself.
3. Add a photo in flight mode. It should wait, then upload by itself.
4. Do a round and approve a step by hand, one-handed, in the clinic.

## Screenshots

**Treatment step (1, 2).** The student's form, the supervisor's review, the photo full size, approved.

![Treatment step photos](figures/phone-check/step-photos.jpg)

**Fault report (3, 4, 7).** With a camera photo, with a gallery photo, sent, and the technician's ticket without the photo.

![Fault report photos](figures/phone-check/fault-photos.jpg)

**Round (5, 6).** With a gallery photo, with a camera photo, sent.

![Round photos](figures/phone-check/round-photos.jpg)

**Transfer (8).** Filled, the question, done, the old student's patients, the new student's patients.

![Transfer](figures/phone-check/transfer.jpg)

**Confirm case complete (9).** The case, the question, done.

![Confirm case complete](figures/phone-check/complete-case.jpg)

**Diagnosis with no connection (10, 11, 12).** Saved on the phone, no supervisor list, the message after Send, sent after reconnecting.

![Diagnosis with no connection](figures/phone-check/offline-diagnosis.jpg)

**Unfinished forms (13 to 16).** The fault report, the round, "Not sent yet", the question, empty, and the answers of a diagnosis.

![Unfinished forms](figures/phone-check/unfinished-photos.jpg)
