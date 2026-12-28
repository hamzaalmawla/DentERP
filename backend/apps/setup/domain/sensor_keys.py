"""The key a clinic's PC sends with each sensor image it uploads (DB-25, BR-16).

It is not the pairing code: the code is on the phones of the students, the key is only on the
PC. The key is random and shown once; the system keeps its hash, so a copy of the database
does not let anyone upload.
"""

from hashlib import sha256
from secrets import token_urlsafe


def new_key() -> str:
    return token_urlsafe(32)


def hash_key(key: str) -> str:
    """A plain hash is enough: the key is 256 random bits, not a password."""
    return sha256(key.strip().encode()).hexdigest()
