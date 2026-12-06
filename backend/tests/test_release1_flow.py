"""The whole Release 1 flow end to end (P1.12 step 2), against PostgreSQL.

Every step is an HTTP call made as the user who does it in the clinic: the app roles with their
own JWT (``POST /auth/login/``) and ``X-Active-Role``, reception and the dean through the
dashboard login. Only the starting configuration is loaded directly: the default setup data and
courses (``seed_defaults``, ``seed_academics``), the users, and the enrollments and supervisor
scopes the super admin would enter on the Academic setup screens (through their service).

The real clock of every container is frozen at 09:00 in Damascus on Tuesday 1 December 2026
(06:00 UTC), in the current term and inside the first session of each clinic, so the test gives
the same answer at any time of day. Notifications are written after the commit
(``on_commit``); each call runs its commit callbacks, as a real request does.
"""

from datetime import UTC, datetime
from io import StringIO

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.core.management import call_command
from django.test import Client

from apps.academics import container as academics
from apps.academics.application.services import SaveRecordCommand
from apps.academics.domain.records import Table
from apps.accounts.models import Role, User, UserRole
from apps.accounts.testing.api import bearer, login
from apps.core.application.dtos import Actor
from apps.core.infrastructure.request_context import acting_as
from apps.core.testing import FixedClock
from apps.media.testing import jpeg_with_metadata
from apps.patients.models import Patient
from apps.setup.models import Clinic

pytestmark = pytest.mark.django_db

PASSWORD = "Strong-Pass-2026"
# 09:00 in Damascus (UTC+3): the first session of both clinics (08:00 to 09:30) runs.
MOMENT = datetime(2026, 12, 1, 6, 0, tzinfo=UTC)
BOARD_DATA = "/dashboard/live-chairs/data/"


@pytest.fixture(autouse=True)
def frozen_clock(monkeypatch):
    from apps.core import container as core

    clock = FixedClock(MOMENT)
    monkeypatch.setattr(core, "clock", lambda: clock)
    return clock


class Flow:
    """The clinic: its configuration, its people and a way to act as each of them."""

    def __init__(self, capture):
        self._capture = capture
        with acting_as(None):
            call_command("seed_defaults", stdout=StringIO())
            call_command("seed_academics", stdout=StringIO())
        self.diagnosis_clinic = Clinic.objects.get(type="diagnosis")
        self.endo_clinic = Clinic.objects.get(type="treatment")
        self.admin = self._user("admin", "super_admin")
        self.reception = self._user("reception", "reception")
        self.dean = self._user("dean", "dean")
        self.technician = self._user("tech", "technician")
        self.diag_supervisor = self._user("diag_sup", "supervisor")
        self.endo_supervisor = self._user("endo_sup", "supervisor")
        self.student = self._user("student", "student", university_id="202100001")
        self.classmate = self._user("classmate", "student", university_id="202100002")
        for supervisor, clinic in (
            (self.diag_supervisor, self.diagnosis_clinic),
            (self.endo_supervisor, self.endo_clinic),
        ):
            self._save(Table.SUPERVISOR_SCOPE, supervisor_id=supervisor.pk, clinic_id=clinic.pk)
        for student in (self.student, self.classmate):
            for clinic in (self.diagnosis_clinic, self.endo_clinic):
                [course] = academics.facade().courses_in_clinic(clinic.pk)
                self._save(Table.ENROLLMENT, student_id=student.pk, course_id=course.id)

    def _user(self, username, role, **fields):
        user = User.objects.create_user(
            username, PASSWORD, full_name_ar=f"مستخدم {username}", **fields
        )
        # get_or_create: a transactional test before this one may have emptied the table.
        record, _new = Role.objects.get_or_create(
            code=role, defaults={"name_ar": role, "name_en": role}
        )
        UserRole.objects.create(user=user, role=record)
        return user

    def _save(self, table, **values):
        with acting_as(self.admin.pk):
            academics.save_record().execute(
                Actor(self.admin.pk, "super_admin"), SaveRecordCommand(table, values)
            )

    def app(self, user, role):
        """The app as ``user``: a real login, then the token and ``X-Active-Role``."""
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return Committed(bearer(response.json()["access"], role=role), self._capture, json=True)

    def dashboard(self, user):
        """The dashboard as ``user``, through its login form."""
        client = Client(HTTP_ACCEPT_LANGUAGE="en")
        response = client.post(
            "/dashboard/login/", {"username": user.username, "password": PASSWORD}
        )
        assert response.status_code == 302, response.content
        return Committed(client, self._capture, json=False)


class Committed:
    """A client whose every call runs the commit callbacks (notifications), like a request."""

    def __init__(self, client, capture, *, json: bool):
        self._client = client
        self._capture = capture
        self._json = json  # the API takes JSON bodies; the dashboard takes forms

    def __getattr__(self, method):
        call = getattr(self._client, method)

        def run(*args, **kwargs):
            if self._json and method != "get":
                kwargs.setdefault("format", "json")
            with self._capture(execute=True):
                return call(*args, **kwargs)

        return run


@pytest.fixture
def flow(django_capture_on_commit_callbacks):
    return Flow(django_capture_on_commit_callbacks)


def ok(response, status=200):
    assert response.status_code == status, (response.status_code, response.content[:500])
    return response.json() if response.content else None


def notifications(client):
    """The types of the user's notifications, newest first."""
    return [item["type"] for item in ok(client.get("/api/v1/notifications/"))["results"]]


def _complete_f1(lookups, treatment_type_id):
    """Every section the submit guard needs (design section 9), from the lookups."""
    return {
        "chief_complaint": "ألم عند المضغ",
        "medical_history": [
            {"item_id": item["id"], "answer": "no"}
            if item["answer_type"] != "text"
            else {"item_id": item["id"], "answer": "لا يوجد"}
            for item in lookups["medical_history_items"]
        ],
        "tooth_findings": [{"tooth": 36, "code_id": lookups["tooth_codes"][0]["id"]}],
        "soft_tissue_findings": [
            {"site_id": site["id"], "is_normal": True} for site in lookups["soft_tissue_sites"]
        ],
        "index_scores": [
            {"definition_id": d["id"], "score": d["min_score"]}
            for d in lookups["index_definitions"]
        ],
        "diagnosis_text": "التهاب لب غير ردود في الرحى 36",
        "plan_items": [{"treatment_type_id": treatment_type_id, "teeth": [36]}],
    }


def _upload(client, patient_id, kind):
    body = {
        "file": SimpleUploadedFile(f"{kind}.jpg", jpeg_with_metadata(), "image/jpeg"),
        "kind": kind,
        "patient_id": patient_id,
    }
    return ok(client.post("/api/v1/media/", body, format="multipart"), 201)["id"]


def test_release1_patient_flow_from_reception_to_a_completed_case(flow):
    reception = flow.dashboard(flow.reception)
    diag_sup = flow.app(flow.diag_supervisor, "supervisor")
    endo_sup = flow.app(flow.endo_supervisor, "supervisor")
    student = flow.app(flow.student, "student")

    # Reception registers the patient and sends them to the diagnosis clinic (US-09).
    registered = reception.post(
        "/dashboard/patients/patient/add/",
        {
            "full_name": "سامر خالد الحلبي",
            "national_id": "01020304050",
            "date_of_birth": "1988-03-14",
            "sex": "male",
            "job": "مدرس",
            "phone": "0933123456",
            "address": "دمشق، المزة",
        },
    )
    assert registered.status_code == 302, registered.content[:500]
    patient = Patient.objects.get(national_id="01020304050")
    sent = reception.post(
        f"/dashboard/patients/patient/{patient.pk}/send-to-queue/",
        {"clinic_id": flow.diagnosis_clinic.pk},
    )
    assert sent.status_code == 302, sent.content[:500]

    # The diagnosis supervisor sees the patient waiting and assigns a student (US-10).
    queue = ok(diag_sup.get("/api/v1/diagnosis-queue/"))
    entry = next(e for e in queue if e["patient"]["id"] == patient.pk)
    assert entry["status"] == "waiting"
    ok(
        diag_sup.post(
            f"/api/v1/diagnosis-queue/{entry['id']}/assign/", {"student_id": flow.student.pk}
        )
    )
    assert notifications(student) == ["patient_assigned"]

    # The student fills the F1 form and submits it (US-11, ST-05, ST-06).
    lookups = ok(student.get("/api/v1/lookups/"))
    endo_department = flow.endo_clinic.department_id
    treatment = next(t for t in lookups["treatment_types"] if t["department_id"] == endo_department)
    draft = ok(student.post("/api/v1/diagnoses/", {"patient_id": patient.pk}), 201)
    url = f"/api/v1/diagnoses/{draft['id']}/"
    ok(student.patch(url, _complete_f1(lookups, treatment["id"])))
    submit = {"supervisor_id": flow.diag_supervisor.pk}
    assert ok(student.post(url + "submit/", submit))["status"] == "submitted"
    assert notifications(diag_sup) == ["diagnosis_submitted"]

    # The supervisor returns it with a comment; the student corrects and resubmits
    # (US-13, SV-04, ST-06).
    returned = ok(diag_sup.post(url + "return/", {"comment": "أكمل وصف الألم"}))
    assert returned["status"] == "returned"
    assert notifications(student)[0] == "diagnosis_returned"
    ok(student.patch(url, {"chief_complaint": "ألم ليلي عفوي عند المضغ"}))
    assert ok(student.post(url + "submit/", submit))["status"] == "submitted"
    assert notifications(diag_sup) == ["diagnosis_submitted", "diagnosis_submitted"]

    # Approved: locked from now on (US-13, BR-07).
    approved = ok(diag_sup.post(url + "approve/"))
    assert approved["status"] == "approved"
    assert notifications(student)[0] == "diagnosis_approved"
    locked = student.patch(url, {"chief_complaint": "x"})
    assert (locked.status_code, locked.json()["code"]) == (409, "diagnosis_locked")

    # The plan item goes to the Endodontics clinic (US-14).
    item = approved["plan_items"][0]
    referral = ok(
        diag_sup.post(
            "/api/v1/referrals/",
            {
                "diagnosis_id": draft["id"],
                "plan_item_ids": [item["id"]],
                "to_clinic_id": flow.endo_clinic.pk,
                "procedure": "معالجة لبية للرحى 36",
            },
        ),
        201,
    )
    assert notifications(endo_sup) == ["referral_received"]

    # The Endodontics supervisor accepts it and assigns an eligible student (US-15, BR-05).
    inbox = ok(endo_sup.get("/api/v1/referrals/?direction=in"))
    assert [r["id"] for r in inbox] == [referral["id"]]
    assert ok(endo_sup.post(f"/api/v1/referrals/{referral['id']}/accept/"))["status"] == "accepted"
    assert notifications(diag_sup)[0] == "referral_accepted"
    eligible = ok(endo_sup.get(f"/api/v1/referrals/{referral['id']}/eligible-students/"))
    assert flow.student.pk in {s["student_id"] for s in eligible}
    assigned = ok(
        endo_sup.post(
            f"/api/v1/referrals/{referral['id']}/assign/", {"student_id": flow.student.pk}
        )
    )
    assert notifications(student)[0] == "referral_assigned"

    # The student treats the case step by step with photos; each step is approved and graded
    # (ST-08, ST-09, SV-07).
    case_url = f"/api/v1/cases/{assigned['case_id']}/"
    case = ok(student.get(case_url))
    assert case["case"]["patient_id"] == patient.pk
    assert case["steps"]
    for number, step in enumerate(case["steps"], start=1):
        # The first step always carries a photo; the others what their template asks for.
        kinds = {"photo"} if step["photo_required"] or number == 1 else set()
        kinds |= {"xray"} if step["xray_required"] else set()
        media_ids = [_upload(student, patient.pk, kind) for kind in sorted(kinds)]
        submitted = ok(
            student.post(
                f"/api/v1/steps/{step['id']}/submit/",
                {"note": f"الخطوة {number}", "media_ids": media_ids},
            )
        )
        assert submitted["status"] == "submitted"
        assert notifications(endo_sup)[0] == "step_submitted"
        approval = ok(endo_sup.post(f"/api/v1/steps/{step['id']}/approve/", {"grade_value": "90"}))
        assert approval["status"] == "approved"
        assert notifications(student)[0] == "step_approved"
    assert ok(student.get(case_url))["ready_to_complete"] is True

    # The supervisor confirms the case complete; the referral is closed and the referring
    # clinic is told (US-16, SV-08, BR-08).
    done = ok(endo_sup.post(f"{case_url}complete/"))
    assert done["case"]["status"] == "completed"
    assert "case_completed" in notifications(diag_sup)
    out = ok(diag_sup.get("/api/v1/referrals/?direction=out"))
    assert next(r for r in out if r["id"] == referral["id"])["status"] == "completed"


def _board_chair(board, clinic_id, chair_id):
    clinic = next(c for c in ok(board.get(BOARD_DATA))["clinics"] if c["id"] == clinic_id)
    return next(c for c in clinic["chairs"] if c["id"] == chair_id)


def test_release1_technician_round_with_one_fault_to_a_fixed_chair(flow):
    tech = flow.app(flow.technician, "technician")
    endo_sup = flow.app(flow.endo_supervisor, "supervisor")
    lookups = ok(tech.get("/api/v1/lookups/"))
    blocking = next(c for c in lookups["fault_categories"] if c["blocks_chair"])
    item = lookups["checklist_items"][0]
    now_url = f"/api/v1/clinics/{flow.endo_clinic.pk}/chairs/now/"
    chair = ok(endo_sup.get(now_url))["chairs"][0]

    # The morning round: every chair checked in one request, one fault (US-18, MT-03, MT-04).
    round_ = ok(
        tech.post(
            "/api/v1/rounds/",
            {
                "clinic_id": flow.endo_clinic.pk,
                "kind": "morning",
                "failed": [
                    {
                        "chair_id": chair["id"],
                        "item_id": item["id"],
                        "note": "تسريب ماء من وحدة الشفط",
                        "category_id": blocking["id"],
                    }
                ],
            },
        ),
        201,
    )
    assert round_["failed_checks"] == 1
    [ticket_id] = round_["ticket_ids"]

    # The fault opened a ticket and took the chair out of service (BR-12).
    tickets = ok(tech.get("/api/v1/tickets/"))
    tickets = tickets["results"] if isinstance(tickets, dict) else tickets
    assert next(t for t in tickets if t["id"] == ticket_id)["status"] == "open"
    now = ok(endo_sup.get(now_url))
    assert next(c for c in now["chairs"] if c["id"] == chair["id"])["state"] == "out_of_service"

    # The technician works the ticket: the chair is back in service (US-19, MT-05).
    assert ok(tech.post(f"/api/v1/tickets/{ticket_id}/start/"))["status"] == "in_progress"
    resolved = ok(
        tech.post(f"/api/v1/tickets/{ticket_id}/resolve/", {"resolution": "تبديل الوصلة"})
    )
    assert resolved["status"] == "resolved"
    now = ok(endo_sup.get(now_url))
    assert next(c for c in now["chairs"] if c["id"] == chair["id"])["state"] == "available"
    history = ok(tech.get(f"/api/v1/chairs/{chair['id']}/history/"))
    assert history


def test_release1_chairs_on_the_deans_live_board(flow):
    endo_sup = flow.app(flow.endo_supervisor, "supervisor")
    tech = flow.app(flow.technician, "technician")
    board = flow.dashboard(flow.dean)
    clinic_id = flow.endo_clinic.pk
    chairs = ok(endo_sup.get(f"/api/v1/clinics/{clinic_id}/chairs/now/"))["chairs"]
    seat, broken = chairs[0]["id"], chairs[1]["id"]
    assert _board_chair(board, clinic_id, seat)["state"] == "available"

    # The supervisor seats a student: the dean's board shows the chair busy (US-26, US-25).
    ok(endo_sup.post(f"/api/v1/chairs/{seat}/seat/", {"student_ids": [flow.student.pk]}), 201)
    assert _board_chair(board, clinic_id, seat)["state"] == "busy"

    # Freed: available again.
    ok(endo_sup.post(f"/api/v1/chairs/{seat}/free/"))
    assert _board_chair(board, clinic_id, seat)["state"] == "available"

    # A chair taken out of service shows out of service with its reason (US-25, MT-06).
    ok(
        tech.post(
            f"/api/v1/chairs/{broken}/status/",
            {"status": "out_of_service", "reason": "عطل في الضاغط"},
        )
    )
    shown = _board_chair(board, clinic_id, broken)
    assert (shown["state"], shown["status_reason"]) == ("out_of_service", "عطل في الضاغط")
