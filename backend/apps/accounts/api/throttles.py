"""Rate limits (design section 8). Login has two, both a minute: 10 for one username from one
address, and 300 for an address in all, because a whole class shares the clinic's Wi-Fi address.
The lock after five wrong passwords protects each account from every address. Every other endpoint
uses DRF's ``UserRateThrottle`` (120 a minute per user), set as the default in settings."""

import hashlib
from collections.abc import Mapping

from rest_framework.throttling import SimpleRateThrottle

from apps.accounts.domain.accounts import normalize_username


class LoginAddressThrottle(SimpleRateThrottle):
    """Every login from one address."""

    scope = "login_address"

    def get_cache_key(self, request, view):
        return self.cache_format % {"scope": self.scope, "ident": self.get_ident(request)}


class LoginRateThrottle(SimpleRateThrottle):
    """The logins of one username from one address. The key holds a hash, never the name."""

    scope = "login"

    def get_cache_key(self, request, view):
        body = request.data if isinstance(request.data, Mapping) else {}
        username = body.get("username")
        name = normalize_username(username) if isinstance(username, str) else ""
        digest = hashlib.sha256(name.encode()).hexdigest()
        ident = f"{self.get_ident(request)}:{digest}"
        return self.cache_format % {"scope": self.scope, "ident": ident}
