# T-8GN4KZPCEGTA1: P3.1h Load test with 300 users and a backup and restore drill

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

A and B together

## Build prompt

P3.1

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

NFR-01, NFR-02, NFR-04

## Objective

It is known, from measurements on the production stack, how it answers 300 logged-in users at once, and whether a
backup made as the runbook says brings the database and the photos back. Neither was ever tried
([flows-and-gaps.md, section 5](../../docs/flows-and-gaps.md)).

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Runbook: First setup, Backup, Restore](../../deploy/README.md)
- [SRS: NFR-01, NFR-02, NFR-04](../../docs/SRS.md)
- [Flows and gaps, sections 4 and 5](../../docs/flows-and-gaps.md)

There is no staging server yet, so this runs on a developer's PC, with demo data only. The PC runs the load and the
server together: the numbers are indicative and are measured again on staging (T-DEMJ96XJNZTEG).

## In scope

- The production stack on this PC, with generated secrets, its own names and a self-signed certificate
- A load test of 300 different logged-in users, by role: students, supervisors, technicians, reception, and screens
  that show the live chair board; reads and writes, at the pace of a person using the app
- The login limits as they are: nothing is raised or switched off for the test
- A backup to a local rclone target that stands for the storage away from the server, and its restore into a second
  stack, compared row by row count and photo by photo checksum
- A wrong key, a missing key, a missing target and a target that cannot be reached
- Mistakes of the runbook found on the way

## Out of scope

- Fixing what the tests find in the code: each problem becomes its own task
- A real server, a real certificate, real off-server storage, 20,000 patients and 500,000 photos

## Dependencies

- T-6Z12RDTAD8B6H (P3.1b)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `deploy/loadtest/load.js`
- `deploy/loadtest/make_users.py`
- `deploy/loadtest/README.md`
- `deploy/README.md`
- `docs/flows-and-gaps.md`
- `docs/decisions.md`
- `tasks/phase-03-integration/`

## Implementation steps

1. Start the stack as the runbook says and note where the runbook is wrong.
2. Make 300 users, write the load script, run it, record times, errors, CPU and memory.
3. Back up, restore into a second stack, compare; then the failure cases.
4. Correct the runbook, update section 5, file a task for each problem.

## Required tests

The load run and the restore are the tests.

## Acceptance criteria

- 300 different users are logged in and active at the same time for at least 5 minutes, with the login limits
  unchanged; response times by kind of request, errors, CPU and memory are recorded and compared with NFR-01 and NFR-02
- A backup restored into a second stack has the same number of rows in every table and the same checksum for every
  photo, and the second stack answers a login and shows a photo
- With a wrong key, without a key, without a target and with a target that cannot be reached, nothing is lost or
  overwritten, and the message says what is wrong; if not, there is a task for it
- The runbook is right for every command used
- What still needs the real server is written down

## Checks

- load-test: `deploy/loadtest/load.js` in k6 against the production stack
- restore-drill: row counts and photo checksums of both stacks
- validate: `node ~/.tri/scripts/tri.mjs validate`

## Evidence

All of it ran on 2026-12-31 on one developer's PC (i7-10850H, 16 GB): the production stack from `9ef1e8f` with demo data,
held to 4 CPUs, and k6 on the other 8. **The numbers are a hint, not a promise: repeat them on staging.**
Records: `tri/evidence/T-8GN4KZPCEGTA1-20261231.md`.

**Load (check `load-test`): the target of NFR-01 is missed, so both recorded runs end with status 99.** The first was
disturbed by other programs on the PC and does not count. The second, 300 users for 5 minutes, was not fully undisturbed either:
an app build of another session overlapped it for about 80 seconds (12:32:00 to 12:33:20; the PC was at 46% on average and
93% at most). So its slowest times may be too high, and it was not repeated:

| | Measured | Target | |
| --- | --- | --- | --- |
| Requests that failed | 0 of 12,258 | under 1% | met |
| API, 95% within | 1,647 ms (median 54, 99% 2,060, longest 5,931) | 1,000 ms | **missed** |
| Patient search, 95% within | 1,073 ms | 2,000 ms | met |
| Dashboard pages, 95% within | 1,559 ms | none | |
| Photo upload, 95% within | 1,353 ms | none | |
| Refused by the login limits | 0, limits unchanged | none | |
| CPU of the stack | 185% on average, 378% at most, of 400% | none | |
| Memory of the stack | 2.34 GB at most (web 833 MB, worker 1,129 MB) | none | |

Other runs, not recorded with tri:

- Without the list of students to seat (`SEATING=0`, 2 minutes): 95% within 120 ms, 5,855 requests, none failed. This run was
  undisturbed. The list alone takes 1.6 s on an idle server, so it is the main cause (T-31N0SAX3NRB50), but part of the
  difference may come from the build. Photo links are the next largest cost (T-BHDMVBXX0Z042).
- 100 students log in within 10 seconds: none failed; 6.3 s in the middle, 11.5 s at most, and the others wait too.
  With 4 threads in each web worker, on a somewhat busier PC, it was not faster: 7.9 s and 15.9 s (T-5VA6XGMK5PGDE).

**Backup and restore (check `restore-drill`): passed, status 0.** Stack A was backed up to a separate S3 storage, and restored into
stack B, which has its own secrets, a new database and an emptied photo storage. All 88 tables with 84,910 rows have the same number
of rows and the same content, and all 878 photos the same MD5. After an earlier restore of the same kind (82,668 rows, 806 photos, also the
same) stack B went live by the runbook: a restored user logged in, and a photo opened over HTTPS with the same MD5.

| Trial | Result |
| --- | --- |
| No `BACKUP_TARGET`, or no key | refused with a clear message, status 1, service unhealthy |
| Wrong key, `restore db` | refused with a clear message |
| Wrong key, `restore photos` | **says "RESTORED", status 0, nothing copied** (T-6G88E9JTHY1FS) |
| Wrong key, `restore list` | an empty storage, status 0 (T-6G88E9JTHY1FS) |
| Wrong key, `backup` | makes a second set beside the first; the old backups still open with the right key |
| Wrong access key | fails in 3 s, with a misleading message (T-6G88E9JTHY1FS) |
| Storage refuses the connection / unknown name | fails after 8 / 13 minutes of silence (T-6G88E9JTHY1FS) |
| Storage does not answer | still silent after 14 minutes, stopped by hand |
| Restore into a database that exists | refused |
| Two stacks with one `BACKUP_TARGET` | the second takes photos out of the current copy; now in the runbook |

**Also found:** from a Windows checkout the images do not build, and the stack accepts the public secrets of
`.env.example` (T-47GPSDZSVG96W). The images were built from an export with Linux line endings.

**Not done:** `createsuperuser` and the Let's Encrypt step of the runbook, which need a person and a real domain.
**Still needs the real server:** the load test with k6 on another computer, the domain and certificate, the real backup storage, the
backup at 02:00 by itself, Firebase, mail and error reporting, and NFR-02's 20,000 patients and 500,000 photos.
