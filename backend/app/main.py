from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .ai.router import router as ai_router
from .analytics.router import router as analytics_router
from .auth.router import router as auth_router
from .core.logging import configure_logging
from .core.monitoring import configure_monitoring
from .core.settings import settings
from .db.session import init_models
from .subscription.router import router as subscription_router
from .subscription.webhooks import router as subscription_webhooks_router
from .config import settings

configure_logging()
configure_monitoring()


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application startup/shutdown lifecycle."""

    await init_models()
    print(f"✅ {settings.app_name} v{settings.app_version} started")

    yield

    print("🛑 Backend shutdown complete")


app = FastAPI(
    title=settings.app_name,
    description="Backend API for AI Smart Keyboard Pro",
    version=settings.app_version,
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

API_V1 = "/api/v1"

app.include_router(
    auth_router,
    prefix=API_V1,
    tags=["Authentication"],
)

app.include_router(
    ai_router,
    prefix=API_V1,
    tags=["AI"],
)

app.include_router(
    subscription_router,
    prefix=API_V1,
    tags=["Subscription"],
)

app.include_router(
    subscription_webhooks_router,
    prefix=API_V1,
    tags=["Subscription Webhooks"],
)

app.include_router(
    analytics_router,
    prefix=API_V1,
    tags=["Analytics"],
)


@app.get(
    "/health",
    tags=["System"],
    summary="Health Check",
)
async def health():
    """Simple backend health endpoint."""

    return {
        "status": "ok",
        "service": settings.app_name,
        "version": settings.app_version,
        "environment": settings.environment,
    }


@app.get(
    "/",
    tags=["System"],
    include_in_schema=False,
)
async def root():
    return {
        "message": "AI Smart Keyboard Pro Backend",
        "docs": "/docs",
        "health": "/health",
    }