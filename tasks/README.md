# Task Register

Every piece of work left in Release 1 is one task file here, run with [tri](../AGENTS.md). The build
prompts in [docs/build-prompts.md](../docs/build-prompts.md) are the specifications these tasks came
from; each task names its prompt in its **Build prompt** field.

| | |
| --- | --- |
| How the two of us work in parallel | [TEAM.md](TEAM.md) |
| Rules for every change | [AGENTS.md](../AGENTS.md), [CLAUDE.md](../CLAUDE.md) |
| The board everyone sees | [Trello](https://trello.com/b/XPP79w6H/denterp-spu-dental-clinic-system-release-1) |

## Live status

Status changes many times a day on different branches, so it is read from the register, never from
this page.

| Question | Command |
| --- | --- |
| What can I start now? | `/tri:next`, or `node ~/.tri/scripts/tri.mjs next` |
| Who is doing what, what is the longest chain? | `/tri:status`, or `node ~/.tri/scripts/tri.mjs status` |
| A visual board with lanes and dependencies | `/tri:visualize`, or `node ~/.tri/scripts/tri.mjs visualize` |
| The same for everyone, without tri installed | The Trello board |

## How Trello stays in step

`.github/workflows/trello-mirror.yml` runs on every push to `main`, every claim ref created or
deleted, every pull request opened, edited or closed, every 30 minutes, and by hand. It gives each
task one card, `<ID> · <title>`, and puts it in the list that matches its state:

| Task | Trello list |
| --- | --- |
| Status Done on `main` | Done ✅ (complete) |
| An open pull request whose title or description names the task ID | In Review (PR open) |
| Claimed (`refs/heads/tri/claims/<ID>` exists) | In Progress |
| Every dependency done | To Do (next up) |
| Waiting for a dependency, or Blocked | Backlog |
| Withdrawn | archived |

The build-prompt cards (`P2.4 · …`) follow their tasks: Done when all are done, In Progress when any
has started. The P0 and P1 cards and the deferred R2 cards are left as they are. The card is a mirror:
change the task file, not the card.

## Phases

| Folder | What | Tasks |
| --- | --- | --- |
| `phase-01-release1-wrapup` | P1.13 sensor bridge link, the two open pull requests, turning on the Trello mirror | 3 |
| `phase-02-mobile` | The Flutter app: foundation (P2.1–P2.3), Student (P2.4, P2.5, P2.10), Supervisor (P2.6–P2.8), Maintenance (P2.9), iPhone PWA (P2.11, proposed) | 34, and those added since |
| `phase-03-integration` | Production image, compose, deploy, staging, acceptance (P3.1, P3.2) | 8 |

Longest chain when the register was created: 10 tasks (app skeleton → theme → shared widgets → login →
router → … → integration tests → acceptance run). After the router is merged, up to 15 tasks are ready
at once.
