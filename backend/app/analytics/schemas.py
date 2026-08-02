from pydantic import BaseModel


class AnalyticsEvent(BaseModel):
    name: str
    properties: dict = {}