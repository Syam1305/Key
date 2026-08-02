"""Smoke-level performance checks, not a substitute for a real load-testing
tool (k6 / Locust / Gatling) run against a staging deployment — that
belongs in Phase 12 (Deployment/CI). These exist to catch gross
regressions (an endpoint that suddenly takes seconds instead of
milliseconds) directly in the normal test suite, with zero extra
infrastructure and no separate tool to run.
"""

import asyncio
import statistics
import time
from unittest.mock import AsyncMock

from app.ai.providers import router as provider_router_module


async def test_health_endpoint_latency(client):
    durations = []
    for _ in range(20):
        start = time.perf_counter()
        resp = await client.get("/health")
        durations.append(time.perf_counter() - start)
        assert resp.status_code == 200

    durations.sort()
    p95 = durations[int(len(durations) * 0.95) - 1]
    mean = statistics.mean(durations)
    print(f"\n/health — mean={mean * 1000:.1f}ms p95={p95 * 1000:.1f}ms over {len(durations)} requests")

    assert p95 < 0.5, f"p95 latency {p95 * 1000:.1f}ms exceeds the 500ms budget"


async def test_ai_rewrite_concurrent_throughput(monkeypatch, client):
    mock = AsyncMock(return_value=("Mocked response.", "openai"))
    monkeypatch.setattr(provider_router_module.provider_router, "complete", mock)

    # A fresh guest per concurrent request, so this measures endpoint
    # throughput rather than tripping GUEST_DAILY_AI_LIMIT=2.
    async def one_request(i: int) -> tuple[int, float]:
        token_resp = await client.post("/api/v1/auth/guest", json={"device_id": f"perf-{i}"})
        token = token_resp.json()["access_token"]

        start = time.perf_counter()
        resp = await client.post(
            "/api/v1/ai/rewrite",
            json={"text": "performance test message", "tone": "professional"},
            headers={"Authorization": f"Bearer {token}"},
        )
        return resp.status_code, time.perf_counter() - start

    start = time.perf_counter()
    results = await asyncio.gather(*(one_request(i) for i in range(15)))
    total_time = time.perf_counter() - start

    statuses = [status for status, _ in results]
    latencies = sorted(duration for _, duration in results)
    assert all(s == 200 for s in statuses), f"unexpected statuses: {statuses}"

    p95 = latencies[int(len(latencies) * 0.95) - 1]
    throughput = len(results) / total_time
    print(
        f"\n/ai/rewrite concurrent — {len(results)} requests in {total_time:.2f}s "
        f"({throughput:.1f} req/s), p95={p95 * 1000:.1f}ms"
    )

    assert p95 < 1.0, f"p95 latency {p95 * 1000:.1f}ms exceeds the 1s budget"