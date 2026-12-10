"""Mirror the tri task register onto the Trello board.

The task files in tasks/ (on main), the claim refs refs/heads/tri/claims/<ID> and the open pull
requests are the truth; the Trello board shows them. Every run computes where each card must be and
moves it there, so running it again never changes anything that is already right.

  Task state                                   Trello list
  ------------------------------------------   -----------
  Status Done on main                          Done (marked complete)
  An open pull request names the task ID       In Review
  A claim ref exists, or Status In Progress    In Progress
  Every dependency Done (ready to claim)       To Do
  Anything else (waiting, Blocked)             Backlog
  Withdrawn                                    archived

One card per task, named "<ID> · <title>". A card for a build prompt ("P2.4 · ...") whose tasks name
it in their "Build prompt" field follows its tasks: Done when all are Done, In Progress when any has
started, To Do when any is ready, else Backlog. No other card is touched.

Run by .github/workflows/trello-mirror.yml. Environment: TRELLO_API_KEY, TRELLO_TOKEN,
TRELLO_BOARD_ID, GITHUB_REPOSITORY, GITHUB_SERVER_URL, GITHUB_TOKEN; optional TRI_ROOT (the
checkout of main holding tasks/, default the current folder) and TRI_CLAIMS (claimed IDs separated
by spaces, else read with `git ls-remote`). Standard library only.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import urllib.parse
import urllib.request
from dataclasses import dataclass, field
from pathlib import Path

TRELLO_API = "https://api.trello.com/1"
GITHUB_API = "https://api.github.com"
SEPARATOR = " · "
ID_RE = re.compile(r"\bT-[0-9A-HJKMNP-TV-Z]{13}\b")
CLAIM_REF_RE = re.compile(r"refs/heads/tri/claims/(T-[0-9A-HJKMNP-TV-Z]{13})$")

BACKLOG, TODO, IN_PROGRESS, IN_REVIEW, DONE = "Backlog", "To Do", "In Progress", "In Review", "Done"
LISTS = (BACKLOG, TODO, IN_PROGRESS, IN_REVIEW, DONE)
ORDER = {name: index for index, name in enumerate(LISTS)}


@dataclass(frozen=True)
class Task:
    id: str
    title: str
    status: str
    path: str
    deps: tuple[str, ...] = ()
    lane: str = "N/A"
    prompt: str = "N/A"
    priority: str = "P1"
    objective: str = ""


@dataclass
class Op:
    kind: str  # create, move, archive
    card_name: str
    list_name: str | None = None
    card_id: str | None = None
    complete: bool = False
    desc: str | None = None


@dataclass
class Plan:
    ops: list[Op] = field(default_factory=list)


def sections(text: str) -> dict[str, str]:
    found: dict[str, str] = {}
    for part in re.split(r"^## ", text, flags=re.M)[1:]:
        name, _, body = part.partition("\n")
        found[name.strip()] = body.strip()
    return found


def parse_task(path: Path, root: Path) -> Task | None:
    text = path.read_text(encoding="utf-8")
    heading = re.search(r"^# (T-[0-9A-Z]+):\s*(.+)$", text, flags=re.M)
    if not heading:
        return None
    task_id, title = heading.group(1), heading.group(2).strip()
    found = sections(text)
    deps = tuple(dict.fromkeys(d for d in ID_RE.findall(found.get("Dependencies", "")) if d != task_id))
    return Task(
        id=task_id,
        title=title,
        status=found.get("Status", "Planned").splitlines()[0].strip(),
        path=path.relative_to(root).as_posix(),
        deps=deps,
        lane=found.get("Lane", "N/A").splitlines()[0].strip(),
        prompt=found.get("Build prompt", "N/A").splitlines()[0].strip(),
        priority=found.get("Priority", "P1").splitlines()[0].strip(),
        objective=found.get("Objective", ""),
    )


def load_tasks(root: Path, task_dir: str = "tasks") -> list[Task]:
    tasks = []
    for path in sorted((root / task_dir).glob("phase-*/T-*.md")):
        task = parse_task(path, root)
        if task:
            tasks.append(task)
    return tasks


def task_list(task: Task, by_id: dict[str, Task], claimed: set[str], in_review: set[str]) -> str | None:
    """The Trello list a task belongs in, or None when its card is archived."""
    if task.status == "Withdrawn":
        return None
    if task.status == "Done":
        return DONE
    if task.id in in_review:
        return IN_REVIEW
    if task.id in claimed or task.status == "In Progress":
        return IN_PROGRESS
    if task.status != "Blocked" and all(
        by_id.get(dep) is None or by_id[dep].status in ("Done", "Withdrawn") for dep in task.deps
    ):
        return TODO
    return BACKLOG


def prompt_list(states: list[str]) -> str:
    """Where a build-prompt card goes, from the lists of its tasks."""
    if states and all(state == DONE for state in states):
        return DONE
    if any(state in (IN_PROGRESS, IN_REVIEW, DONE) for state in states):
        return IN_PROGRESS
    if any(state == TODO for state in states):
        return TODO
    return BACKLOG


def card_key(name: str) -> str | None:
    if SEPARATOR not in name:
        return None
    return name.split(SEPARATOR, 1)[0].strip() or None


def description(task: Task, by_id: dict[str, Task], repo_url: str, branch: str = "main") -> str:
    lines = [
        task.objective,
        "",
        f"**Lane:** {task.lane}",
        f"**Build prompt:** {task.prompt}",
        f"**Priority:** {task.priority}",
        f"**Task file:** {repo_url}/blob/{branch}/{task.path}",
    ]
    if task.deps:
        lines.append("**Depends on:**")
        lines += [f"- {dep} · {by_id[dep].title if dep in by_id else '(unknown)'}" for dep in task.deps]
    lines += ["", "_Kept in step with the tri task register by the trello-mirror workflow. Edit the task file, not this card._"]
    return "\n".join(lines)


def match_list(name: str, lists: dict[str, str]) -> str | None:
    """The board list id whose name starts with one of our list names ("Done ✅" → Done)."""
    for list_name, list_id in lists.items():
        if list_name.strip().lower().startswith(name.lower()):
            return list_id
    return None


def plan(tasks: list[Task], cards: list[dict], list_ids: dict[str, str], claimed: set[str],
         in_review: set[str], repo_url: str) -> Plan:
    by_id = {task.id: task for task in tasks}
    id_to_list = {list_id: name for name in LISTS if (list_id := match_list(name, list_ids))}
    by_key = {}
    for card in cards:
        key = card_key(card["name"])
        if key and not card.get("closed"):
            by_key.setdefault(key, card)
    result = Plan()
    states: dict[str, str | None] = {}

    for task in tasks:
        target = task_list(task, by_id, claimed, in_review)
        states[task.id] = target
        name = f"{task.id}{SEPARATOR}{task.title}"
        card = by_key.get(task.id)
        desc = description(task, by_id, repo_url)
        if target is None:
            if card:
                result.ops.append(Op("archive", card["name"], card_id=card["id"]))
            continue
        if card is None:
            result.ops.append(Op("create", name, target, complete=target == DONE, desc=desc))
            continue
        current = id_to_list.get(card.get("idList"))
        if (current != target or card["name"] != name or bool(card.get("dueComplete")) != (target == DONE)
                or (card.get("desc") or "") != desc):
            result.ops.append(Op("move", name, target, card_id=card["id"], complete=target == DONE, desc=desc))

    prompts: dict[str, list[str]] = {}
    for task in tasks:
        if task.prompt not in ("", "N/A") and states[task.id] is not None:
            prompts.setdefault(task.prompt, []).append(states[task.id])
    for prompt, task_states in prompts.items():
        card = by_key.get(prompt)
        if card is None:
            continue
        target = prompt_list(task_states)
        current = id_to_list.get(card.get("idList"))
        if current != target or bool(card.get("dueComplete")) != (target == DONE):
            result.ops.append(Op("move", card["name"], target, card_id=card["id"], complete=target == DONE))
    return result


class Trello:
    def __init__(self, api_key: str, token: str) -> None:
        self._auth = f'OAuth oauth_consumer_key="{api_key}", oauth_token="{token}"'

    def _call(self, method: str, path: str, params: dict | None = None):
        url = f"{TRELLO_API}{path}"
        data = None
        if params and method == "GET":
            url += "?" + urllib.parse.urlencode(params)
        elif params:
            data = urllib.parse.urlencode(params).encode()
        request = urllib.request.Request(url, data=data, method=method)
        request.add_header("Authorization", self._auth)
        request.add_header("Accept", "application/json")
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.loads(response.read() or b"null")

    def board_id(self, board: str) -> str:
        return self._call("GET", f"/boards/{board}", {"fields": "id"})["id"]

    def cards(self, board_id: str) -> list[dict]:
        return self._call("GET", f"/boards/{board_id}/cards/open", {"fields": "name,idList,desc,dueComplete,closed"})

    def lists(self, board_id: str) -> dict[str, str]:
        return {item["name"]: item["id"] for item in self._call("GET", f"/boards/{board_id}/lists", {"fields": "name"})}

    def apply(self, op: Op, list_ids: dict[str, str]) -> None:
        list_id = match_list(op.list_name, list_ids) if op.list_name else None
        if op.kind == "archive":
            self._call("PUT", f"/cards/{op.card_id}", {"closed": "true"})
            return
        params = {"name": op.card_name, "idList": list_id, "dueComplete": str(op.complete).lower()}
        if op.desc is not None:
            params["desc"] = op.desc
        if op.kind == "create":
            params["pos"] = "bottom"
            self._call("POST", "/cards", params)
        else:
            self._call("PUT", f"/cards/{op.card_id}", params)


def claimed_ids() -> set[str]:
    if "TRI_CLAIMS" in os.environ:
        return set(ID_RE.findall(os.environ["TRI_CLAIMS"]))
    output = subprocess.run(
        ["git", "ls-remote", "--heads", "origin", "refs/heads/tri/claims/*"],
        check=True, capture_output=True, text=True,
    ).stdout
    return {m.group(1) for line in output.splitlines() if (m := CLAIM_REF_RE.search(line.split()[-1]))}


def open_pull_request_ids(repo: str, token: str | None) -> set[str]:
    if not token:
        return set()
    found: set[str] = set()
    page = 1
    while True:
        request = urllib.request.Request(f"{GITHUB_API}/repos/{repo}/pulls?state=open&per_page=100&page={page}")
        request.add_header("Authorization", f"Bearer {token}")
        request.add_header("Accept", "application/vnd.github+json")
        with urllib.request.urlopen(request, timeout=30) as response:
            pulls = json.loads(response.read())
        for pull in pulls:
            if pull["head"]["ref"].startswith("tri/claims/"):
                continue
            found.update(ID_RE.findall(f"{pull['title']}\n{pull.get('body') or ''}"))
        if len(pulls) < 100:
            return found
        page += 1


def main() -> int:
    api_key, token, board = (os.environ.get(k, "") for k in ("TRELLO_API_KEY", "TRELLO_TOKEN", "TRELLO_BOARD_ID"))
    if not (api_key and token and board):
        print("::notice::Trello mirror skipped: set the TRELLO_API_KEY and TRELLO_TOKEN secrets and the "
              "TRELLO_BOARD_ID variable to enable it.")
        return 0
    repo = os.environ.get("GITHUB_REPOSITORY", "")
    repo_url = f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{repo}"
    root = Path(os.environ.get("TRI_ROOT") or ".").resolve()
    tasks = load_tasks(root)
    trello = Trello(api_key, token)
    board_id = trello.board_id(board)
    list_ids = trello.lists(board_id)
    missing = [name for name in LISTS if match_list(name, list_ids) is None]
    if missing:
        print(f"::error::The board has no list starting with: {', '.join(missing)}")
        return 1
    result = plan(tasks, trello.cards(board_id), list_ids, claimed_ids(),
                  open_pull_request_ids(repo, os.environ.get("GITHUB_TOKEN")), repo_url)
    for op in result.ops:
        trello.apply(op, list_ids)
        print(f"{op.kind}: {op.card_name} → {op.list_name or 'archived'}")
    print(f"{len(tasks)} tasks, {len(result.ops)} change(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
