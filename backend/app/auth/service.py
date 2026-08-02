from datetime import datetime, timedelta, timezone

import jwt

from ..config import settings

GUEST_TOKEN_LIFETIME = timedelta(days=30)


def issue_guest_token(device_id: str) -> str:
    now = datetime.now(timezone.utc)
    payload = {
        "sub": f"guest:{device_id}",
        "is_guest": True,
        "plan": "free",
        "iat": now,
        "exp": now + GUEST_TOKEN_LIFETIME,
    }
    return jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)