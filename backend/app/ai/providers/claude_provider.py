import httpx

from ...config import settings


class ClaudeProvider:
    name = "claude"

    async def complete(self, prompt: str, *, max_tokens: int = 300) -> str:
        if not settings.anthropic_api_key:
            raise RuntimeError("Anthropic API key not configured")

        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(
                "https://api.anthropic.com/v1/messages",
                headers={
                    "x-api-key": settings.anthropic_api_key,
                    "anthropic-version": "2023-06-01",
                    "content-type": "application/json",
                },
                json={
                    "model": "claude-3-5-haiku-20241022",
                    "max_tokens": max_tokens,
                    "messages": [{"role": "user", "content": prompt}],
                },
            )
            response.raise_for_status()
            data = response.json()
            return data["content"][0]["text"].strip()