from ..core.security import CurrentUser

PLANS = [
    {"id": "free", "name": "Free", "price_usd_monthly": 0.0, "ai_daily_limit": 50},
    {"id": "pro", "name": "Pro", "price_usd_monthly": 4.99, "ai_daily_limit": 1000},
]


def list_plans() -> list[dict]:
    return PLANS


def get_status_for_user(user: CurrentUser) -> dict:
    return {"plan": user.plan, "active": True, "renews_at": None}