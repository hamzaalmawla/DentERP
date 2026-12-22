"""Media endpoints (design section 7). Each view checks the role, calls one service or the
query service with the actor, and serializes what it returns. A file the user may not read is
404 (design section 8)."""

from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import status
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsStudent, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.media import container
from apps.media.application.services import UploadCommand

from .serializers import MediaLinksSerializer, MediaSerializer, UploadSerializer

Uploaders = HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR, RoleCode.TECHNICIAN)
ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
TAGS = ["media"]
IDEMPOTENCY_KEY = OpenApiParameter(
    "Idempotency-Key",
    str,
    OpenApiParameter.HEADER,
    required=False,
    description="One key per photo in the app's upload queue (at most 100 characters). A "
    "retry with the same key returns the same file (200) and stores nothing again.",
)


class MediaUploadView(APIView):
    permission_classes = [Uploaders]
    parser_classes = [MultiPartParser, FormParser]

    @extend_schema(
        tags=TAGS,
        summary="Upload a photo or X-ray",
        description="ST-11, SYS-06. The file is stored without its metadata (location, "
        "device) under a random name in the private bucket, and is not attached to any record: "
        "send its id with the diagnosis, the step or the ticket. Until then only you can read "
        "it. Refusals: unsupported_file_type, file_too_large, file_empty, taken_at_in_future, "
        "idempotency_key_reused (409). A patient outside your scope is 404.",
        parameters=[IDEMPOTENCY_KEY],
        request={"multipart/form-data": UploadSerializer},
        responses={
            201: MediaSerializer,
            200: MediaSerializer,
            400: ErrorSerializer,
            409: ErrorSerializer,
            **ERRORS,
        },
    )
    def post(self, request):
        body = UploadSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        result = container.upload_media().execute(
            request_actor(request),
            UploadCommand(
                kind=data["kind"],
                content=data["file"].read(),
                patient_id=data["patient_id"],
                taken_at=data["taken_at"],
                idempotency_key=request.headers.get("Idempotency-Key"),
            ),
        )
        return Response(
            MediaSerializer(result.media).data,
            status=status.HTTP_201_CREATED if result.created else status.HTTP_200_OK,
        )


class MediaDetailView(APIView):
    permission_classes = [Uploaders]

    @extend_schema(
        tags=TAGS,
        summary="A photo or X-ray with signed links (valid 10 minutes)",
        description="Your own upload not attached yet; or a file of a record you may read: "
        "the patient and the diagnosis, case or step (students and supervisors), or the ticket "
        "(technicians see fault photos only). Ask again for new links after expires_at.",
        responses={200: MediaLinksSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        links = container.media_queries().links(request_actor(request), pk)
        return Response(MediaLinksSerializer(MediaLinksSerializer.from_links(links)).data)


class PatientMediaView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=TAGS,
        operation_id="patients_media_list",
        summary="The photos and X-rays in my record of a patient",
        description="ST-04: a patient assigned to me now (BR-03), else 404. Newest first: the "
        "files attached to the diagnoses, cases and steps of the patient that I may read, the "
        "ones GET /media/{id}/ gives me with signed links. An upload not attached to a record "
        "yet is left out.",
        responses={200: MediaSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        found = container.media_queries().of_patient(request_actor(request), pk)
        return Response(MediaSerializer(found, many=True).data)
