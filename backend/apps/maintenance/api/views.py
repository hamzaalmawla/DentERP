"""Maintenance endpoints (design section 7). Each view checks the role, calls one service or the
query service with the actor, and serializes the DTO it returns. Technicians see no patient
data: no body here carries any. A ticket or chair outside a supervisor's clinics is 404.

``GET /clinics/?with=chair_status`` is served by setup's clinic list (chair status is setup
data); see docs/contracts.md.
"""

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsTechnician, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.maintenance import container
from apps.maintenance.application.dtos import RoundKind, TicketStatus
from apps.maintenance.application.services import (
    FailedCheck,
    MarkExternalCommand,
    OpenTicketCommand,
    ResolveTicketCommand,
    SetChairStatusCommand,
    SubmitRoundCommand,
)
from apps.setup.application.dtos import ChairStatus

from .serializers import (
    ChairHistorySerializer,
    ChairStatusResultSerializer,
    ChairStatusSerializer,
    RoundCreateSerializer,
    RoundSerializer,
    TicketCreateSerializer,
    TicketExternalSerializer,
    TicketResolveSerializer,
    TicketSerializer,
    TicketWithEventsSerializer,
)

TechnicianOrSupervisor = HasAnyRole(RoleCode.TECHNICIAN, RoleCode.SUPERVISOR)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}


def _now():
    return container.clock().now()


def _ticket(ticket, now=None, events=None) -> dict:
    now = now or _now()
    fields = TicketSerializer().fields
    data = {name: getattr(ticket, name) for name in fields if name != "age_days"}
    data["age_days"] = ticket.age_days(now)
    if events is not None:
        data["events"] = [
            {
                "from_status": e.from_status,
                "to_status": e.to_status,
                "by_id": e.by_id,
                "note": e.note,
                "at": e.at,
            }
            for e in events
        ]
        return TicketWithEventsSerializer(data).data
    return TicketSerializer(data).data


def _round(round_) -> dict:
    return RoundSerializer(round_).data


class RoundListView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        operation_id="rounds_create",
        summary="Submit a morning or afternoon round with every chair check",
        description="MT-03, MT-04, US-18, BR-11: every active chair of the clinic is checked "
        "against every checklist item in one call; only the failed checks are sent, so an "
        'empty list is "all OK". A failed check needs a note (note_required) and a fault '
        "category (category_required) and opens a ticket linked to the chair and the round; a "
        "blocking category takes the chair out of service. One round per clinic, kind and day "
        "(round_exists, 409).",
        request=RoundCreateSerializer,
        responses={201: RoundSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request):
        body = RoundCreateSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        round_ = container.submit_round().execute(
            request_actor(request),
            SubmitRoundCommand(
                data["clinic_id"],
                RoundKind(data["kind"]),
                tuple(
                    FailedCheck(
                        f["chair_id"],
                        f["item_id"],
                        f["note"],
                        f["category_id"],
                        tuple(f["media_ids"]),
                    )
                    for f in data["failed"]
                ),
            ),
        )
        return Response(_round(round_), status=201)


class TicketListView(APIView):
    permission_classes = [TechnicianOrSupervisor]

    @extend_schema(
        tags=["maintenance"],
        operation_id="tickets_list",
        summary="Fault tickets: the unresolved ones first, oldest first",
        description="MT-02, MT-05: technicians see every ticket; supervisors the tickets of "
        "their clinics and those they reported. ?status= one status, ?unresolved=1 every "
        "status but resolved, ?clinic= and ?chair= narrow the list. No patient data.",
        parameters=[
            OpenApiParameter("status", OpenApiTypes.STR, enum=[s.value for s in TicketStatus]),
            OpenApiParameter("unresolved", OpenApiTypes.BOOL),
            OpenApiParameter("clinic", OpenApiTypes.INT),
            OpenApiParameter("chair", OpenApiTypes.INT),
        ],
        responses={200: TicketSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        params = request.query_params
        status = params.get("status")
        found = container.queries().tickets(
            request_actor(request),
            status=TicketStatus(status) if status in TicketStatus else None,
            unresolved=params.get("unresolved") in ("1", "true", "True"),
            clinic_id=int(params["clinic"]) if params.get("clinic", "").isdigit() else None,
            chair_id=int(params["chair"]) if params.get("chair", "").isdigit() else None,
        )
        now = _now()
        return Response([_ticket(t, now) for t in found])

    @extend_schema(
        tags=["maintenance"],
        operation_id="tickets_create",
        summary="Report a fault on a chair",
        description="SV-13, MT-05, MT-06, BR-12: a technician, or a supervisor of the chair's "
        "clinic (another clinic's chair: 404), with a note (note_required), the fault "
        "category (category_required, fault_category_not_found) and optional photo ids from "
        "POST /media/. A blocking category takes the chair out of service. The technicians "
        "are told.",
        request=TicketCreateSerializer,
        responses={201: TicketSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request):
        body = TicketCreateSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        ticket = container.open_ticket().execute(
            request_actor(request),
            OpenTicketCommand(
                data["chair_id"], data["category_id"], data["description"], tuple(data["media_ids"])
            ),
        )
        return Response(_ticket(ticket), status=201)


class TicketStartView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        summary="Start work on an open ticket",
        description="MT-05: open → in progress (ticket_status, 409, from any other state).",
        request=None,
        responses={200: TicketSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        return Response(_ticket(container.start_ticket().execute(request_actor(request), pk)))


class TicketExternalView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        summary="Send the repair outside, with a note",
        description="MT-05: in progress → external repair; the ticket becomes external. The "
        "note is required (note_required).",
        request=TicketExternalSerializer,
        responses={200: TicketSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = TicketExternalSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        ticket = container.mark_external().execute(
            request_actor(request), MarkExternalCommand(pk, body.validated_data["note"])
        )
        return Response(_ticket(ticket))


class TicketResolveView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        summary="Resolve a ticket with a repair note",
        description="MT-05, MT-06, US-19: in progress or external repair → resolved, with a "
        "repair note (note_required) and optional photo ids; records who fixed it. The chair "
        "goes back into service when no other blocking ticket is open on it. Whoever reported "
        "it is told.",
        request=TicketResolveSerializer,
        responses={200: TicketSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = TicketResolveSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        ticket = container.resolve_ticket().execute(
            request_actor(request),
            ResolveTicketCommand(pk, data["resolution"], tuple(data["media_ids"])),
        )
        return Response(_ticket(ticket))


class ChairStatusView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        summary="Put a chair in or out of service, with a reason",
        description="MT-07: the reason is required (reason_required). A chair with an open "
        "blocking ticket stays out of service (chair_has_blocking_ticket, 409).",
        request=ChairStatusSerializer,
        responses={200: ChairStatusResultSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = ChairStatusSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        chair = container.set_chair_status().execute(
            request_actor(request),
            SetChairStatusCommand(pk, ChairStatus(data["status"]), data["reason"]),
        )
        return Response(
            ChairStatusResultSerializer(
                {
                    "id": chair.id,
                    "clinic_id": chair.clinic_id,
                    "number": chair.number,
                    "display_name": chair.display_name,
                    "status": chair.status.value,
                    "status_reason": chair.status_reason,
                    "status_since": chair.status_since,
                }
            ).data
        )


class ChairHistoryView(APIView):
    permission_classes = [IsTechnician]

    @extend_schema(
        tags=["maintenance"],
        summary="A chair's rounds and tickets",
        description="MT-08: the rounds the chair was checked in (its checks) and its tickets "
        "with every move, newest first.",
        responses={200: ChairHistorySerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        actor = request_actor(request)
        queries = container.queries()
        history = queries.chair_history(actor, pk)
        now = _now()
        status = ChairStatus.IN_SERVICE if history.in_service else ChairStatus.OUT_OF_SERVICE
        body = {
            "chair_id": history.chair_id,
            "clinic_id": history.clinic_id,
            "status": status.value,
            "rounds": [
                {
                    "round_id": r.id,
                    "day": r.day,
                    "kind": r.kind,
                    "by_id": r.by_id,
                    "submitted_at": r.submitted_at,
                    "late": r.late,
                    "checks": checks,
                }
                for r, checks in history.checks
            ],
            "tickets": [_ticket(t, now, events) for t, events in history.tickets],
        }
        return Response(ChairHistorySerializer(body).data)
