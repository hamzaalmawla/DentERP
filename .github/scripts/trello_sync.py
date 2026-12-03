"""Close the Trello card of each task whose commit reaches main.

Run by .github/workflows/trello-sync.yml on every push to main. For each pushed commit it reads
the title line (for a "Merge pull request #N" commit, the pull request title under it) and looks
for a card whose key starts that title. The key is the part of the card name before " · ", for
example "P1.5" in "P1.5 · Media: photos and X-rays — Track A". A matching card is moved to the
"Done" list, marked complete, and gets a comment with the commit and pull request links.

Only the start of the title counts, so a commit body that mentions another task ("until P1.10")
never closes that task's card. A commit already linked on a card is not commented twice.

Environment: TRELLO_API_KEY, TRELLO_TOKEN, TRELLO_BOARD_ID (id or short link),
GITHUB_EVENT_PATH, GITHUB_REPOSITORY, GITHUB_SERVER_URL and, for pull requests found through the
API, GITHUB_TOKEN. Standard library only.
"""

from __future__ import annotations

import json
import os
import re
import sys
import urllib.parse
import urllib.request
from dataclasses import dataclass, field

TRELLO_API = "https://api.trello.com/1"
GITHUB_API = "https://api.github.com"
KEY_SEPARATOR = " · "
DONE_LIST_PREFIX = "Done"

MERGE_RE = re.compile(r"^Merge pull request #(\d+)\b")
SQUASH_PR_RE = re.compile(r"\(#(\d+)\)\s*$")


@dataclass(frozen=True)
class Commit:
    sha: str
    message: str
    url: str


@dataclass
class Match:
    card: dict
    commits: list[Commit] = field(default_factory=list)
    pr_number: int | None = None


def title_line(message: str) -> str:
    """The commit's title: its first line, or the PR title under a GitHub merge subject."""
    lines = [line.strip() for line in message.strip().splitlines()]
    if not lines:
        return ""
    if MERGE_RE.match(lines[0]):
        for line in lines[1:]:
            if line:
                return line
    return lines[0]


def pr_number_in(message: str) -> int | None:
    """The PR number GitHub writes into merge and squash commit messages, if any."""
    first = message.strip().splitlines()[0] if message.strip() else ""
    for pattern in (MERGE_RE, SQUASH_PR_RE):
        found = pattern.search(first)
        if found:
            return int(found.group(1))
    return None


def card_key(card_name: str) -> str | None:
    if KEY_SEPARATOR not in card_name:
        return None
    key = card_name.split(KEY_SEPARATOR, 1)[0].strip()
    return key or None


def key_for_title(title: str, keys: list[str]) -> str | None:
    """The card key the title starts with: "P1.5: media" -> "P1.5"; never "P1.1" for "P1.10"."""
    for key in sorted(keys, key=len, reverse=True):
        if re.match(rf"{re.escape(key)}(?![\w.])", title):
            return key
    return None


def group_commits(commits: list[Commit], cards: list[dict]) -> dict[str, Match]:
    by_key = {key: card for card in cards if (key := card_key(card["name"]))}
    matches: dict[str, Match] = {}
    for commit in commits:
        key = key_for_title(title_line(commit.message), list(by_key))
        if key is None:
            continue
        match = matches.setdefault(key, Match(card=by_key[key]))
        match.commits.append(commit)
        match.pr_number = match.pr_number or pr_number_in(commit.message)
    return matches


def comment_text(match: Match, repo_url: str) -> str:
    lines = ["✅ Done — merged to main."]
    for commit in match.commits:
        subject = commit.message.strip().splitlines()[0]
        lines.append(f"Commit: {commit.url} — {subject}")
    if match.pr_number is not None:
        lines.append(f"PR: {repo_url}/pull/{match.pr_number}")
    return "\n".join(lines)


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

    def cards(self, board_id: str) -> list[dict]:
        return self._call("GET", f"/boards/{board_id}/cards", {"fields": "name,idList"})

    def lists(self, board_id: str) -> list[dict]:
        return self._call("GET", f"/boards/{board_id}/lists", {"fields": "name"})

    def comments(self, card_id: str) -> list[str]:
        actions = self._call("GET", f"/cards/{card_id}/actions", {"filter": "commentCard"})
        return [action["data"]["text"] for action in actions]

    def finish(self, card_id: str, done_list_id: str) -> None:
        self._call(
            "PUT", f"/cards/{card_id}", {"idList": done_list_id, "dueComplete": "true", "pos": "bottom"}
        )

    def comment(self, card_id: str, text: str) -> None:
        self._call("POST", f"/cards/{card_id}/actions/comments", {"text": text})


def pr_number_from_api(repo: str, sha: str, token: str | None) -> int | None:
    if not token:
        return None
    request = urllib.request.Request(f"{GITHUB_API}/repos/{repo}/commits/{sha}/pulls")
    request.add_header("Authorization", f"Bearer {token}")
    request.add_header("Accept", "application/vnd.github+json")
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            pulls = json.loads(response.read())
    except OSError as error:
        print(f"::warning::Could not look up the pull request of {sha[:7]}: {error}")
        return None
    merged = [pull for pull in pulls if pull.get("merged_at")]
    return (merged or pulls or [{}])[0].get("number")


def sync(trello, board_id: str, commits: list[Commit], repo: str, repo_url: str, gh_token):
    cards = trello.cards(board_id)
    done = next((lst for lst in trello.lists(board_id) if lst["name"].startswith(DONE_LIST_PREFIX)), None)
    if done is None:
        raise SystemExit(f'No list starting with "{DONE_LIST_PREFIX}" on the board.')

    matches = group_commits(commits, cards)
    if not matches:
        print("No pushed commit starts with a card key; nothing to update.")
    for key, match in matches.items():
        card = match.card
        if match.pr_number is None:
            match.pr_number = pr_number_from_api(repo, match.commits[-1].sha, gh_token)
        posted = "\n".join(trello.comments(card["id"]))
        match.commits = [commit for commit in match.commits if commit.sha not in posted]
        if card["idList"] != done["id"]:
            trello.finish(card["id"], done["id"])
            print(f"{key}: moved to {done['name']} and marked complete.")
        if match.commits:
            trello.comment(card["id"], comment_text(match, repo_url))
            print(f"{key}: commented {len(match.commits)} commit link(s).")
        else:
            print(f"{key}: commits already linked; no new comment.")
    return matches


def main() -> int:
    api_key, token = os.environ.get("TRELLO_API_KEY"), os.environ.get("TRELLO_TOKEN")
    board_id = os.environ.get("TRELLO_BOARD_ID")
    if not (api_key and token and board_id):
        print(
            "::notice::Trello sync skipped: set the TRELLO_API_KEY and TRELLO_TOKEN secrets "
            "and the TRELLO_BOARD_ID variable to enable it."
        )
        return 0

    with open(os.environ["GITHUB_EVENT_PATH"], encoding="utf-8") as handle:
        event = json.load(handle)
    commits = [Commit(c["id"], c["message"], c["url"]) for c in event.get("commits", [])]
    repo = os.environ["GITHUB_REPOSITORY"]
    repo_url = f"{os.environ.get('GITHUB_SERVER_URL', 'https://github.com')}/{repo}"
    sync(Trello(api_key, token), board_id, commits, repo, repo_url, os.environ.get("GITHUB_TOKEN"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
