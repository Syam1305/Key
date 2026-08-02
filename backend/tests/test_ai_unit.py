import pytest
from fastapi import HTTPException

from app.ai import prompts
from app.ai.providers.router import _PROVIDERS, ProviderRouter
from app.core.security import CurrentUser
from app.core.usage import ensure_within_quota, record_usage
from app.db.session import async_session_maker


class _FakeProvider:
    def __init__(self, name: str, *, should_fail: bool = False, response: str = "ok"):
        self.name = name
        self.should_fail = should_fail
        self.response = response
        self.called = False

    async def complete(self, prompt: str, *, max_tokens: int = 300) -> str:
        self.called = True
        if self.should_fail:
            raise RuntimeError(f"{self.name} is down")
        return self.response


def test_rewrite_prompt_contains_text_and_tone_instruction():
    prompt = prompts.rewrite_prompt("hello there", "friendly")
    assert "hello there" in prompt
    assert "warm, friendly tone" in prompt


def test_rewrite_prompt_falls_back_gracefully_for_unknown_tone():
    prompt = prompts.rewrite_prompt("hi", "not-a-real-tone")
    assert "sound better" in prompt


def test_smart_replies_prompt_asks_for_exactly_three():
    prompt = prompts.smart_replies_prompt("are we still on for lunch?")
    assert "exactly 3" in prompt


async def test_provider_router_falls_back_on_failure(monkeypatch):
    router = ProviderRouter()
    fake_primary = _FakeProvider("openai", should_fail=True)
    fake_fallback = _FakeProvider("gemini", response="fallback worked")
    monkeypatch.setitem(_PROVIDERS, "openai", fake_primary)
    monkeypatch.setitem(_PROVIDERS, "gemini", fake_fallback)
    monkeypatch.setitem(_PROVIDERS, "claude", _FakeProvider("claude", should_fail=True))

    text, provider = await router.complete("some prompt")

    assert fake_primary.called is True
    assert fake_fallback.called is True
    assert text == "fallback worked"
    assert provider == "gemini"


async def test_provider_router_raises_when_all_fail(monkeypatch):
    router = ProviderRouter()
    for name in list(_PROVIDERS):
        monkeypatch.setitem(_PROVIDERS, name, _FakeProvider(name, should_fail=True))

    with pytest.raises(RuntimeError):
        await router.complete("some prompt")


async def test_quota_blocks_after_limit_reached():
    # GUEST_DAILY_AI_LIMIT=2 (set in tests/conftest.py)
    user = CurrentUser(id="quota-test-user", is_guest=True, plan="free")
    async with async_session_maker() as db:
        await ensure_within_quota(db, user)
        await record_usage(db, user, feature="rewrite", provider="openai")

        await ensure_within_quota(db, user)
        await record_usage(db, user, feature="rewrite", provider="openai")

        with pytest.raises(HTTPException) as exc_info:
            await ensure_within_quota(db, user)
        assert exc_info.value.status_code == 429


async def test_fresh_user_is_never_blocked_on_first_call():
    user = CurrentUser(id="fresh-user", is_guest=True, plan="free")
    async with async_session_maker() as db:
        await ensure_within_quota(db, user)  # should not raise


async def test_failed_usage_is_not_recorded_and_does_not_burn_quota():
    """Mirrors AIService's check -> call -> record ordering: a provider
    failure means `record_usage` is simply never called, so the quota is
    untouched — this test exercises that directly at the usage-tracking
    layer rather than through the HTTP layer (see test_ai_integration.py
    for the 502 path through the actual endpoint).
    """
    user = CurrentUser(id="never-recorded-user", is_guest=True, plan="free")
    async with async_session_maker() as db:
        await ensure_within_quota(db, user)
        # Simulate a provider failure: quota checked, but record_usage
        # deliberately never called.
        await ensure_within_quota(db, user)
        await ensure_within_quota(db, user)  # still not blocked — nothing was ever recorded