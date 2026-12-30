"""Media endpoints (design section 7). Each view checks the role, calls one service or the
query service with the actor, and serializes what it returns. A file the user may not read is
404 (design section 8)."""

from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import status
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsStudent, IsSupervisor, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.media import container
from apps.media.application.sensor import SensorUploadCommand
from apps.media.application.services import UploadCommand

from .serializers import (
    MediaLinksSerializer,
    MediaSerializer,
    SensorImageSerializer,
    SensorTakenQuerySerializer,
    SensorTakenSerializer,
    SensorUploadedSerializer,
    SensorUploadSerializer,
    TakeSensorImageSerializer,
    UploadSerializer,
)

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


# --- X-ray sensor images (ST-16, SV-16, BR-16) -----------------------------------------------


def _upload_key(request) -> str:
    """The clinic's key, from ``Authorization: Bearer <key>``."""
    scheme, _, key = request.headers.get("Authorization", "").partition(" ")
    return key if scheme.lower() == "bearer" else ""


class SensorUploadView(APIView):
    """Called by the clinic's PC, which is no user: the service checks its key."""

    authentication_classes = []
    permission_classes = [AllowAny]
    parser_classes = [MultiPartParser]

    @extend_schema(
        tags=TAGS,
        operation_id="sensor_bridge_images_create",
        summary="A clinic's PC sends a sensor image",
        description="For Nanopix Bridge, not for the app. The clinic's upload key, made on the "
        "clinic's page of the dashboard, goes in Authorization: Bearer <key>. The same export "
        "sent again answers 200 and is stored once. Refusals: sensor_key_invalid (403), "
        "sensor_export_invalid, unsupported_file_type, file_too_large.",
        auth=[],
        request={"multipart/form-data": SensorUploadSerializer},
        responses={
            201: SensorUploadedSerializer,
            200: SensorUploadedSerializer,
            400: ErrorSerializer,
            403: ErrorSerializer,
        },
    )
    def post(self, request):
        body = SensorUploadSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        payload = body.validated_data["payload"]
        metadata = payload.get("metadata")
        result = container.receive_sensor_image().execute(
            SensorUploadCommand(
                key=_upload_key(request),
                content=body.validated_data["file"].read(),
                export_id=payload.get("id"),
                label=metadata.get("patient_name") if isinstance(metadata, dict) else "",
                exported_at=payload.get("created_at"),
            )
        )
        return Response(
            SensorUploadedSerializer(result).data,
            status=status.HTTP_201_CREATED if result.created else status.HTTP_200_OK,
        )


class SensorTakenView(APIView):
    """Called by the clinic's PC, which is no user: the service checks its key."""

    authentication_classes = []
    permission_classes = [AllowAny]

    @extend_schema(
        tags=TAGS,
        operation_id="sensor_bridge_taken_retrieve",
        summary="Which of a clinic's sensor images were taken in the app",
        description="For Nanopix Bridge, not for the app, with the key of POST "
        "/sensor-bridges/images/. The clinic's images first attached at since or later, oldest "
        "first, 500 at most; images already deleted from the server are included. Ask again "
        "from next_since: nothing is missed, and an image may be listed more than once. "
        "Refusal: sensor_key_invalid (403).",
        auth=[],
        parameters=[SensorTakenQuerySerializer],
        responses={200: SensorTakenSerializer, 400: ErrorSerializer, 403: ErrorSerializer},
    )
    def get(self, request):
        query = SensorTakenQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        found = container.taken_sensor_images().execute(
            _upload_key(request), query.validated_data["since"]
        )
        response = Response(SensorTakenSerializer(found).data)
        response["Cache-Control"] = "no-store"
        return response


class SensorImagesView(APIView):
    permission_classes = [HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)]

    @extend_schema(
        tags=TAGS,
        operation_id="sensor_images_list",
        summary="The sensor images waiting in my clinic",
        description="ST-16, SV-16, BR-16: newest first, from any network. A student sees the "
        "images of the clinic they are seated in now (none when not seated), a supervisor those "
        "of their clinics. An image waits 24 hours. Drop what is no longer listed.",
        responses={200: SensorImageSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        images = container.sensor_image_queries().waiting(request_actor(request))
        response = Response(SensorImageSerializer(images, many=True).data)
        response["Cache-Control"] = "no-store"  # names and links
        return response


class SensorImageView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=TAGS,
        operation_id="sensor_images_destroy",
        summary="Remove a wrong sensor image from the list",
        description="SV-16: a supervisor of the clinic. X-rays already taken from it stay.",
        responses={204: None, **ERRORS},
    )
    def delete(self, request, pk: int):
        container.remove_sensor_image().execute(request_actor(request), pk)
        return Response(status=status.HTTP_204_NO_CONTENT)


class SensorImageAttachView(APIView):
    permission_classes = [HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)]

    @extend_schema(
        tags=TAGS,
        operation_id="sensor_images_attach",
        summary="Take a sensor image as an X-ray of my patient",
        description="ST-16, SV-16: gives an uploaded X-ray like POST /media/. A student sends its "
        "id with the diagnosis (xray_media_ids) or the step (media_ids), a supervisor with POST "
        "/diagnoses/{id}/xrays/ or /steps/{id}/xrays/. Repeating it gives the same X-ray. "
        "An image outside your clinic or a patient outside your scope is 404.",
        request=TakeSensorImageSerializer,
        responses={200: MediaSerializer, 400: ErrorSerializer, **ERRORS},
    )
    def post(self, request, pk: int):
        body = TakeSensorImageSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        media = container.take_sensor_image().execute(
            request_actor(request), pk, body.validated_data["patient_id"]
        )
        return Response(MediaSerializer(media).data)
