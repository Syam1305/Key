from pydantic import BaseModel, Field


class RewriteRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=4000)
    tone: str = "professional"


class GrammarRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=4000)


class SummarizeRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=8000)


class ContinueRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=4000)


class SmartRepliesRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=2000)


class AIResultResponse(BaseModel):
    result: str


class SmartRepliesResponse(BaseModel):
    replies: list[str]