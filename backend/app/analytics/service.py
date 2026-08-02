import logging

from .schemas import AnalyticsEvent

logger = logging.getLogger("analytics")


async def record_event(user_id: str, event: AnalyticsEvent) -> None:
    logger.info("analytics_event user=%s name=%s", user_id, event.name)