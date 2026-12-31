# T-6G88E9JTHY1FS: P3.1m Clearer messages when a backup or a restore cannot read its storage

## Status

Planned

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

Low

## Assignee

N/A

## Requirements

NFR-04

## Objective

Whoever restores the clinic's data on a bad day is told the real reason when the storage cannot be read, soon, and is never
told "RESTORED" when nothing came back.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [The runbook, "Restore a backup"](../../deploy/README.md)

Found in T-8GN4KZPCEGTA1 on 2026-12-31, with the backup image of the production stack:

- With a wrong `BACKUP_ENCRYPTION_KEY`, `restore photos` says "RESTORED: photos missing from the bucket … were copied back"
  and ends with 0, and nothing was copied. `restore list` shows an empty storage and ends with 0. `restore db` does it right.
- With a wrong key, `backup` succeeds and starts a second set of files beside the first. The old backups stay whole.
- With a wrong access key of the storage, the message is "is a file not a directory".
- With a storage that cannot be reached, `backup` stops at "Database: sending" without another line: 8 minutes when
  the connection is refused, 13 when the name is unknown, more than 14 when nothing answers.
- A stack whose `BACKUP_TARGET` is also used by another stack moves the photos it does not know out of the current copy.

## In scope

- `restore photos` says how many photos it copied, and fails when the backup it reads from holds none
- `restore list` and `backup` say so when the target holds files that this key does not open
- A short check that the target answers, with a time limit, before a dump is made

## Out of scope

- Changing the encryption, the times or how long backups are kept
- A lock between two stacks that share a target: the runbook warns about it

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `deploy/backup/`
- `deploy/README.md`

## Implementation steps

1. Repeat each case above against a local `rclone serve s3`, then change the scripts.

## Required tests

- Right key, wrong key, wrong access key, target that does not answer, empty target on the first night

## Acceptance criteria

- With a wrong key no command ends with 0
- With a target that does not answer, `backup` fails within 2 minutes and names the target
- The first backup into an empty target still works

## Checks

- diff: `git diff --check`

## Evidence

N/A
