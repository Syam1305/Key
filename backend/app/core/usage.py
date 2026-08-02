from datetime import datetime, timezone

from fastapi import HTTPException
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from ..config import settings
from ..db.models import AIUsageEvent
from .security import CurrentUser


async def ensure_within_quota(db: AsyncSession, user: CurrentUser) -> None:
    limit = settings.guest_daily_ai_limit if user.is_guest else settings.free_tier_daily_ai_limit
    today_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)

    count = await db.scalar(
        select(func.count())
        .select_from(AIUsageEvent)
        .where(AIUsageEvent.user_id == user.id, AIUsageEvent.created_at >= today_start)
    )

    if count is not None and count >= limit:
        raise HTTPException(status_code=429, detail="Daily AI limit reached")


async def record_usage(db: AsyncSession, user: CurrentUser, *, feature: str, provider: str) -> None:
    db.add(AIUsageEvent(user_id=user.id, feature=feature, provider=provider))
    await db.commit()