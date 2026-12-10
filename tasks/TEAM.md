# Team and Parallel Work

How the two developers finish Release 1 at the same time with tri, as few manual steps as possible.
Rules for every change: [AGENTS.md](../AGENTS.md) and [CLAUDE.md](../CLAUDE.md).

## 1. Your part is three steps

| Step | You | Claude Code does the rest |
| --- | --- | --- |
| **1 Start** | `/tri:go`, `/tri:next <task>` for one task, or `/tri:run <phase>` for every ready task at once | Updates from `main`, claims the task (the Trello card moves to In Progress), makes the worktree and branch, reads the task and its documents, writes the tests and the code, runs the checks |
| **2 Read** | Read the diff; check the screen in Arabic on the emulator or the dashboard. Ask for changes until you are satisfied | Fixes, reruns the checks, marks the task done, pushes |
| **3 Merge** | Say yes to the pull request, ask the other developer to review it, then merge | Opens the pull request (the card moves to In Review; after the merge, to Done) |

Then `/tri:go` again.

## 2. The team and the lanes

The lanes follow the two tracks of the design (section 13): each developer owns different folders, so
two sessions never edit the same files.

| Lane | Developer | GitHub | Owns (Phase 2–3) |
| --- | --- | --- | --- |
| **A** Clinical flow | Hamza Almawla | `hamzaalmawla` | App foundation (`mobile/lib/core/`, `mobile/lib/shared/` except grading), login and routing, notifications, Student interface (`features/student/`), sensor images, the Phase 1 wrap-up, production image and deployment |
| **B** Operations | Zainab | `Zainab19hm` | Supervisor interface (`features/supervisor/`), Maintenance interface (`features/maintenance/`), the grade input (`mobile/lib/shared/grading/`) |
| **A and B** | Both | | Staging, the acceptance script and run |

A lane is the default owner of its tasks, not a wall: anyone may claim any ready task. Lane A's first
tasks (the app foundation) unblock most of lane B, so lane B starts with the Phase 1 wrap-up or the
acceptance script while the foundation is built, then takes its screens.

## 3. Review

Every pull request is read by its author and reviewed by the other developer before merging
(CLAUDE.md). The other developer reviews **first, before dependent work starts**, for anything that
changes something both lanes use: `mobile/pubspec.yaml`, `mobile/lib/core/`, the router, the drift
tables, a backend facade or the API.

## 4. Who decides what

| Kind of decision | Who | Claude's part |
| --- | --- | --- |
| How to build a task: structure, names, tests | The developer, with Claude | Decides and builds; says so in one sentence in the pull request if it matters later |
| A new package, a new service, a changed facade or API | The developer, as an ADR in `tri/adr/` in the pull request | Drafts the ADR and builds on it in the same branch |
| A change to the SRS or the design | Both developers; recorded in `docs/decisions.md` | Stops and asks |
| Facts only the clinic or faculty has (chair counts, session times, colours, app name) | Nobody on the team, today | Uses the default, writes "To be confirmed", carries on |

## 5. Rules that stop collisions

1. One task, one branch, one pull request (or one pull request per batch run). Nobody commits to `main`.
2. Migrations of a backend module come only from the lane that owns the module ([contracts.md](../docs/contracts.md)).
3. A task changes only its Expected files. Strings go in the feature's own ARB fragment.
4. One session, one task, one working copy.
5. Never start work whose dependency is not merged; take a ready task from the other lane instead.

## 6. When changes meet anyway

| File | What to do |
| --- | --- |
| `docs/decisions.md`, `tri/DECISIONS.md`, `tri/ASSUMPTIONS.md` | Keep both entries |
| `README.md` | Keep both sides, then reread the section |
| `mobile/pubspec.lock`, `backend/uv.lock` | Take `main`, then regenerate |
| Anything else | Ask Claude to rebase on `main` and explain the conflict; if the two intents differ, talk first |

## 7. Setup

Each developer, once:

1. Clone the repository.
2. Install tri 3.3.0 or later (the repository `Amerkhorsheed/tri` is public, MIT licence):
   ```bash
   git clone https://github.com/Amerkhorsheed/tri.git ~/.tri
   claude plugin marketplace add Amerkhorsheed/tri
   claude plugin install tri@tri
   ```
   Update later with `git -C ~/.tri pull`, `claude plugin marketplace update tri` and `claude plugin update tri@tri`.
3. Install Flutter stable (3.50 or later) and the Android SDK command-line tools; `flutter doctor` must
   show Flutter and the Android toolchain green.
4. Check your row in section 2.

The repository owner, once: add the Trello secrets and variable (README, "Trello board"), and protect
`main` so it accepts changes only through a pull request with passing checks.
