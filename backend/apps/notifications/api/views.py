"""Notifications endpoints (design section 7). Every role reads and marks only its own
notifications: the query service and ``MarkRead`` filter by the actor."""

from dataclasses import asdict

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.utils.urls import remove_query_param, replace_query_param
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import AnyRole
from apps.core.api.serializers import ErrorSerializer
from apps.notifications import container
from apps.notifications.application.queries import DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE
from apps.notifications.application.services import MarkReadCommand

from .serializers import (
    MarkReadRequestSerializer,
    MarkReadResponseSerializer,
    NotificationPageSerializer,
    NotificationSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer}


def _number(value: str | None, default: int) -> int:
    try:
        return int(value) if value else default
    except ValueError:
        return default


def _page_link(request, page: int) -> str:
    url = request.build_absolute_uri()
    if page == 1:
        return remove_query_param(url, "page")
    return replace_query_param(url, "page", page)


class NotificationListView(APIView):
    permission_classes = [AnyRole]

    @extend_schema(
        tags=["notifications"],
        operation_id="notifications_list",
        summary="My notifications, newest first, with the unread count",
        description="ST-14, SV-14, US-24: the user's own notifications only. `target` is what "
        "tapping one opens.",
        parameters=[
            OpenApiParameter("page", OpenApiTypes.INT),
            OpenApiParameter(
                "page_size", OpenApiTypes.INT, description=f"At most {MAX_PAGE_SIZE}."
            ),
        ],
        responses={200: NotificationPageSerializer, **ERRORS},
    )
    def get(self, request):
        found = container.queries().page(
            request_actor(request),
            page=_number(request.query_params.get("page"), 1),
            page_size=_number(request.query_params.get("page_size"), DEFAULT_PAGE_SIZE),
        )
        last_page = max((found.count + found.page_size - 1) // found.page_size, 1)
        return Response(
            {
                "count": found.count,
                "next": _page_link(request, found.page + 1) if found.page < last_page else None,
                "previous": _page_link(request, found.page - 1) if found.page > 1 else None,
                "unread_count": found.unread_count,
                "results": NotificationSerializer(
                    [asdict(item) for item in found.items], many=True
                ).data,
            }
        )


class NotificationReadView(APIView):
    permission_classes = [AnyRole]

    @extend_schema(
        tags=["notifications"],
        operation_id="notifications_read",
        summary="Mark notifications as read (by ids, or all)",
        description='Body `{"ids": [1, 2]}` or `{"all": true}`. Ids of other users\' '
        "notifications change nothing.",
        request=MarkReadRequestSerializer,
        responses={200: MarkReadResponseSerializer, 400: ErrorSerializer, **ERRORS},
    )
    def post(self, request):
        serializer = MarkReadRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        actor = request_actor(request)
        ids = None if data.get("all") else tuple(data["ids"])
        marked = container.mark_read().execute(actor, MarkReadCommand(ids))
        return Response(
            MarkReadResponseSerializer(
                {"marked": marked, "unread_count": container.queries().unread_count(actor.user_id)}
            ).data
        )
