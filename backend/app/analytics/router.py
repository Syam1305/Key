from fastapi import APIRouter, Depends

from ..core.security import CurrentUser, get_current_user
from . import schemas, service

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.post("/events")
async def record_event(
    body: schemas.AnalyticsEvent,
    user: CurrentUser = Depends(get_current_user),
):
    await service.record_event(user.id, body)
    return {"recorded": True}