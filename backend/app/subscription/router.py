from fastapi import APIRouter, Depends

from ..core.security import CurrentUser, get_current_user
from . import schemas, service

router = APIRouter(prefix="/subscription", tags=["subscription"])


@router.get("/plans", response_model=list[schemas.SubscriptionPlan])
async def plans():
    return service.list_plans()


@router.get("/status", response_model=schemas.SubscriptionStatus)
async def status(user: CurrentUser = Depends(get_current_user)):
    return service.get_status_for_user(user)