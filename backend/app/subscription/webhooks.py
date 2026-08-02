import logging

from fastapi import APIRouter, Request

logger = logging.getLogger("subscription.webhooks")

router = APIRouter(prefix="/subscription/webhooks", tags=["subscription"])


@router.post("/play-billing")
async def play_billing_webhook(request: Request):
    payload = await request.json()
    logger.info("play_billing webhook received (unverified, not yet processed)")
    return {"received": True}