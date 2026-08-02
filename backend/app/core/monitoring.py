import logging

from ..config import settings

logger = logging.getLogger("monitoring")


def configure_monitoring() -> None:
    """No-op if `SENTRY_DSN` isn't set — safe to call unconditionally from
    `main.py` in every environment, including local dev and CI, without
    needing a real Sentry account. `sentry-sdk` is imported lazily inside
    this function (not at module top-level) so it's only a hard dependency
    once you actually configure a DSN and add it to requirements.txt.
    """
    if not settings.sentry_dsn:
        logger.info("SENTRY_DSN not set — crash reporting disabled")
        return

    try:
        import sentry_sdk
        from sentry_sdk.integrations.fastapi import FastApiIntegration
    except ImportError:
        logger.warning(
            "SENTRY_DSN is set but sentry-sdk isn't installed — "
            "add 'sentry-sdk[fastapi]' to requirements.txt"
        )
        return

    sentry_sdk.init(
        dsn=settings.sentry_dsn,
        environment=settings.environment,
        integrations=[FastApiIntegration()],
        # Never send request bodies — clipboard/keystroke/typed content
        # must never reach a third-party error-tracking service either
        # (same rule as core/logging.py).
        send_default_pii=False,
        traces_sample_rate=0.1,
    )
    logger.info("Sentry crash reporting enabled (environment=%s)", settings.environment)