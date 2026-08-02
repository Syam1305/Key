from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.security import CurrentUser
from ..core.usage import ensure_within_quota, record_usage
from . import prompts
from .providers.router import provider_router


async def _complete_or_502(prompt: str, *, max_tokens: int = 300) -> tuple[str, str]:
    try:
        return await provider_router.complete(prompt, max_tokens=max_tokens)
    except RuntimeError as e:
        raise HTTPException(status_code=502, detail="AI service temporarily unavailable") from e


class AIService:
    async def rewrite(self, db: AsyncSession, user: CurrentUser, text: str, tone: str) -> str:
        await ensure_within_quota(db, user)
        result, provider = await _complete_or_502(prompts.rewrite_prompt(text, tone))
        await record_usage(db, user, feature="rewrite", provider=provider)
        return result

    async def fix_grammar(self, db: AsyncSession, user: CurrentUser, text: str) -> str:
        await ensure_within_quota(db, user)
        result, provider = await _complete_or_502(prompts.grammar_prompt(text))
        await record_usage(db, user, feature="grammar", provider=provider)
        return result

    async def summarize(self, db: AsyncSession, user: CurrentUser, text: str) -> str:
        await ensure_within_quota(db, user)
        result, provider = await _complete_or_502(prompts.summarize_prompt(text))
        await record_usage(db, user, feature="summarize", provider=provider)
        return result

    async def continue_writing(self, db: AsyncSession, user: CurrentUser, text: str) -> str:
        await ensure_within_quota(db, user)
        result, provider = await _complete_or_502(prompts.continue_writing_prompt(text))
        await record_usage(db, user, feature="continue", provider=provider)
        return result

    async def smart_replies(self, db: AsyncSession, user: CurrentUser, text: str) -> list[str]:
        await ensure_within_quota(db, user)
        result, provider = await _complete_or_502(prompts.smart_replies_prompt(text), max_tokens=100)
        await record_usage(db, user, feature="smart_replies", provider=provider)
        replies = [line.strip("- ").strip() for line in result.splitlines() if line.strip()]
        return replies[:3]


ai_service = AIService()