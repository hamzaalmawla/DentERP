"""Tests for trello_sync.py, with an in-memory Trello. Run: python3 -m unittest discover -s .github/scripts"""

import unittest

from trello_sync import (
    Commit,
    card_key,
    group_commits,
    key_for_title,
    pr_number_in,
    sync,
    title_line,
)

REPO = "owner/repo"
REPO_URL = "https://github.com/owner/repo"


def commit(sha: str, message: str) -> Commit:
    return Commit(sha, message, f"{REPO_URL}/commit/{sha}")


class FakeTrello:
    def __init__(self, cards, lists):
        self._cards = cards
        self._lists = lists
        self.posted: dict[str, list[str]] = {}

    def cards(self, board_id):
        return self._cards

    def lists(self, board_id):
        return self._lists

    def comments(self, card_id):
        return self.posted.get(card_id, [])

    def finish(self, card_id, done_list_id):
        next(card for card in self._cards if card["id"] == card_id)["idList"] = done_list_id

    def comment(self, card_id, text):
        self.posted.setdefault(card_id, []).append(text)


def board():
    lists = [{"id": "todo", "name": "To Do (next up)"}, {"id": "done", "name": "Done ✅"}]
    cards = [
        {"id": "c11", "name": "P1.1 · Setup", "idList": "done"},
        {"id": "c15", "name": "P1.5 · Media: photos and X-rays — Track A", "idList": "todo"},
        {"id": "c110", "name": "P1.10 · Notifications — Track B", "idList": "todo"},
        {"id": "info", "name": "ℹ️ How this board works (read first)", "idList": "todo"},
    ]
    return FakeTrello(cards, lists)


class ParsingTests(unittest.TestCase):
    def test_title_of_a_plain_commit_is_its_first_line(self):
        self.assertEqual(title_line("P1.5: media — upload\n\nbody P1.10"), "P1.5: media — upload")

    def test_title_of_a_merge_commit_is_the_pull_request_title(self):
        message = "Merge pull request #11 from owner/branch\n\nP1.5: media — upload"
        self.assertEqual(title_line(message), "P1.5: media — upload")

    def test_pr_number_from_merge_and_squash_commits(self):
        self.assertEqual(pr_number_in("Merge pull request #11 from owner/branch\n\nP1.5: x"), 11)
        self.assertEqual(pr_number_in("P1.5: media (#12)\n\nbody"), 12)
        self.assertIsNone(pr_number_in("P1.5: media"))

    def test_card_key_is_the_text_before_the_separator(self):
        self.assertEqual(card_key("P1.5 · Media"), "P1.5")
        self.assertIsNone(card_key("ℹ️ How this board works"))

    def test_key_must_start_the_title_and_match_whole(self):
        keys = ["P1.1", "P1.10", "P1.5"]
        self.assertEqual(key_for_title("P1.10: notifications", keys), "P1.10")
        self.assertEqual(key_for_title("P1.1: setup", keys), "P1.1")
        self.assertEqual(key_for_title("P1.5 media", keys), "P1.5")
        self.assertIsNone(key_for_title("Fix the P1.5 upload", keys))
        self.assertIsNone(key_for_title("P1.15: nothing", keys))
        self.assertIsNone(key_for_title("P1.1.2 nothing", keys))

    def test_body_mentions_do_not_match_other_cards(self):
        cards = board().cards("b")
        matches = group_commits([commit("a1", "P1.5: media\n\nNotify logs until P1.10.")], cards)
        self.assertEqual(list(matches), ["P1.5"])


class SyncTests(unittest.TestCase):
    def test_merged_task_moves_to_done_with_commit_and_pr_links(self):
        trello = board()
        commits = [
            commit("aaa111", "P1.5: media — upload, signed URLs"),
            commit("bbb222", "Merge pull request #11 from owner/p1-5\n\nP1.5: media — upload"),
        ]
        sync(trello, "b", commits, REPO, REPO_URL, gh_token=None)

        card = next(c for c in trello.cards("b") if c["id"] == "c15")
        self.assertEqual(card["idList"], "done")
        [text] = trello.posted["c15"]
        self.assertIn(f"{REPO_URL}/commit/aaa111", text)
        self.assertIn(f"{REPO_URL}/commit/bbb222", text)
        self.assertIn(f"{REPO_URL}/pull/11", text)
        self.assertNotIn("c110", trello.posted)

    def test_rerun_does_not_comment_the_same_commit_twice(self):
        trello = board()
        commits = [commit("aaa111", "P1.5: media")]
        sync(trello, "b", commits, REPO, REPO_URL, gh_token=None)
        sync(trello, "b", commits, REPO, REPO_URL, gh_token=None)
        self.assertEqual(len(trello.posted["c15"]), 1)

    def test_fix_on_a_done_card_adds_a_comment_and_keeps_it_done(self):
        trello = board()
        sync(trello, "b", [commit("ccc333", "P1.1: fix seed")], REPO, REPO_URL, gh_token=None)
        self.assertIn("ccc333", trello.posted["c11"][0])
        self.assertEqual(next(c for c in trello.cards("b") if c["id"] == "c11")["idList"], "done")

    def test_commits_without_a_card_key_change_nothing(self):
        trello = board()
        sync(trello, "b", [commit("ddd444", "Update README")], REPO, REPO_URL, gh_token=None)
        self.assertEqual(trello.posted, {})

    def test_board_without_a_done_list_fails(self):
        trello = FakeTrello([], [{"id": "todo", "name": "To Do"}])
        with self.assertRaises(SystemExit):
            sync(trello, "b", [], REPO, REPO_URL, gh_token=None)


if __name__ == "__main__":
    unittest.main()
