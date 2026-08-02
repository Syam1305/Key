from unittest.mock import AsyncMock

import pytest

from app.ai.providers import router as provider_router_module


@pytest.fixture(autouse=True)
def mock_provider(monkeypatch):
    """Every test in this file gets a working mocked provider by default —
    individual tests override this via `monkeypatch` when they need
    different behavior (e.g. `test_all_providers_down_returns_502`).
    """
    mock = AsyncMock(return_value=("Mocked AI response.", "openai"))
    monkeypatch.setattr(provider_router_module.provider_router, "complete", mock)
    return mock


async def test_rewrite_endpoint(client, guest_token, mock_provider):
    resp = await client.post(
        "/api/v1/ai/rewrite",
        json={"text": "lets meet tmrw", "tone": "professional"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200
    assert resp.json() == {"result": "Mocked AI response."}
    mock_provider.assert_called_once()


async def test_grammar_endpoint(client, guest_token):
    resp = await client.post(
        "/api/v1/ai/grammar",
        json={"text": "i has a apple"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200
    assert resp.json()["result"] == "Mocked AI response."


async def test_summarize_endpoint(client, guest_token):
    resp = await client.post(
        "/api/v1/ai/summarize",
        json={"text": "a very long message " * 20},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200


async def test_continue_endpoint(client, guest_token):
    resp = await client.post(
        "/api/v1/ai/continue",
        json={"text": "Dear team, I wanted to update you on"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200


async def test_smart_replies_splits_lines(monkeypatch, client, guest_token):
    mock = AsyncMock(return_value=("Sounds good!\nOn my way.\nCan we reschedule?", "openai"))
    monkeypatch.setattr(provider_router_module.provider_router, "complete", mock)

    resp = await client.post(
        "/api/v1/ai/smart-replies",
        json={"text": "Running 10 min late, ok?"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200
    assert resp.json()["replies"] == ["Sounds good!", "On my way.", "Can we reschedule?"]


async def test_empty_text_is_422(client, guest_token):
    resp = await client.post(
        "/api/v1/ai/rewrite",
        json={"text": "", "tone": "professional"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 422


async def test_quota_exceeded_returns_429(client, guest_token):
    # GUEST_DAILY_AI_LIMIT=2 (tests/conftest.py)
    for _ in range(2):
        resp = await client.post(
            "/api/v1/ai/rewrite",
            json={"text": "hello", "tone": "professional"},
            headers={"Authorization": f"Bearer {guest_token}"},
        )
        assert resp.status_code == 200

    resp = await client.post(
        "/api/v1/ai/rewrite",
        json={"text": "hello", "tone": "professional"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 429


async def test_all_providers_down_returns_502(monkeypatch, client, guest_token):
    async def _raise(*args, **kwargs):
        raise RuntimeError("All AI providers failed: no keys configured")

    monkeypatch.setattr(provider_router_module.provider_router, "complete", _raise)

    resp = await client.post(
        "/api/v1/ai/rewrite",
        json={"text": "hello", "tone": "professional"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 502
    assert resp.json() == {"detail": "AI service temporarily unavailable"}


async def test_provider_failure_does_not_burn_quota(monkeypatch, client, guest_token):
    """A 502 shouldn't count against the user's daily limit — this is the
    HTTP-layer counterpart to
    test_ai_unit.test_failed_usage_is_not_recorded_and_does_not_burn_quota.
    """
    async def _raise(*args, **kwargs):
        raise RuntimeError("provider down")

    monkeypatch.setattr(provider_router_module.provider_router, "complete", _raise)

    # Fail twice — GUEST_DAILY_AI_LIMIT=2, so if failures counted, the 3rd
    # call would 429 instead of 502.
    for _ in range(2):
        resp = await client.post(
            "/api/v1/ai/rewrite",
            json={"text": "hello", "tone": "professional"},
            headers={"Authorization": f"Bearer {guest_token}"},
        )
        assert resp.status_code == 502

    resp = await client.post(
        "/api/v1/ai/rewrite",
        json={"text": "hello", "tone": "professional"},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 502  # still 502, not 429 — quota was never touched