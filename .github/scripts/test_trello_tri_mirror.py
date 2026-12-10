import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import trello_tri_mirror as m  # noqa: E402

A = "T-AAAAAAAAAAAAA"
B = "T-BBBBBBBBBBBBB"
C = "T-CCCCCCCCCCCCC"
LISTS = {"Backlog": "l0", "To Do (next up)": "l1", "In Progress": "l2", "In Review (PR open)": "l3", "Done ✅": "l4"}
REPO = "https://github.com/o/r"


def task(tid, status="Planned", deps=(), prompt="N/A"):
    return m.Task(id=tid, title=f"title {tid[-1]}", status=status, path=f"tasks/phase-02/{tid}.md",
                  deps=tuple(deps), prompt=prompt, objective="obj")


def card_for(t, list_id, tasks, done=False, cid="c1"):
    by_id = {x.id: x for x in tasks}
    return {"id": cid, "name": f"{t.id} · {t.title}", "idList": list_id, "dueComplete": done,
            "desc": m.description(t, by_id, REPO)}


class ParseTests(unittest.TestCase):
    def test_parses_sections_deps_and_ignores_self(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "tasks" / "phase-02-mobile" / f"{A}.md"
            path.parent.mkdir(parents=True)
            path.write_text(
                f"# {A}: Login\n\n## Status\n\nIn Progress\n\n## Lane\n\nA: Clinical\n\n## Build prompt\n\nP2.2\n\n"
                f"## Dependencies\n\n- {B} (x)\n- {A}\n\n## Objective\n\nUsers log in.\n",
                encoding="utf-8")
            [t] = m.load_tasks(root)
        self.assertEqual((t.id, t.title, t.status, t.prompt, t.deps), (A, "Login", "In Progress", "P2.2", (B,)))
        self.assertEqual(t.path, f"tasks/phase-02-mobile/{A}.md")


class ListTests(unittest.TestCase):
    def setUp(self):
        self.tasks = [task(A, "Done"), task(B, deps=[A]), task(C, deps=[B])]
        self.by_id = {t.id: t for t in self.tasks}

    def where(self, tid, claimed=(), review=()):
        return m.task_list(self.by_id[tid], self.by_id, set(claimed), set(review))

    def test_states(self):
        self.assertEqual(self.where(A), m.DONE)
        self.assertEqual(self.where(B), m.TODO)
        self.assertEqual(self.where(C), m.BACKLOG)
        self.assertEqual(self.where(B, claimed=[B]), m.IN_PROGRESS)
        self.assertEqual(self.where(B, claimed=[B], review=[B]), m.IN_REVIEW)

    def test_done_wins_over_open_pull_request(self):
        self.assertEqual(self.where(A, review=[A]), m.DONE)

    def test_blocked_ready_task_stays_in_backlog(self):
        self.by_id[B] = task(B, "Blocked", deps=[A])
        self.assertEqual(self.where(B), m.BACKLOG)

    def test_withdrawn_dependency_does_not_block(self):
        self.by_id[A] = task(A, "Withdrawn")
        self.assertEqual(self.where(B), m.TODO)
        self.assertIsNone(self.where(A))

    def test_prompt_card_aggregate(self):
        self.assertEqual(m.prompt_list([m.DONE, m.DONE]), m.DONE)
        self.assertEqual(m.prompt_list([m.DONE, m.BACKLOG]), m.IN_PROGRESS)
        self.assertEqual(m.prompt_list([m.TODO, m.BACKLOG]), m.TODO)
        self.assertEqual(m.prompt_list([m.BACKLOG]), m.BACKLOG)


class PlanTests(unittest.TestCase):
    def test_creates_missing_cards_in_the_right_lists(self):
        tasks = [task(A, "Done"), task(B, deps=[A])]
        ops = m.plan(tasks, [], LISTS, set(), set(), REPO).ops
        self.assertEqual([(o.kind, o.card_name, o.list_name, o.complete) for o in ops],
                         [("create", f"{A} · title A", m.DONE, True), ("create", f"{B} · title B", m.TODO, False)])
        self.assertIn(f"{REPO}/blob/main/tasks/phase-02/{A}.md", ops[0].desc)

    def test_second_run_changes_nothing(self):
        tasks = [task(A, "Done"), task(B, deps=[A])]
        cards = [card_for(tasks[0], "l4", tasks, done=True, cid="c1"), card_for(tasks[1], "l1", tasks, cid="c2")]
        self.assertEqual(m.plan(tasks, cards, LISTS, set(), set(), REPO).ops, [])

    def test_claim_moves_card_to_in_progress(self):
        tasks = [task(A)]
        cards = [card_for(tasks[0], "l1", tasks)]
        [op] = m.plan(tasks, cards, LISTS, {A}, set(), REPO).ops
        self.assertEqual((op.kind, op.card_id, op.list_name), ("move", "c1", m.IN_PROGRESS))

    def test_withdrawn_task_card_is_archived(self):
        tasks = [task(A, "Withdrawn")]
        [op] = m.plan(tasks, [card_for(tasks[0], "l0", tasks)], LISTS, set(), set(), REPO).ops
        self.assertEqual(op.kind, "archive")

    def test_build_prompt_card_follows_its_tasks_and_others_are_untouched(self):
        tasks = [task(A, "Done", prompt="P2.4"), task(B, deps=[A], prompt="P2.4")]
        cards = [card_for(tasks[0], "l4", tasks, done=True, cid="c1"), card_for(tasks[1], "l1", tasks, cid="c2"),
                 {"id": "p", "name": "P2.4 · Student — Diagnosis", "idList": "l0", "dueComplete": False},
                 {"id": "x", "name": "P1.3 · Patients", "idList": "l4", "dueComplete": True},
                 {"id": "y", "name": "ℹ️ How this board works", "idList": "l0"}]
        [op] = m.plan(tasks, cards, LISTS, set(), set(), REPO).ops
        self.assertEqual((op.card_id, op.list_name, op.desc), ("p", m.IN_PROGRESS, None))

    def test_list_names_match_by_prefix(self):
        self.assertEqual(m.match_list(m.DONE, LISTS), "l4")
        self.assertEqual(m.match_list(m.IN_REVIEW, LISTS), "l3")
        self.assertIsNone(m.match_list(m.DONE, {"Backlog": "l0"}))


if __name__ == "__main__":
    unittest.main()
