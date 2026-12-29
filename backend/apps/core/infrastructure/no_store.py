"""What a browser may keep of the API's answers (ADR-7ZADWZVWJH4CF, point 5): nothing."""

from collections.abc import Callable

from django.http import HttpRequest, HttpResponse

API_PREFIX = "/api/"


class ApiNoStoreMiddleware:
    """Every answer under ``/api/``, errors too, says ``Cache-Control: no-store``, unless its
    endpoint set something else for data without patients. Goes near the top of ``MIDDLEWARE``,
    so the answers of the other middleware pass it as well."""

    def __init__(self, get_response: Callable[[HttpRequest], HttpResponse]) -> None:
        self.get_response = get_response

    def __call__(self, request: HttpRequest) -> HttpResponse:
        response = self.get_response(request)
        if request.path.startswith(API_PREFIX):
            response.headers.setdefault("Cache-Control", "no-store")
        return response
