from __future__ import annotations

import base64
import hashlib
import hmac
import secrets
import threading
import time


def hash_password(password: str, *, iterations: int = 310_000, salt: bytes | None = None) -> str:
    # Derive PBKDF2-SHA256 hash with a random salt.
    if len(password) < 10:
        raise ValueError("La contraseña administrativa debe tener al menos 10 caracteres.")
    raw_salt = salt or secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), raw_salt, iterations)
    salt_b64 = base64.urlsafe_b64encode(raw_salt).decode()
    digest_b64 = base64.urlsafe_b64encode(digest).decode()
    return "$".join(("pbkdf2_sha256", str(iterations), salt_b64, digest_b64))


def verify_password(password: str, encoded: str) -> bool:
    if not password or not encoded:
        return False
    if not encoded.startswith("pbkdf2_sha256$"):
        return len(encoded) >= 10 and hmac.compare_digest(password, encoded)
    try:
        _algorithm, rounds, salt64, expected64 = encoded.split("$", 3)
        salt = base64.urlsafe_b64decode(salt64.encode())
        expected = base64.urlsafe_b64decode(expected64.encode())
        actual = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, int(rounds))
        # Constant-time comparison to prevent timing attacks.
        return hmac.compare_digest(actual, expected)
    except (ValueError, TypeError):
        return False


class Session:
    def __init__(self, user_id: int, alias: str, is_admin: bool, expires_at: float):
        self.user_id = user_id
        self.alias = alias
        self.is_admin = is_admin
        self.expires_at = expires_at


class SessionStore:
    def __init__(self, ttl_minutes: int = 480):
        self.ttl_seconds = ttl_minutes * 60
        self._items: dict[str, Session] = {}
        self._lock = threading.Lock()

    def create(self, user_id: int, alias: str, *, is_admin: bool = False) -> str:
        token = secrets.token_urlsafe(32)
        with self._lock:
            self._items[token] = Session(user_id, alias, is_admin, time.time() + self.ttl_seconds)
        return token

    def get(self, token: str | None) -> Session | None:
        if not token:
            return None
        with self._lock:
            item = self._items.get(token)
            if not item or item.expires_at <= time.time():
                self._items.pop(token, None)
                return None
            # Refresh expiration if the session is still active.
            item.expires_at = time.time() + self.ttl_seconds
            return item

    def delete(self, token: str | None) -> None:
        if token:
            with self._lock:
                self._items.pop(token, None)
