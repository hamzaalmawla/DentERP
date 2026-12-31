# T-EBPRBGETRPCVJ: P3.2d Try the untested app screens on a real Android phone

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

B: Operations (Zainab)

## Build prompt

P3.2

## Priority

P1

## Risk

Low

## Assignee

Zainab19hm

## Requirements

SV-07, SV-08, SV-09, SV-13, ST-05, ST-08, MT-03, NFR-06, NFR-09, NFR-10; US-07, US-11, US-16, US-17, US-18

## Objective

Every app screen that section 5 of docs/flows-and-gaps.md lists as never tried, and that needs no staging server, sensor,
Firebase or iPhone, has a recorded result from a real Android phone in Arabic, so the acceptance run on staging does not
find these problems first.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md), sections 4 and 5
- [Acceptance script](../../docs/acceptance-r1.md)
- [Mobile README](../../mobile/README.md)
- [T-305SZFVHV3Q8S](../phase-02-mobile/T-305SZFVHV3Q8S.md): photos of an unfinished form, not checked on a phone there

## In scope

On a Redmi Note 10S (Android 13), Arabic, right to left, a debug build against a local server with `seed_demo`. The photos are
made up.

1. **Photos.** Taken with the camera, and chosen from the gallery, for each of: a treatment step, a chair fault reported by the
   supervisor, a maintenance round. The stored photo is compressed, and the person who receives it can open it.
2. **Transfer** of a patient to another student: the old student no longer has the patient, the new one does.
3. **"Confirm case complete"** after the last step is approved.
4. **A diagnosis sent with no connection:** the message is clear, nothing is lost, and it is sent after reconnecting.
5. **Photos of an unfinished form:** they come back when the form is opened again, also after the app was closed; "Not sent yet"
   in the Profile lists them and deletes them after asking.

## Out of scope

- Fixing what is found: each bug is its own task
- Covered since 27 December: sensor images in the app (T-FKR55E3HHGGKE, T-DR12B8G3DP4TA, T-D3E3EY4WEWXG2), the encrypted database
  (T-18Z2GJXY94CXM)
- A real sensor, push, the iPhone, HTTPS, 300 users, backup and restore
- The acceptance run on staging (T-4MWZMZN6ZQAMF)

## Dependencies

- T-305SZFVHV3Q8S (P2.2h Photos of a round, ticket or fault report left behind)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `docs/phone-check.md` (new: the result of each case)
- `docs/figures/phone-check/` (new: the screenshots)
- `docs/flows-and-gaps.md`
- `README.md` (the new document and folder)
- `tasks/phase-03-integration/T-EBPRBGETRPCVJ.md`, one new task file per bug, `tri/evidence/`

## Implementation steps

1. A separate local server with the demo data, and a debug build on the phone under its own package name
2. Each case on the phone, with a screenshot, and a check on the server of what arrived
3. The results, the bugs as tasks, section 5 of flows-and-gaps

## Required tests

None: a manual check. The results are recorded per case.

## Acceptance criteria

- Every case above has a result, passed or failed, with a screenshot
- Every failure that is a real bug has its own tri task
- Section 5 of docs/flows-and-gaps.md says what is still not tested
- No real person or patient is in a screenshot or photo

## Checks

- phone-check-complete: every case in docs/phone-check.md has a result and its screenshots exist
- photos-on-server: the photos sent from the phone are in the local server's storage, with their size

## Evidence

Run on 2026-12-31 on a real Redmi Note 10S (Android 13), not an emulator. The structured records are in
[the evidence file](../../tri/evidence/T-EBPRBGETRPCVJ-20261231.md), the result of each case with its screenshots in
[docs/phone-check.md](../../docs/phone-check.md).

- `phone-check-complete`: 16 cases with a result, 15 passed, 1 failed; the 7 pictures exist.
- `photos-on-server`: the 7 photos sent from the phone are in the local server's storage at their recorded size. The first run of
  this check failed because the check itself was wrong (it read a storage key as a file); it was corrected and run again.
- The failed case is T-CTYZBKHQGSSHG. Three smaller findings: T-E8SJVRTS162GW, T-6QSVAKNM6CGNP, T-7EB2Y2VYQPFRX.
- **Not checked:** losing the phone's own network (the link to the server was cut instead), a camera photo in normal light, taps by hand.
- No app or server code changed, so the test suites were not run here.
