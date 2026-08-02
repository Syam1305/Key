from pydantic import BaseModel


class SubscriptionPlan(BaseModel):
    id: str
    name: str
    price_usd_monthly: float
    ai_daily_limit: int


class SubscriptionStatus(BaseModel):
    plan: str
    active: bool
    renews_at: str | None = None