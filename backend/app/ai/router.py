from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from ..core.security import CurrentUser, get_current_user
from ..db.session import get_db
from . import schemas
from .service import ai_service

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/rewrite", response_model=schemas.AIResultResponse)
async def rewrite(
    body: schemas.RewriteRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await ai_service.rewrite(db, user, body.text, body.tone)
    return schemas.AIResultResponse(result=result)


@router.post("/grammar", response_model=schemas.AIResultResponse)
async def grammar(
    body: schemas.GrammarRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await ai_service.fix_grammar(db, user, body.text)
    return schemas.AIResultResponse(result=result)


@router.post("/summarize", response_model=schemas.AIResultResponse)
async def summarize(
    body: schemas.SummarizeRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await ai_service.summarize(db, user, body.text)
    return schemas.AIResultResponse(result=result)


@router.post("/continue", response_model=schemas.AIResultResponse)
async def continue_writing(
    body: schemas.ContinueRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await ai_service.continue_writing(db, user, body.text)
    return schemas.AIResultResponse(result=result)


@router.post("/smart-replies", response_model=schemas.SmartRepliesResponse)
async def smart_replies(
    body: schemas.SmartRepliesRequest,
    user: CurrentUser = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    replies = await ai_service.smart_replies(db, user, body.text)
    return schemas.SmartRepliesResponse(replies=replies)