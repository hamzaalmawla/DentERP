"""Referrals endpoints (design section 7). Each view checks the role, calls one service or the
query service with the actor, and serializes the DTO it returns. A referral outside the
supervisor's clinics, or a patient not assigned to the student, is 404 (design section 8)."""

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import IsStudent, IsSupervisor
from apps.core.api.serializers import ErrorSerializer
from apps.referrals import container
from apps.referrals.application.dtos import NamedReferralDTO, ReferralStatus
from apps.referrals.application.services import (
    AcceptReferralCommand,
    AssignReferralCommand,
    CreateReferralCommand,
    RejectReferralCommand,
)

from .serializers import (
    CandidateSerializer,
    ReferralAssignedSerializer,
    ReferralAssignSerializer,
    ReferralCreateSerializer,
    ReferralRejectSerializer,
    ReferralSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}


def _now():
    return container.clock().now()


def _referral(referral, now=None, **extra) -> dict:
    """The referral as the API answers it, with its patient's name (P1.17)."""
    if not isinstance(referral, NamedReferralDTO):
        [referral] = container.queries().with_patient_names([referral])
    now = now or _now()
    data = {
        **{
            name: getattr(referral, name)
            for name in ReferralSerializer().fields
            if name != "age_days"
        },
        "age_days": referral.age_days(now),
        **extra,
    }
    serializer = ReferralAssignedSerializer if "case_id" in extra else ReferralSerializer
    return serializer(data).data


class ReferralListView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["referrals"],
        operation_id="referrals_list",
        summary="My clinics' referral inbox (in) or sent list (out)",
        description="SV-06: ?direction=in the referrals sent to my clinics, out those sent from "
        "them, both when left out; ?status= one status. Newest first.",
        parameters=[
            OpenApiParameter("direction", OpenApiTypes.STR, enum=["in", "out"]),
            OpenApiParameter("status", OpenApiTypes.STR, enum=[s.value for s in ReferralStatus]),
        ],
        responses={200: ReferralSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        direction = request.query_params.get("direction")
        status = request.query_params.get("status")
        queries = container.queries()
        found = queries.with_patient_names(
            queries.referrals(
                request_actor(request),
                direction=direction if direction in ("in", "out") else None,
                status=ReferralStatus(status) if status in ReferralStatus else None,
            )
        )
        now = _now()
        return Response([_referral(r, now) for r in found])

    @extend_schema(
        tags=["referrals"],
        operation_id="referrals_create",
        summary="Refer plan items of an approved diagnosis to a clinic",
        description="SV-05, US-14, BR-04: a supervisor of the diagnosis' clinic; the diagnosis "
        "is approved (diagnosis_not_approved); every item belongs to it "
        "(plan_item_not_in_diagnosis) and is in no open referral (plan_item_in_open_referral); "
        "the clinic is a treatment clinic (clinic_not_treatment) of the items' department "
        "(clinic_department_mismatch). The items become referred and the receiving clinic's "
        "supervisors are told.",
        request=ReferralCreateSerializer,
        responses={201: ReferralSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request):
        body = ReferralCreateSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        referral = container.create_referral().execute(
            request_actor(request),
            CreateReferralCommand(
                data["diagnosis_id"],
                tuple(data["plan_item_ids"]),
                data["to_clinic_id"],
                data["procedure"],
                data["note"],
            ),
        )
        return Response(_referral(referral), status=201)


class PatientReferralsView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=["referrals"],
        operation_id="patients_referrals_list",
        summary="The referrals in my record of a patient",
        description="ST-04: every referral of a patient assigned to me now (BR-03), else 404. "
        "Newest first, with its status.",
        responses={200: ReferralSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        queries = container.queries()
        found = queries.with_patient_names(queries.of_patient(request_actor(request), pk))
        now = _now()
        return Response([_referral(r, now) for r in found])


class ReferralAcceptView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["referrals"],
        summary="Accept a referral to my clinic",
        description="SV-06: a referral just sent (referral_status); the referrer is told.",
        request=None,
        responses={200: ReferralSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        referral = container.accept_referral().execute(
            request_actor(request), AcceptReferralCommand(pk)
        )
        return Response(_referral(referral))


class ReferralRejectView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["referrals"],
        summary="Reject a referral with a reason",
        description="SV-06: the reason is required (reason_required); the plan items are "
        "planned again and the referrer is told.",
        request=ReferralRejectSerializer,
        responses={200: ReferralSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = ReferralRejectSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        referral = container.reject_referral().execute(
            request_actor(request), RejectReferralCommand(pk, body.validated_data["reason"])
        )
        return Response(_referral(referral))


class ReferralAssignView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["referrals"],
        summary="Assign an accepted referral to an eligible student",
        description="SV-06, US-15, BR-05: the student is enrolled this term in a course run in "
        "the receiving clinic (student_not_eligible). The case opens on their work card with "
        "the patient, tooth and case type, the student may treat the patient, and is told.",
        request=ReferralAssignSerializer,
        responses={200: ReferralAssignedSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = ReferralAssignSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        result = container.assign_referral().execute(
            request_actor(request), AssignReferralCommand(pk, body.validated_data["student_id"])
        )
        return Response(_referral(result.referral, case_id=result.case_id))


class ReferralEligibleStudentsView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["referrals"],
        summary="Students allowed for this referral, with their progress",
        description="SV-06, US-15, BR-05: students enrolled this term in a course run in the "
        "receiving clinic, fewest completed cases first.",
        responses={200: CandidateSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        found = container.queries().eligible_students(request_actor(request), pk)
        return Response(CandidateSerializer(found, many=True).data)
