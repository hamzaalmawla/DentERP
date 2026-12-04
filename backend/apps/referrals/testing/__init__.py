"""In-memory fakes of the referrals facade, for service tests in any module, and of its
repository, for this module's own tests."""

from .fakes import InMemoryReferralsFacade
from .stores import InMemoryReferralStore

__all__ = ["InMemoryReferralStore", "InMemoryReferralsFacade"]
