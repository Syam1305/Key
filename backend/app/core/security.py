from dataclasses import dataclass

import jwt
from fastapi import Header, HTTPException
from jwt import InvalidTokenError

from ..config import settings


@dataclass
class CurrentUser:
    id: str
    is_guest: bool
    plan: str


async def get_current_user(authorization: str | None = Header(default=None)) -> CurrentUser:
    if not authorization or not authorization.startswith("Bearer "):
        if settings.require_auth:
            raise HTTPException(status_code=401, detail="Missing bearer token")
        return CurrentUser(id="anonymous-dev", is_guest=True, plan="free")

    token = authorization.removeprefix("Bearer ").strip()
    try:
        payload = jwt.decode(token, settings.jwt_secret, algorithms=[settings.jwt_algorithm])
    except InvalidTokenError as e:
        raise HTTPException(status_code=401, detail="Invalid or expired token") from e

    return CurrentUser(
        id=payload["sub"],
        is_guest=bool(payload.get("is_guest", False)),
        plan=payload.get("plan", "free"),
    )