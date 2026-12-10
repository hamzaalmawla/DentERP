# Instructions for every contributor, human or AI

The architecture, backend, mobile and process rules are in [CLAUDE.md](CLAUDE.md) and stay binding.
This file says how the remaining work is run with **tri** (task register, decision registers,
evidence gates). Where the two disagree on architecture, CLAUDE.md wins; on how a task is picked,
claimed, run and closed, this file wins.

**Keep moving.** When something only the clinic or the faculty can answer is missing (a chair count,
a session time, a colour, an app name), write "To be confirmed" where it belongs, take the default
in [docs/build-prompts.md](docs/build-prompts.md) section 1 or the most reasonable option, and finish
the task. Stop and ask only when a change would break a rule in CLAUDE.md, contradict the SRS or the
design, delete data, or touch production.

**Talk plainly.** Tell the developer what you did in a few short sentences.

## 1. Where things are

| Looking for | Go to |
| --- | --- |
| A task | `tasks/phase-NN-*/T-<id>.md`; `ls tasks/*/T-<id>.md` |
| What can start now, who is doing what | `/tri:next`, `/tri:status`, `/tri:visualize` (or `node ~/.tri/scripts/tri.mjs next / status / visualize`) |
| The same, for everyone | The [Trello board](https://trello.com/b/XPP79w6H/denterp-spu-dental-clinic-system-release-1), kept in step by `.github/workflows/trello-mirror.yml` |
| Who owns what | [tasks/TEAM.md](tasks/TEAM.md) |
| How to run everything | [README.md](README.md) |
| Requirements, design, API | [docs/SRS.md](docs/SRS.md), [docs/system-design.md](docs/system-design.md), [docs/openapi.yaml](docs/openapi.yaml), [docs/contracts.md](docs/contracts.md) |
| Decisions that changed the design | [docs/decisions.md](docs/decisions.md) (the project's register; `tri/DECISIONS.md` is not used for design decisions) |
| Architecture decisions taken during Phase 2–3 | `tri/adr/` |

## 2. The loop (one task)

1. `node ~/.tri/scripts/tri.mjs next` — pick a ready task (or the one you were told to do).
2. Work in your own worktree: `git worktree add ../DentERP-<id-lowercase> -b <id-lowercase>-<slug> origin/main`.
3. `node ~/.tri/scripts/tri.mjs claim-token <ID> --by <github-login> --push` — pushes the claim ref
   `refs/heads/tri/claims/<ID>` and stops with "already claimed" if someone holds it. Then
   `node ~/.tri/scripts/tri.mjs claim <ID> --by <github-login>`. The card moves to In Progress on Trello.
4. Read the task file completely, then every document in its Context, before editing.
5. Implement exactly that task: tests first, then code (CLAUDE.md test rules apply). New work found on
   the way becomes a new task (`tri.mjs new-task --title "..." --phase NN`), never folded in.
6. Change only the task's **Expected files**. If the work truly needs another file, say so in the
   pull request; in a batch run it is a failure report instead.
7. Run each command in the task's **Checks** through
   `node ~/.tri/scripts/tri.mjs evidence <ID> --name <check> -- <command>`, then summarise the results
   in the task's Evidence section.
8. `node ~/.tri/scripts/tri.mjs validate`, then `node ~/.tri/scripts/tri.mjs done <ID>`, commit with a
   title that **starts with the task ID** (`T-XXXXXXXXXXXXX: what changed`), push.
9. Ask before opening the pull request; its title starts with the task ID too (the Trello card then
   shows In Review). Never merge: merging is the developer's decision. After merge, delete the claim
   ref (`git push origin --delete tri/claims/<ID>`) and remove the worktree.

## 3. Batch runs (many tasks at once)

`/tri:run <phase or task IDs>` runs every ready task whose Expected files do not overlap, up to four at a
time, each worker in its own worktree. The orchestrator checks each worker's scope, evidence, tests and
`validate`, then cherry-picks its commit onto one `run/<date>-<scope>` branch, which becomes one pull
request. `/tri:ship <area>` asks the open questions first, writes the specifications, waits for one
go-ahead, then runs. In both, the developer still reads the diff and merges.

Things that make parallel work safe here:

- **Shared files are front-loaded.** P2.1 creates the ARB merge tool, the router, the shells and the
  drift tables, so a feature task touches only its own `mobile/lib/features/...`, `mobile/test/...`
  and `mobile/l10n/...` folders. Strings go in the feature's own ARB fragments
  (`mobile/l10n/<area>/<feature>/<feature>_ar.arb` and `_en.arb`); `tool/merge_arb.dart` builds
  `lib/l10n/app_*.arb`, which is generated and never committed.
- **README, decisions log and project status are written at integration, not by workers.** A worker
  notes in its task's Evidence anything the README or `docs/decisions.md` must say; the orchestrator
  (or the developer, for a single task) writes it in the integration commit. This keeps those files
  out of every task's Expected files.
- **A new package or a changed facade or API is its own small task**, reviewed by the other developer
  before the tasks that need it. A new package also gets an ADR in `tri/adr/`.
- **Backend checks in parallel** need their own Docker project and ports, or the containers of two
  worktrees collide:
  `COMPOSE_PROJECT_NAME=spu-<id-lowercase> DB_PORT=<free> STORAGE_PORT=<free> WEB_PORT=<free> make test`.
- One session, one task, one working copy. Never run two sessions in the same checkout.

## 4. When a task is done

- Every acceptance criterion is met and tested; the task's checks pass with tri evidence.
- Strings exist in Arabic and English; the screen is checked in Arabic RTL (emulator screenshot for
  mobile, browser for the dashboard).
- `tri.mjs validate` passes.
- For a step only a person can do (a Trello token, a server account, the clinic's confirmation),
  prepare everything, say plainly what is left, and never write that it happened.

## 5. What an AI tool must never do

- Merge a pull request, or approve one as the second developer.
- Type a password, API key or token into anything (the Trello key, Firebase files, server secrets are
  set by a person).
- Weaken, skip or delete a test, lint rule, contract test or gate to make a change pass.
- Say a check passed when it was not run.
- Edit another developer's In Progress task file.

## 6. TRI engine reference

Engine: `node ~/.tri/scripts/tri.mjs` (`next`, `status`, `graph`, `visualize`, `claim-token`, `claim`,
`release`, `evidence`, `validate`, `done`, `new-task`, `new-adr`, `run-state`, `verify-scope`). Never
hand-edit a task's Status or Assignee: the engine keeps them parseable. Profile: `standard` (done needs
successful structured evidence). Workflow: `branch-pr` on `main`. The task template is
`tri/TASK-template.md`.
