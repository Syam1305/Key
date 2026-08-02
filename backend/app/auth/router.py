from fastapi import APIRouter

from . import schemas, service

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/guest", response_model=schemas.TokenResponse)
async def guest_login(body: schemas.GuestTokenRequest):
    token = service.issue_guest_token(body.device_id)
    return schemas.TokenResponse(access_token=token, expires_in=int(service.GUEST_TOKEN_LIFETIME.total_seconds()))